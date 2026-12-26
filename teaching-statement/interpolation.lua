-- Evaluate both degree-ten interpolants from their nodes. The two panels
-- use identical axes. Dots mark the data, including the two endpoints.
return function(kind, measure)
  local x, w = {}, {}
  local function f(t) return 1 / (1 + t*t) end
  for k = 0, 10 do
    x[k+1] = kind == "uniform" and k-5 or -5*math.cos(math.pi*k/10)
  end
  for i,a in ipairs(x) do
    w[i] = f(a)
    for j,b in ipairs(x) do
      if j ~= i then w[i] = w[i] / (a-b) end
    end
  end
  local function p(t)
    local sum = 0
    for i,weight in ipairs(w) do
      local part = weight
      for j,b in ipairs(x) do
        if i ~= j then part = part * (t-b) end
      end
      sum = sum + part
    end
    return sum
  end
  if measure then
    local err = 0
    for i = 0, 10000 do
      local t = i / 1000 - 5
      err = math.max(err, math.abs(p(t) - f(t)))
    end
    tex.sprint(string.format("%.2f", err))
    return
  end
  local function draw(fn,style)
    local points = {}
    for k = 0, 256 do
      local t = 10*k/256 - 5
      points[k+1] = string.format("(%.5f,%.5f)", t, fn(t))
    end
    tex.sprint("\\draw[" .. style .. "] " .. table.concat(points,"--") .. ";")
  end
  draw(f, "soft,dashed,line width=.9pt")
  draw(p, "accent,line width=1.1pt")
  for _,t in ipairs(x) do
    tex.sprint(string.format("\\fill[teal] (%.5f,%.5f) circle[radius=1.65pt];", t, f(t)))
  end
end
