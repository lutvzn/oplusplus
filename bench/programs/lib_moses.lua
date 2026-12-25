local M = require "moses"
local n = 0 for r = 1, 150 do
  local a = M.range(1, 1000) local b = M.map(a, function(v) return v * v end) local c = M.filter(b, function(v) return v % 2 == 0 end)
  n = n + M.reduce(c, function(x, y) return x + y end) + #M.unique(M.map(a, function(v) return v % 50 end)) + #M.flatten { a, { b, c } }
end print(("%d"):format(n))
