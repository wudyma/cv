local records = dofile("../shared/records.lua")
local M = {site = records.json("site")}
local entries

local function paper(key)
  if not entries then entries = records.bibliography() end
  return assert(entries[key], "Unknown citation " .. key)
end

function M.url(key)
  return paper(key).url
end

function M.papers(keys)
  for key in keys:gmatch("[^, ]+") do
    local entry = paper(key)
    local p = entry.fields
    local venue = p.eventtitle or p.journal or p.booktitle or ("arXiv:" .. p.eprint)
    if not p.journal and not p.booktitle then
      venue = venue .. " (preprint)"
    elseif p.year then
      venue = venue .. ",~" .. p.year
    end
    if p.note then venue = venue .. " (" .. p.note:lower() .. ")" end
    local authors = table.concat(entry.authors, ", "):gsub("Zheng Ma","\\textbf{Zheng~Ma}")
    tex.sprint(string.format("\\publication{%s}{%s}{%s}{%s}{%s}",
      entry.label, entry.url, p.title, authors, venue))
  end
end

return M
