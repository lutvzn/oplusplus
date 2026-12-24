-- Library code that is loaded when a program first needs it: levels, errors, and that it works without the globals.
print(pcall(function() setfenv(1) end)) print(pcall(function() local x = getfenv(100) end)) print(pcall(function() local x = getfenv("x") end))
print(pcall(function() module() end)) print(pcall(dofile, "/none"))
print(getfenv() == _G, getfenv(1) == _G, getfenv(print) == _G, getfenv(0) == _G)
local e = setmetatable({}, { __index = _G })
local function f() x = 1 local r = getfenv(1) return r end
print(setfenv(f, e) == f, f() == e, e.x, x, getfenv(f) == e)
local function g() setfenv(1, e) y = 2 return y end
print(g(), y, e.y)
local co = coroutine.wrap(function() setfenv(1, e) coroutine.yield(getfenv(1) == e) return getfenv(0) == _G end)
print(co(), co())
local m = {} package.seeall(m) print(m.print == print)
module("some.name", package.seeall) print(_NAME, _PACKAGE, _M == some.name)
print(pcall(function() setfenv(1, nil) end)) print(loadfile("/none")) print(debug.getfenv(print) == _G, (debug.setfenv(f, e)) == f, debug.getfenv(f) == e)
if not jit then print(pcall(function() table.setn({}, 1) end)) print(os.execute("exit 3"), gcinfo() > 0) end
