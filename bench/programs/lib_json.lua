package.path = "json/?.lua;" .. package.path
local json = require "json"
local t = {} for i = 1, 300 do t[i] = { id = i, name = "user " .. i, tags = { "a", "b\n", "c" .. i }, score = i * 1.5, ok = i % 2 == 0 } end
local n = 0 for r = 1, 40 do local s = json.encode(t) local u = json.decode(s) n = n + #s + #u + u[7].score end print(n)
