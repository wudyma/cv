-- A static, vector rendering of the homepage's radiative transfer orbit
-- (lib/orbit.ts). Sample the parameter lines of the surface instead of
-- rasterising the WebGL particles. The paths remain sharp at print scale.
local sin, cos, pi = math.sin, math.cos, math.pi
local function turn(x,y,a) return x*cos(a)-y*sin(a), x*sin(a)+y*cos(a) end
local function point(a,s,tx,rx,ry,rz)
  local wob = sin(tx)
  local b = 2.82*s + 2*a - .85 + .42*wob
  local swirl = sin(3*a + .77*s - .27*wob)
  local r = .942 + .124*sin(3*a-.83+.4*wob) + .073*cos(2*a-.88-tx*.38)
    + .17*cos(b) + .055*sin(4*a+s*3.8+.53*wob)
  local depth = sin(b)*.23 + .18*cos(2*a + 1.2*s + .39*wob) + .064*sin(3*a-1.42*s)
  local x = cos(a)*r + .043*sin(4*a+s)
  local y = sin(a)*r*.803 + depth*.85 + swirl*.045
  local z = depth*.91 + .29*sin(a+2*s) + .12*cos(3*a+.3*tx)
  x,z = turn(x,z,rx+.21*sin(tx*.62))
  y,z = turn(y,z,ry+.18*sin(tx*.72))
  x,y = turn(x,y,rz+.135*sin(tx*.59))
  return {x/(1-.105*z),-y/(1-.105*z),z}
end
local palette = {{.13,.36,.74},{.20,.19,.75},{.38,.18,.73},{.64,.29,.74}}
local function color(t,z)
  local u = math.max(0,math.min(2.999,t*3))
  local k = math.floor(u)+1
  local tone = {}
  for l=1,3 do
    local v = palette[k][l] + (u-k+1)*(palette[k+1][l]-palette[k][l])
    tone[l] = 1-(1-v)*(.83+.30*z)
  end
  return string.format("%.3f %.3f %.3f RG", table.unpack(tone))
end
return function(width,height)
  local count,pen = 24,.35
  local tx,rx,ry,rz = 0,0,0,-.48
  local lines,ns = {},32
  local left,top,right,bottom = 9,-9,-9,9
  for j=1,count do
    local s = (j-1)*2/(count-1)-1
    local line = {}
    for i=0,ns-1 do
      local p = point(i*2*pi/ns,s,tx,rx,ry,rz)
      left,right = math.min(p[1],left),math.max(p[1],right)
      bottom,top = math.min(p[2],bottom),math.max(p[2],top)
      line[i] = p
    end
    lines[j] = line
  end
  local path = {string.format("q 1 J 1 j %.3f w",pen)}
  local function xy(p)
    return string.format("%.2f %.2f",(p[1]-left)*width/(right-left),(p[2]-bottom)*height/(top-bottom))
  end
  local function control(a,b,c)
    return {b[1]+(c[1]-a[1])/6, b[2]+(c[2]-a[2])/6}
  end
  for _,line in ipairs(lines) do
    for i=0,ns-1 do
      local a,b,c,d = line[(i-1)%ns],line[i],line[(i+1)%ns],line[(i+2)%ns]
      local t = (top-(b[2]+c[2])/2)/(top-bottom)
      path[#path+1] = table.concat({color(t,(b[3]+c[3])/2),
        xy(b),"m",xy(control(a,b,c)),xy(control(d,c,b)),xy(c),"c S"}," ")
    end
  end
  tex.sprint(table.concat(path," ").." Q")
end
