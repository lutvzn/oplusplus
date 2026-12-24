-- For Lua 5.1 mode: prints the same in Lua 5.1 and with `opp --lua51`.
local function try(f, ...) local ok, e = pcall(f, ...) return ok, ok and e or (tostring(e):gsub("^[^:]*:%d+: ", "")) end

-- Numbers print as in 5.1, whether they are integers or not.
print(_VERSION, 10 / 2, 3.0, 2 ^ 53, 1e15, 100000000000000, 99999999999999, 0.1, 1 / 3, -1e14, 1e100, 123456789012345678)
print(7 / 2 .. "", 4 / 2 .. "|" .. 2 ^ 31, table.concat({ 6 / 2, 2.5, 1e14 }, ","), ("%s %d %d"):format(8 / 2, 3.7, -3.7))
print(1 / 0, -1 / 0, 5 % 0 ~= 5 % 0, 5.5 % 0 ~= 5.5 % 0, 7 % -3, -7 % 3, tostring(8 / 4), ("x"):gsub("x", 6 / 3))
print(("abc"):sub(1.7, 2.9), ("x"):rep(2.9), string.char(65.5), ({ 1, 2, 3 })[6 / 2], math.floor(3.7), math.max(1, 4 / 2))
io.write(10 / 5, " ", 1e15, " ", 0.5, "\n")

-- Loop variables can be assigned to, and that does not change the loop.
for i = 1, 3 do local was = i i = i * 10 io.write(was, ":", i, " ") end
for k, v in ipairs { "a", "b" } do k = k + 100 v = v .. "!" io.write(k, v, " ") end
for i = 1, 2 do local f = function() i = i + 1 return i end f() io.write(f(), i, " ") end
print()

-- `arg` in functions with `...` that they do not use.
local function va(...) return arg.n, arg[1], arg[2], #arg end
local function va2(a, ...) arg[1] = "new" return a, arg.n, arg[1] end
local function va3(...) arg = { "own" } return arg[1] end
local function va4(...) local arg = { ... } return #arg end
print(va(), va(1, nil, 3), va("x", "y"), va2(1, 2, 3), va3(5), va4(1, 2))

-- Environments.
local function get() return X end
X = "global"
print(get(), getfenv(get) == _G, getfenv() == _G, getfenv(0) == _G, getfenv(print) == _G)
print(setfenv(get, { X = "own" }) == get, get(), X, getfenv(get).X)
local function make() return function() return X end end
setfenv(make, { X = "inherited" })
print(make()(), X)
local function inside() local print = print setfenv(1, { X = "inside" }) return X end
print(inside(), X)
local function nothing() return 1 end
local env = {}
setfenv(nothing, env)
print(getfenv(nothing) == env, try(setfenv, print, {}), try(setfenv, get, 1), (pcall(getfenv, 100)))
local chunk = loadstring("X = 5 return X")
local box = {}
print(setfenv(chunk, box)(), box.X, X)
for i = 1, 100 do setfenv(get, { X = i }) if get() ~= i then print("stale environment", i) end end
local sum = 0
local function add() sum = sum + step end
for i = 1, 300 do if i % 100 == 1 then setfenv(add, { step = i }) end add() end
print(sum)

-- Modules.
local function define() module("one.two", package.seeall) function hello() return "hi " .. X, _NAME, _PACKAGE end end
define()
print(one.two.hello(), package.loaded["one.two"] == one.two, require("one.two") == one.two, one.two._M == one.two)
package.preload.pre = function(name) module(name) value = 7 end
print(require("pre").value, pre.value, #package.loaders, try(module, "string.x.y"))

-- Functions that are gone since.
print(unpack({ 1, 2, 3 }), select("#", unpack({}, 1, 3)), table.getn { 1, 2 }, table.maxn { 1, [10] = 2, [2.5] = 3 }, try(table.setn, {}, 1))
table.foreach({ "a" }, print)
print(table.foreachi({ 5, 6, 7 }, function(i, v) if v == 6 then return i end end))
for w in string.gfind("a b", "%a") do io.write(w, ";") end
print(math.mod(7, 3), math.pow(2, 10), math.log10(1000), math.atan2(1, 1), math.cosh(1), math.sinh(1), math.tanh(0.5), math.ldexp(1, 4), math.frexp(8))
print(loadstring("return 1 +"), type(gcinfo()), type(collectgarbage("count")), coroutine.running())
print(coroutine.wrap(function() return type(coroutine.running()) end)(), os.execute("exit 3"), os.execute("true"), type(os.execute()))
print(type(collectgarbage("setpause", 200)), type(collectgarbage("setstepmul", 200)), load(coroutine.wrap(function() coroutine.yield("return ") coroutine.yield("42") end))())

-- What is more lenient.
print("\q\/\-", ("x"):gsub("x", "%-"), ("a.b"):gsub("%.", "%%"))
local t = { 1, 2 } table.insert(t, 5, "far") print(t[5], #t == 2 or #t == 5, table.remove({}, 3), table.remove({ 1, 2 }, 7))
local old = setmetatable({ 1 }, { __lt = function(a, b) return a[1] < b[1] end })
local new = setmetatable({ 2 }, getmetatable(old))
print(old <= new, new <= old, old >= new, old < new, not (new <= old))

-- Proxies: userdata whose metatable is filled in later.
local proxy, count = newproxy(true), 0
getmetatable(proxy).__index = function(_, k) return k .. "!" end
getmetatable(proxy).__len = function() return 42 end
print(type(proxy), proxy.x, #proxy, getmetatable(newproxy(proxy)) == getmetatable(proxy), getmetatable(newproxy()), (pcall(newproxy, 1)))
getmetatable(proxy).__gc = function() count = count + 1 end
proxy = nil
collectgarbage() collectgarbage()
print(count, pcall(error))

-- A module gets only its name.
package.preload["a.b"] = function(...) module(...) names = { ... } end
print(#require("a.b").names, select("#", require("a.b")), a.b._PACKAGE)

-- Errors get a position, also when they are numbers.
print(pcall(function() assert(false, "text") end)) print(pcall(function() assert(false) end))
print(pcall(function() error(5) end)) print(pcall(function() assert(nil, 6) end)) print(pcall(error, {}) == false)
