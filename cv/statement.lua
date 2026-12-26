-- Use the same local snapshot and per-category numbering as the CV.
require("lualibs")
local function read(path)
  local file = assert(io.open("../cv/" .. path, "r"))
  local value = file:read("*a")
  file:close()
  return value
end
local M = {site = assert(utilities.json.tolua(read("data/site.json")))}
local entries = {}
local function load_papers()
  local parser = require("citeproc-bibtex-parser")
  local bib = assert(parser.parse(read("publications.bib")))
  local count, prefix = {}, {article="J", inproceedings="C", incollection="B", unpublished="P"}
  for i = #bib.entries, 1, -1 do
    local entry = bib.entries[i]
    local kind = entry.type
    count[kind] = (count[kind] or 0) + 1
    local p = entry.fields
    p.label = string.format("%s%02d", prefix[kind], count[kind])
    p.authors = table.concat(parser.split_names(p.author), ", ")
    entries[entry.key] = p
  end
end

local function paper(key)
  if not next(entries) then load_papers() end
  return assert(entries[key], "Unknown citation " .. key)
end

function M.url(key)
  local p = paper(key)
  return p.doi and ("https://doi.org/" .. p.doi) or p.url or ("https://arxiv.org/abs/" .. p.eprint)
end

function M.papers(keys)
  for key in keys:gmatch("[^, ]+") do
    local p = paper(key)
    local venue = p.eventtitle or p.journal or ("arXiv:" .. p.eprint)
    if not p.journal and not p.booktitle then
      venue = venue .. " (preprint)"
    elseif p.year then
      venue = venue .. ",~" .. p.year
    end
    if p.note then venue = venue .. " (" .. p.note:lower() .. ")" end
    tex.sprint(string.format("\\publication{%s}{%s}{%s}{%s}{%s}",
      p.label, M.url(key), p.title, p.authors:gsub("Zheng Ma","\\textbf{Zheng~Ma}"), venue))
  end
end
return M
