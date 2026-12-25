package.path = "tl/?.lua;tl/?/init.lua;" .. package.path
local tl = require "tl"
local h = assert(io.open("tl/teal/reader.tl")) local s = h:read("*a") h:close()
local n = 0
for r = 1, 4 do local t = tl.lex(s, "reader.tl") local ast, e = tl.parse(s, "reader.tl") n = n + #t + #ast + #e end print(n)
