-- As late.lua, for a program that takes the globals away before it needs that code.
local print, pcall, G = print, pcall, _G
local setfenv, getfenv, module, seeall = setfenv, getfenv, module, package.seeall
for _, k in ipairs { "type", "error", "tonumber", "select", "rawget", "rawset", "setmetatable", "getmetatable", "debug", "load", "loadstring", "package", "string", "unpack" } do G[k] = nil end
print(getfenv(1) == G, pcall(function() setfenv(1, 2) end))
module("late", seeall) a = 1 print(_NAME, G.late.a, G.a)
if jit then print(pcall(function() jit.on(1) end)) jit.off() print((jit.status())) jit.on() print((jit.status())) end
