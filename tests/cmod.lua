-- Modules written in C: prints the same in O++ and C Lua. cmod.so has to be in package.cpath.
local c = require("cmod")
local function show(...) local t = table.pack(...) for i = 1, t.n do t[i] = tostring(t[i]):gsub("0x%x+", "ADDR") end print(table.concat(t, " ")) end
print(c.name, require("cmod.sub"), c.later, package.loaded.cmod == c, select("#", require("cmod")))
print(c.values(1, 2.5, 3.0, "7", "0x10", " 5 ", "x", nil, true, false, {}, print, c.sum, show, io.stdout, coroutine.create(print)))
show(c.stack())
local t = setmetatable({ 10, 20, 30, k = "kv" }, { __index = function(_, k) return "auto " .. k end, __len = function() return 77 end })
local r = c.tables(t)
show(r.x, r[1], r[2], r.raw, r.p, r.len, r.len2, r.rawlen, r.sum, r.sub.nine)

local p = c.point(1.5, "first") + c.point(2)
show(p:get()) show(c.point(4, "tag"):get())
show(pcall(p.get, 1)) show(pcall(p.get, io.stdout)) show(pcall(c.point, "x")) show(pcall(function() return p.x.y end))
p = nil
for _ = 1, 100 do c.point(1) end
collectgarbage() collectgarbage()
show(c.freed())

local n = c.counter(10, 5)
show(n()) show(n()) show(pcall(c.counter, 1)) show(pcall(c.counter, 1, 1.5)) show(debug.getupvalue(n, 1)) show(debug.setupvalue(n, 2, 100)) show(n())
show(c.sum == c.sum, c.counter(1, 1) == c.counter(1, 1), rawequal(c.sum, c.fail), debug.getinfo(c.sum, "S").what)
for i = 1, 7 do show(pcall(c.fail, i)) show(table.concat(c.protect(c.fail, i), " ", 1, 3)) end
show(pcall(c.fail, 5, "three")) show(c.fail(5, "one"))
for _, f in ipairs { function(a, b) return a, b, 3 end, function() error("e") end, function() error({}) end, function() error() end, function() return end } do
  local q = c.protect(f, 1, 2)
  show(q[1], q[2], q[3], q[5], q[6], q[7])
end
local function back(i, f) if i % 2 == 0 then return c.depth(i, back) end return select(1, c.depth(i, f)) end
show(pcall(back, 40, back)) show(pcall(c.depth, 3, function(...) return ... end))
local function deep(i) return c.depth(i + 2, deep) end
local ok, e = pcall(deep, 1) show(ok, e:match("C stack overflow") or e)
show(c.load("return 1 + 1")) show(c.load("return +")) show(c.load("return 6 * 7") == 0, select(2, c.load("return 6 * 7"))())
local b = c.buffers(50000) show(#b, b:sub(1, 30), b:sub(-20))
show(c.refs("a")) local function named(first) show(c.who()) end named("local value")
show(c.dump(function(a) return a * 2 end)(21))

local co = coroutine.wrap(function(...) local a, b = c.yield(...) show("resumed", a, b) return c.yield(a + b) end)
show(co(1, 2, 3)) show(co(4, 5)) show(co("last"))
show(pcall(c.yield, 1)) show(coroutine.wrap(function() return pcall(c.protect, c.yield) end)())
local function closer(name) return setmetatable({}, { __close = function(_, e) print("close", name, e) end }) end
show(c.closing(closer("a"), closer("b")))
show(c.keep("precious " .. 1))
collectgarbage("generational") show(c.keep("precious " .. 2)) collectgarbage("incremental")
show(pcall(string.rep)) show(table.unpack(table.pack(c.sum(table.unpack({ 1, 2, 3.5 })))))

-- A callback in a loop that gets compiled.
local s = 0
for i = 1, 200000 do s = s + c.sum(i, 1) end
show(s)
show(package.loadlib("/no/such.so", "f") == nil, select(3, package.loadlib("/no/such.so", "f")))
local file = package.searchpath("cmod", package.cpath)
show(select(3, package.loadlib(file, "missing")), package.loadlib(file, "luaopen_cmod_sub")(), package.loadlib(file, "*"))
