-- Keep typography in TeX and bilingual records in UTF-8 JSON.
require("lualibs")
local function read(name)
  local f = assert(io.open("data/" .. name .. ".json", "r"))
  local data = assert(utilities.json.tolua(f:read("*a")))
  f:close()
  return data
end
local profile, site = read("academic"), read("site")
local lang = token.is_defined("ChineseCV") and 2 or 1
local short = token.is_defined("ShortCV")
local M = {entries = {}, shortlist = {}, tutorial = site.teachings.ai4pde.url,
  email = site.email, github = site.github, software = site.software}

local function plain(value)
  local s = type(value) == "table" and value[lang] or value
  assert(type(s) == "string" and not s:find("[\\{}]"), "Expected plain text")
  return (s:gsub("([%%&#$_])","\\%1"))
end
local function emit(name, ...)
  local args = {...}
  for i,v in ipairs(args) do args[i] = "{" .. v .. "}" end
  return "\\" .. name .. table.concat(args)
end
local function link(url, text) return emit("external",url,text) end
function M.intro() tex.sprint(plain(profile.intro)) end
-- A related work inherits the topic symbol in the short edition without
-- adding a link on page one or changing the homepage's selection.
local colors = {"teal","accent","blue"}
M.featured, M.symbols = {}, {}
for _,topic in ipairs(profile.topics) do
  local mark = assert(site.areas[topic.area]).mark
  local symbol = emit("topiclabel",mark,colors[mark+1])
  for _,ref in ipairs(topic.links) do
    M.featured[ref[1]], M.symbols[ref[1]] = true, symbol
  end
  for _,key in ipairs(topic.related or {}) do M.symbols[key]=symbol end
end
function M.topics()
  for _,t in ipairs(profile.topics) do
    local area = assert(site.areas[t.area])
    local refs = {}
    for _,ref in ipairs(t.links) do
      local p = assert(M.entries[ref[1]], "Unknown paper " .. ref[1]).fields
      local caption = ref[2] .. (p.year and "~" .. p.year or "")
      if p.note == "Accepted" then caption = caption .. "\\acceptednote" end
      refs[#refs+1] = emit("paperref", ref[1], caption)
    end
    local description = plain(t.description):gsub("\n","\\\\")
    tex.sprint(emit("topic", area.mark, colors[area.mark+1], plain(area.name), table.concat(refs,"\\dotsep "), description))
  end
end
function M.grants()
  for _,group in ipairs(read("grants")) do
    if not short then tex.sprint(emit("subheading",plain(group.funder))) end
    for _,p in ipairs(group.projects) do
      local pi = p.role == "pi"
      if not short or pi then
        local role = short and group.abbr or (pi and "\\pirole" or "\\corole")
        tex.sprint(emit("grant",p.period,plain(p.title),role,plain(p.program),p.id))
      end
    end
  end
end
function M.talks()
  for _,talk in ipairs(read("talks")) do
    local occasions = {}
    for _,v in ipairs(talk.venues) do
      local name = plain(v.venue)
      if v.slides then
        local item = assert(site.talks[v.slides])
        occasions[#occasions+1] = emit("occasion",item.date,link(item.url,name))
      else
        occasions[#occasions+1] = emit("occasion",plain(v.date),name)
      end
    end
    tex.sprint(emit("talkgroup",plain(talk.title),table.concat(occasions)))
  end
end
function M.courses(group)
  for _,c in ipairs(read("teaching")[group]) do
    local name = plain(c.name)
    if c.slides then name = link(assert(site.teachings[c.slides]).url,name) end
    tex.sprint(emit("course",plain(c.period),name,c.code))
  end
end
function M.people()
  local years, current, former = {},{},{}
  for _,s in ipairs(site.students) do
    local name = plain({s.name,s.nameZh})
    local start, finish = s.period[1],s.period[2]
    if s.status == "current" then
      assert(s.type=="phd","Add a heading for the new student type")
      if not current[start] then years[#years+1]=start; current[start]={} end
      table.insert(current[start],name)
    else
      local role = s.type=="phd" and {"Ph.D.","博士"} or {"Postdoctoral Researcher","博士后"}
      local job = s.position and plain(s.position):gsub("^First position: ",""):gsub("^.- · ","") or ""
      job = job:gsub("Postdoc at ","Postdoctoral Fellow, "):gsub("Professor of Institute","Professor, Institute")
      former[#former+1] = emit("alumnus",start.."–"..finish,name,plain(role),job)
    end
  end
  table.sort(years,function(a,b) return a>b end)
  for _,y in ipairs(years) do
    local names = current[y]
    local list = #names == 2 and emit("studentpair",names[1],names[2]) or table.concat(names,plain({", ","、"}))
    tex.sprint(emit("cohort",y,list))
  end
  tex.sprint("\\alumniheading")
  for _,record in ipairs(former) do tex.sprint(record) end
end
function M.service()
  for _,event in ipairs(profile.service) do
    local years={}
    for _,d in ipairs(event.years) do years[#years+1]=emit("href",d[2],d[1]) end
    tex.sprint(emit("service",table.concat(years,plain({", ","、"})),plain(event.role),plain(event.meeting),
      event.detail and plain(event.detail) or ""))
  end
end
return M
