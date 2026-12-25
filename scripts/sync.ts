// Read local public data only. Never evaluate the homepage or contact a server.
import { existsSync, readFileSync, writeFileSync } from "node:fs"
import { resolve } from "node:path"
import assert from "node:assert/strict"

const home = resolve(process.env.HOMEPAGE_DIR ?? "../homepage")
const db = resolve(home, "lib/db")
const root = "https://zheng-homepage.netlify.app"
const read = (file: string) => readFileSync(file, "utf8")
const json = (file: string) => JSON.parse(read(file))
const snapshot = "cv/data/site.json"
const current = existsSync(snapshot) ? json(snapshot) : {}
const site = existsSync(db + "/publications.json")
if (!site && (process.env.HOMEPAGE_DIR || process.argv.includes("--require-site")))
  throw new Error("Set HOMEPAGE_DIR to the homepage checkout.")
if (!site) {
  assert(current.students && existsSync("cv/publications.bib"), "Missing offline data")
  console.log("Using the included homepage snapshot.")
  process.exit(0)
}

const data = json("cv/data/editions.json")
const papers = json(db + "/publications.json")
const ids = new Set(papers.map(p => p.id))
assert.equal(ids.size, papers.length, "Duplicate paper ID")
for (const id in data) assert(ids.has(id), "Reconcile missing paper " + data[id].key)
function arrayLiteral(file: string, name: string) {
  const match = read(file).match(new RegExp("export const " + name + "(?:\\s*:[^=]+)?\\s*=\\s*(\\[[\\s\\S]*\\])\\s*;?\\s*$"))
  assert(match, "Expected a literal array in " + file)
  return Bun.JSON5.parse(match[1])
}
const featured = arrayLiteral(home + "/lib/selection.ts", "selectedPapers")
const students = arrayLiteral(db + "/students.ts", "students")
for (const id of featured) assert(ids.has(id), "Missing selected paper " + id)
assert.equal(new Set(featured).size, featured.length, "Duplicate homepage selection")
assert(students.length && students.every(s => s.name && s.nameZh && s.period?.[0]
  && ["phd", "postdoc"].includes(s.type)
  && (s.status === "current" || s.status === "former" && s.period[1] && s.position?.length === 2)),
  "Check student type, dates and first position")

