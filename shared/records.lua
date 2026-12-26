-- All documents read the same snapshot from their own source directory.
require("lualibs")
local M = {}

local function read(name)
  local file = assert(io.open("../data/" .. name, "r"))
  local contents = file:read("*a")
  file:close()
  return contents
end

function M.json(name)
  return assert(utilities.json.tolua(read(name .. ".json")), "Invalid JSON: " .. name)
end

-- Number the complete list before selecting papers for a shorter document.
-- Keep the bibliography in display order and also index it by citation key.
function M.bibliography(chinese)
  local parser = require("citeproc-bibtex-parser")
  local bib = assert(parser.parse(read("publications.bib")), "Invalid publications.bib")
  local prefixes = {article="J", inproceedings="C", incollection="B", unpublished="P"}
  local groups, entries = {}, {}
  for kind in pairs(prefixes) do groups[kind] = {} end
  for _, entry in ipairs(bib.entries) do
    local group = assert(groups[entry.type], "Unknown publication type " .. entry.type)
    assert(not entries[entry.key], "Duplicate citation key " .. entry.key)
    table.insert(group, entry)
    entries[entry.key] = entry
    local p = entry.fields
    entry.authors = parser.split_names(p.author)
    entry.preprint = p.eprint and "https://arxiv.org/abs/" .. p.eprint
    entry.url = assert(p.doi and "https://doi.org/" .. p.doi or (chinese and p.urlzh)
      or p.url or entry.preprint, "Missing URL for " .. entry.key)
  end
  for kind, group in pairs(groups) do
    for index, entry in ipairs(group) do
      entry.label = string.format("%s%02d", prefixes[kind], #group - index + 1)
    end
  end
  return entries, groups
end

return M
