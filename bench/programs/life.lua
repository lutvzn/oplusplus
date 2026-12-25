local W, H = 128, 96 local g, x = {}, 3 for y = 1, H do g[y] = {} for i = 1, W do x = (x * 16807) % 2147483647 g[y][i] = x % 3 == 0 and 1 or 0 end end
for gen = 1, 200 do local n = {} for y = 1, H do local u, r, d, o = g[(y - 2) % H + 1], g[y], g[y % H + 1], {} for i = 1, W do local l, q = (i - 2) % W + 1, i % W + 1
  local s = u[l] + u[i] + u[q] + r[l] + r[q] + d[l] + d[i] + d[q] o[i] = (s == 3 or (s == 2 and r[i] == 1)) and 1 or 0 end n[y] = o end g = n end
local c = 0 for y = 1, H do for i = 1, W do c = c + g[y][i] end end print(c)
