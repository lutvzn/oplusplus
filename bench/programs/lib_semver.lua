local v = require "semver" local t = {}
for i = 1, 3000 do t[i] = ("%d.%d.%d"):format(i * 7 % 10, i * 13 % 20, i) end
local n = 0 for r = 1, 6 do local u = {} for i = 1, #t do u[i] = v(t[i]) end table.sort(u, function(a, b) return a < b end) n = n + u[1].patch + u[#u].patch end print(n)
