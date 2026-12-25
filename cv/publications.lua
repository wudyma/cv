-- Use TeX Live's BibTeX parser directly so LuaLaTeX is the only build step.
local parser = require("citeproc-bibtex-parser")
local file = assert(io.open("publications.bib", "r"))
local bibliography = assert(parser.parse(file:read("*a")), "Invalid publications.bib")
file:close()

local groups = {article = {}, inproceedings = {}, incollection = {}, unpublished = {}}
local prefixes = {article = "J", inproceedings = "C", incollection = "B", unpublished = "P"}
local chinese = token.is_defined("ChineseCV")
for _, entry in ipairs(bibliography.entries) do
  table.insert(assert(groups[entry.type], "Unknown publication type " .. entry.type), entry)
  cvdata.entries[entry.key] = entry
end

-- Short CV: the website selection plus the examples cited on the first page.
for _,group in ipairs({"inproceedings","article","incollection","unpublished"}) do
  for _,entry in ipairs(groups[group]) do
    if entry.fields.selected == "true" or cvdata.featured[entry.key] then
      table.insert(cvdata.shortlist, entry.key)
    end
  end
end

local function authors(list)
  local names = parser.split_names(list)
  for i, name in ipairs(names) do
    if name == "Zheng Ma" then names[i] = "{\\color{ink}\\textbf{Zheng~Ma}}" end
  end
  return table.concat(names, ", ")
end

-- Keep common technical units together without hard-coding line breaks
-- or changing the source titles. TeX can still balance the remaining text.
local joins_next = {a=true, an=true, the=true, of=true, by=true, via=true, with=true, on=true,
  ["and"]=true, ["for"]=true, ["in"]=true, to=true}
local phrases = {
  "Even-Odd Decomposition", "random feature method", "Linear Inverse Problems", "modeling subdiffusion",
  "Planck System", "linear transport equations", "hypersonic rarefied flow", "Data Network",
  "the Absence of Overfitting", "inelastic Boltzmann collision operator", "Hyperbolic Equations",
  "semi-classical Schrödinger equation", "Non-Autonomous Potentials, Overshoot"
}
local function title(text)
  for _,phrase in ipairs(phrases) do
    local pattern = phrase:gsub("%-", "%%-")
    text = text:gsub(pattern, (phrase:gsub(" ", "~")))
  end
  text = text:gsub("(%a+) ",function(word)
    if joins_next[word] then return word .. "~" end
  end)
  return text
end

local function reference(p)
  local venue
  if p.journal or p.booktitle then
    venue = "\\journalname{" .. (p.journal or p.booktitle) .. "}"
    if p.publisher then venue = venue .. ", " .. p.publisher end
    if p.volume then venue = venue .. "~\\textbf{" .. p.volume .. "}" end
    if p.number then venue = venue .. "(" .. p.number .. ")" end
    if p.pages then venue = venue .. ",~" .. p.pages end
  else
    venue = "\\href{https://arxiv.org/abs/" .. p.eprint .. "}{arXiv:" .. p.eprint .. "}"
  end
  if p.year then
    local event = p.eventtitle and p.eventtitle .. "~" or ""
    venue = venue .. "~(" .. event .. p.year .. ")"
  end
  if p.note then
    local note = chinese and (p.notezh or (p.note == "Accepted" and "已录用")) or p.note
    venue = venue .. "\\dotsep\\textcolor{accent}{" .. note .. "}"
  end
  return venue
end

local function printgroup(group, from, to, only)
  if group == "short" then
    for _, key in ipairs(cvdata.shortlist) do
      local entry = assert(cvdata.entries[key], "Unknown paper: " .. key)
      printgroup(entry.type, nil, nil, key)
    end
    return
  end
  local papers = groups[group]
  local previous
  for i, entry in ipairs(papers) do
    local p = entry.fields
    local year = tonumber(p.year) or math.huge -- accepted, no issue yet
    if (not only or only == entry.key) and (not from or year >= from) and (not to or year <= to) then
      if previous and previous ~= year then tex.sprint("\\newyeartrue") end
      previous = year
      local preprint = p.eprint and "https://arxiv.org/abs/" .. p.eprint
      local url = p.doi and "https://doi.org/" .. p.doi or (chinese and p.urlzh) or p.url or preprint
      local access = ""
      if preprint and group ~= "unpublished" then
        access = "\\paperaccess{" .. preprint .. "}{arXiv}"
      elseif p.pdfurl then
        access = "\\paperaccess{" .. p.pdfurl .. "}{PDF}"
      end
      local label = "\\ordinarylabel"
      if only then label = cvdata.symbols[entry.key] or label
      elseif p.selected == "true" then label = "\\selectedlabel" end
      tex.sprint(string.format("\\paper{%s%02d}{%s}{%s}{%s}{%s}{%s}{%s}{%s}{%s}", prefixes[group], #papers-i+1,
        url, title(p.title), authors(p.author), reference(p), entry.key, p.titlezh or p.title, label, access))
    end
  end
end
return printgroup
