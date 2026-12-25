-- Vector marks from the homepage's components/academic/seal.tsx.
-- Emit the curves in the current text colour, without a bitmap or an external renderer.
return function(mode, size)
  local sin, cos, pi = math.sin, math.cos, math.pi
  local angle = math.rad(({ -16, 28, -27, 28 })[mode + 1])
  local n = mode == 3 and 12 or 5
  local scale = size / 40
  local path = { string.format("q %.5f 0 0 %.5f %.4f %.4f cm %.2f w 1 j",
    scale, -scale, size / 2, size / 2, mode == 3 and 0.93 or 1.02) }
  for i = 0, n - 1 do
    local s = 2 * i / (n - 1) - 1
    for j = 0, 48 do
      local t = pi * j / 24
      local r = 14.1 + 2.4 * cos(2*t + 2.6*s) + 2.5 * sin(3*t + 0.8*s)
      local x, y = r * cos(t), 0.82 * r * sin(t) + 3.2 * sin(2*t + 2*s)
      if mode == 0 then
        r = 14 + 3.9 * cos(5*t + 0.82*s)
        x, y = r * cos(t), r * sin(t)
      elseif mode == 2 then
        x = (15 + 2 * cos(2*t + 2*s)) * cos(t)
        y = 9 * sin(2*t) + 3 * sin(2*t + 2.6*s)
      end
      path[#path + 1] = string.format("%.2f %.2f %s", x*cos(angle) - y*sin(angle),
        x*sin(angle) + y*cos(angle), j == 0 and "m" or "l")
    end
  end
  tex.sprint(table.concat(path, " ") .. " S Q")
end
