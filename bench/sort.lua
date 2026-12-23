local x = 42
local function rnd() x = (x * 1103515245 + 12345) & 0x7fffffff return x end
local t = {} for i = 1, 500000 do t[i] = rnd() end
table.sort(t)
local u = {} for i = 1, 300000 do u[i] = rnd() end
table.sort(u, function(a, b) return a > b end)
print(t[1], t[#t], u[1], u[#u])
