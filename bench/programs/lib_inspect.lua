local i = require "inspect"
local t = {} for k = 1, 200 do t[k] = { id = k, name = "item" .. k, pos = { x = k, y = -k }, on = true } end
local n = 0 for r = 1, 25 do n = n + #i(t) end print(n)