const profile = read(home + "/lib/profile.ts")
const email = profile.match(/^export const email = "([\w.+-]+@[\w.-]+)"$/m)?.[1]
const github = profile.match(/^export const github = "(https:\/\/github.com\/[\w-]+)"$/m)?.[1]
assert(email && github, "Check contact details in lib/profile.ts")
const projects = read(home + "/lib/projects.ts")
const topics = projects.match(/export const researchTopics = (\{[\s\S]*?\n\}) as const/)
const resources = projects.match(/export const deepRteResources = (\[[\s\S]*?\n\]) as const/)
assert(topics && resources, "Check researchTopics and deepRteResources in lib/projects.ts")
const research = Bun.JSON5.parse(topics[1])
const areas: Record<string, { name: [string, string], mark: number }> = {}
for (const {area} of json("cv/data/academic.json").topics) {
  const topic = research[area]
  assert(topic?.name.length === 2 && [0,1,2].includes(topic.mark), "Check topic " + area)
  areas[area] = { name: topic.name, mark: topic.mark }
}
// Resolve the site's one string concatenation without running TypeScript.
const files = Bun.JSON5.parse(resources[1].replace(/github\s*\+\s*"\//, '"' + github + '/'))
const software: Record<string, string> = {}
for (const key of ["Code", "Models", "Dataset", "Guide"]) {
  const link = files.find(item => item.key === key)?.href
  assert(link && /^(https:\/\/|\/)[a-z0-9./-]+$/i.test(link), "Check DeepRTE resource " + key)
  software[key] = new URL(link, root).href
}

// The public feeds expose a subset of the teaching and talk repositories.
// Keep only the date and URL of resources actually referenced in this CV.
function slides(category: string, keys: string[]) {
  const path = resolve(home, "../" + category + "/dist/" + category + "-metadata.json")
  const feed = existsSync(path) ? json(path)[category] : null
  const rows: Record<string, { date: string, url: string }> = {}
  for (const key of keys) {
    const row = feed ? feed.find(i => i.id === key && i.published === true) : current[category]?.[key]
    assert(row && /^\d{4}-\d\d-\d\d$/.test(row.date), "Missing public slides: " + key)
    const url = row.slidesUrl ?? row.url
    assert.equal(url, "https://zheng-" + category + ".netlify.app/" + key + "/")
    rows[key] = { date: row.date, url }
  }
  return rows
}
const shared = {
  email, github, areas, software,
  students: students.map(({ name, nameZh, type, status, period, position }) =>
    ({ name, nameZh, type, status, period, position })),
  talks: slides("talks", json("cv/data/talks.json").flatMap(g => g.venues.map(v => v.slides)).filter(Boolean)),
  teachings: slides("teachings", [...json("cv/data/teaching.json").flat().map(r => r.slides).filter(Boolean), "ai4pde"])
}

const keys = new Set()
const order = Object.keys(data)
const records = papers.map(p => {
  const info = data[p.id]
  const key = info?.key ?? "ref-" + p.id
  assert(/^[a-zA-Z0-9:._-]+$/.test(key) && !keys.has(key), "Bad citation key: " + key)
  keys.add(key)
  const container = p["container-title"]
  const type = container === "arXiv" ? "unpublished" : p.type === "chapter" ? "incollection"
    : p.type === "paper-conference" ? "inproceedings" : "article"
  assert(p.title && (container || info?.fields?.booktitle) && p.author?.length && p.author.every(a => a.given && a.family),
    "Missing title, venue or author: " + key)
  if (type === "unpublished") assert(p.arXiv, "Missing arXiv ID: " + key)
  const year = p.issued["date-parts"]?.[0][0]
  const fields: Record<string, any> = {
    selected: featured.includes(p.id) ? "true" : undefined,
    titlezh: info?.titlezh,
    author: p.author.map(a => a.given + " " + a.family).join(" and "),
    title: p.title,
    journal: type === "article" ? container : undefined,
    booktitle: type === "inproceedings" || type === "incollection" ? container : undefined,
    publisher: p.publisher,
    year, volume: p.volume, number: p.issue, pages: p.page?.replace(/[-–]+/g, "--"),
    doi: type === "unpublished" ? undefined : p.DOI,
    eprint: p.arXiv, archiveprefix: p.arXiv ? "arXiv" : undefined,
    note: p.issued.status === "accepted" ? "Accepted" : undefined,
    pdfurl: p["pdf-link"]?.startsWith("/papers/") ? root + p["pdf-link"] : undefined,
    ...info?.fields,
  }
  if (!info?.titlezh) console.warn("Add a Chinese reading title for " + key + " in cv/data/editions.json")
  if (!fields.doi && !fields.eprint && !fields.url) {
    fields.url = root + "/publications/" + p.id
    fields.urlzh = root + "/zh/publications/" + p.id
  }
  assert(fields.year || fields.note === "Accepted", "Missing year: " + key)
  const lines = Object.entries(fields).filter(([,value]) => value != null && value !== "")
    .map(([name, value]) => {
      const raw = String(value)
      assert(!/[\\{}\r\n]/.test(raw), "Unexpected TeX in " + key + " " + name)
      const link = ["doi","eprint","url","urlzh","pdfurl"].includes(name)
      const safe = link ? raw : raw.replace(/[%&#$_]/g, "\\$&")
      return "  " + name.padEnd(13) + " = {" + safe + "}"
    })
  return { type, year: Number(fields.year ?? 9999), rank: order.indexOf(p.id),
    text: "@" + type + "{" + key + ",\n" + lines.join(",\n") + "\n}\n" }
})
const groups = ["article", "inproceedings", "incollection", "unpublished"]
for (const topic of json("cv/data/academic.json").topics) {
  for (const [key] of topic.links) assert(keys.has(key), "Missing research reference " + key)
}
records.sort((a,b) => groups.indexOf(a.type)-groups.indexOf(b.type) || b.year-a.year || a.rank-b.rank)
const bib = "% Generated from the homepage and data/editions.json by scripts/sync.ts.\n\n" +
  records.map(r => r.text).join("\n")
for (const [file, content] of [[snapshot, JSON.stringify(shared,null,2)+"\n"], ["cv/publications.bib",bib]]) {
  if (existsSync(file) && read(file) === content) continue
  if (process.argv.includes("--check")) throw new Error("Out of date: " + file)
  writeFileSync(file,content)
}
console.log(records.length + " publications, " + featured.length + " selected, " + students.length + " people.")
