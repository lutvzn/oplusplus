local s = require "serpent"
local t = {} for i = 1, 200 do t[i] = { id = i, name = "item" .. i, pos = { x = i, y = -i }, on = true } end
local n = 0 for r = 1, 25 do local x = s.line(t, { comment = false, sortkeys = true }) local ok, c = s.load(x) n = n + #x + #c end print(n)
