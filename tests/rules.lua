-- What Lua 5.1 and LuaJIT do in another way than Lua 5.5. tests/rules.txt has what LuaJIT prints for this.
local function t(name, f, ...) local r = {pcall(f, ...)} local n = 0 for k in pairs(r) do if k > n then n = k end end for i = 1, n do r[i] = tostring(r[i]):gsub("0x%x+", "ADDR") end print(name, table.concat(r, " | ")) end
t("len meta", function() return #setmetatable({1,2}, {__len = function() return 9 end}) end)
t("pairs meta", function() local n = 0 for k in pairs(setmetatable({1,2}, {__pairs = function() return next, {}, nil end})) do n = n + 1 end return n end)
t("ipairs meta", function() local n = 0 for k in ipairs(setmetatable({}, {__index = function(t, i) if i < 4 then return i end end})) do n = n + 1 end return n end)
t("gc table", function() local hit = false do setmetatable({}, {__gc = function() hit = true end}) end collectgarbage() collectgarbage() return hit end)
t("gc proxy", function() local hit = false do getmetatable(newproxy(true)).__gc = function() hit = true end end collectgarbage() collectgarbage() return hit end)
t("lt mixed", function() local m = {__lt = function() return true end} return setmetatable({}, m) < setmetatable({}, {__lt = m.__lt}), setmetatable({}, m) < 1 end)
t("lt diff", function() return setmetatable({}, {__lt = function() return true end}) < setmetatable({}, {__lt = function() return true end}) end)
t("le by lt", function() local m = {__lt = function(a, b) return a.v < b.v end} return setmetatable({v=1}, m) <= setmetatable({v=2}, m) end)
t("eq diff", function() return setmetatable({}, {__eq = function() return true end}) == setmetatable({}, {__eq = function() return true end}) end)
t("concat meta", function() return setmetatable({}, {__concat = function(a, b) return "c" end}) .. 1, 1 .. setmetatable({}, {__concat = function(a, b) return "d" end}) end)
t("unm", function() return -setmetatable({}, {__unm = function(a, b) return rawequal(a, b) end}) end)
t("tostring meta", function() return tostring(setmetatable({}, {__tostring = function() return "hi" end})), tostring(setmetatable({}, {__name = "N"})), tostring(setmetatable({}, {__tostring = function() return 5 end})) end)
t("index chain", function() return setmetatable({}, {__index = setmetatable({a = 1}, {__index = {b = 2}})}).b end)
t("call meta", function() return setmetatable({}, {__call = function(self, ...) return select("#", ...) end})(1, 2, nil) end)
t("mode", function() local w = setmetatable({}, {__mode = "k"}) w[{}] = 1 collectgarbage() return next(w) end)
t("find range", function() return ("abc"):find("", 10), ("abc"):find("", 4), ("abc"):find("b", -1), ("abc"):find("", 5, true) end)
t("running", function() return coroutine.running() end)
t("isyieldable", function() return coroutine.isyieldable and coroutine.isyieldable() end)
t("rep", function() return ("ab"):rep(3, "-"), ("x"):rep(0), ("x"):rep(-1) end)
t("format", function() return string.format("%q", "a\n\0\r\"\\b\1272"), string.format("%5.1f|%-5d|%05d|%+d|%x|%X|%o|%c|%e|%g|%a", 3.14159, 42, 42, 42, 255, 255, 8, 65, 12345.678, 1e20, 1) end)
t("format2", function() return string.format("%s %s %s", nil, true, {} ~= nil), string.format("%10.3s|", "abcdef"), string.format("%i", 42.7), string.format("%d", -3.9), string.format("%u", 5), string.format("%x", -1) end)
t("format3", function() return string.format("%d", "10"), string.format("%s", setmetatable({}, {__tostring = function() return "T" end})), string.format("%.3f", 2/3), string.format("%%"), string.format("%5s%-5s|", "a", "b") end)
t("format q num", function() return string.format("%q", 1) end)
t("numbers", function() return 1e15, 1e16, 123456789012345678, 0.1, 1/3, -0.0, 1e100, 2^53, 100, 1e14, 3.0, 1/0, -1/0, 0x10, 1e300 * 1e10 end)
t("nan", function() return tostring(0/0):gsub("-", ""), 0/0 ~= 0/0 end)
t("tonumber", function() return tonumber("0x10"), tonumber("  12  "), tonumber("1e1"), tonumber("abc"), tonumber("10", 2), tonumber("zz", 36), tonumber("8", 8), tonumber(""), tonumber("0x"), tonumber("1 2"), tonumber("0x1p4"), tonumber("inf"), tonumber("nan"), tonumber("-0x10"), tonumber("7fffffff", 16), tonumber("-ff", 16) end)
t("tonumber nil", function() return tonumber(nil), tonumber(true), tonumber({}) end)
t("math", function() return math.huge, math.pi, math.floor(3.7), math.floor(-3.7), math.ceil(3.2), math.fmod(-7, 3), math.fmod(7, -3), math.modf(3.7), math.modf(-3.7), math.modf(1/0) end)
t("math2", function() return math.log(8, 2), math.log(100, 10), math.log10(1000), math.log(0), math.ldexp(1, 10), math.frexp(8), math.pow(2, 0.5), math.sqrt(2), math.abs(-5), math.max(1, 2.5), math.min(3, 1) end)
t("math3", function() return math.floor("3.7"), math.deg(math.pi), math.rad(180), math.sinh(1), math.cosh(1), math.tanh(1), math.atan2(1, 2), math.atan(1), math.exp(1) end)
t("table", function() local a = {1,2,3} return table.insert(a, 4), table.remove(a, 1), table.concat(a, ","), table.maxn({1, [10] = 2, [3.5] = 1}), #a, table.remove({}), table.remove(a, 7), select("#", table.remove({})) end)
t("table2", function() local a = {1,2,3} table.insert(a, 2, 9) table.insert(a, 5, 8) return table.concat(a, "-", 2, 4), table.getn(a), table.concat({}, "x"), table.concat({1, 2.5, "z"}) end)
t("table.move", function() return table.concat(table.move({1,2,3}, 1, 3, 2), ","), table.pack, table.unpack end)
t("unpack", function() return unpack({1, 2, 3}, 2), unpack({1, 2}, 1, 3) end)
t("select", function() return select(-1, 1, 2, 3), select("#"), select(2, "a", "b", "c") end)
t("next", function() return next({}), next({5}), rawequal("a", "a"), rawget({7}, 1), type(rawset({}, 1, 2)) end)
t("strings", function() return ("abc"):byte(1, -1), ("abc"):sub(-2), ("abc"):sub(2, 10), ("abc"):sub(0), ("abc"):upper(), ("abc"):reverse(), ("abc"):len(), string.char(72, 105) end)
t("gsub", function() return ("hello world"):gsub("o", "0", 1), ("abc"):gsub("%w", "%0%0"), ("abc"):gsub("", "-"), ("abc"):gsub("b", {b = 1}), ("abc"):gsub("b", function() end), ("a.b"):gsub("%.", "%%") end)
t("gmatch", function() local r = {} for k, v in ("a=1, b=2"):gmatch("(%w+)=(%w+)") do r[#r + 1] = k .. v end for w in ("one two"):gmatch("%a+") do r[#r + 1] = w end return table.concat(r, ";") end)
t("patterns", function() return ("  x "):match("^%s*(.-)%s*$"), ("f(a(b)c)d"):match("%b()"), ("THE (quick) fox"):find("%((%a+)%)"), ("abc"):match("()b()"), ("x\0y"):match("%z"), ("ab1"):match("%g+"), ("hello"):match(".-(l+)"), ("THE END"):find("%f[%a]%a+%f[%A]", 2) end)
t("dates", function() return os.date("!%Y-%m-%d %H:%M:%S", 0), os.date("!*t", 86400).day, os.time({year = 2020, month = 1, day = 1, hour = 12}) - os.time({year = 2019, month = 12, day = 31, hour = 12}), type(os.clock()), os.getenv("NOPE") end)
t("getinfo f", function() local i = debug.getinfo(function(a, b, ...) end, "uL") local n = 0 for _ in pairs(i.activelines) do n = n + 1 end return i.nparams, i.isvararg, n, i.istailcall end)
t("locals", function(a, ...) local x = 5 return debug.getlocal(1, 1), debug.getlocal(1, 2), debug.getlocal(1, -1), debug.getlocal(function(q, r) end, 2), debug.setlocal(1, 2, 7), x end, 1, 2, 3)
t("upvalues", function() local a, b = 1, 2 local function f() return a, b end local function g() return b end return debug.getupvalue(f, 1), debug.setupvalue(f, 1, 9), a, debug.upvalueid(f, 2) == debug.upvalueid(g, 1), debug.getupvalue(string.gmatch("a", "a"), 1) end)
t("env", function() local f = setfenv(function() return zork end, {zork = 5}) return f(), getfenv(f).zork, getfenv(0) == _G, getfenv(print) == _G, debug.getfenv(f).zork end)
t("env2", function() local function f() x1 = 3 return getfenv(1).x1 end setfenv(f, setmetatable({}, {__index = _G})) return f(), x1 end)
t("load", function() local parts = {"return ", "1", "+2", nil} local i = 0 return load(function() i = i + 1 return parts[i] end)(), load("return ...", "c", "t", {})(4), load("x y"), load("\27x", "b", "t"), loadstring("return zz", "n") ~= nil end)
t("load env", function() return load("return q", "c", "bt", {q = 8})(), pcall(load("error('e')", "=nm")), pcall(load("error('e')", "@f.lua")), pcall(load("error('e')", "text code")) end)
t("xpcall args", function() return xpcall(function(...) return select("#", ...) end, print, 1, 2, 3), xpcall(function() error("z") end, function(m) return "H" .. m:sub(-1) end) end)
t("errors", function() return pcall(error), pcall(error, nil), pcall(error, {}), pcall(error, "s", 0), pcall(error, "s", 1) end)
t("coroutine", function() local c = coroutine.create(function(a) local b = coroutine.yield(a + 1) error("oops") end) return coroutine.resume(c, 1), coroutine.status(c), coroutine.resume(c, 5), coroutine.status(c), coroutine.resume(c) end)
t("yield pcall", function() local c = coroutine.wrap(function() local ok, v = pcall(function() return coroutine.yield(1) + 1 end) coroutine.yield(v) for k in (function() return coroutine.yield(3) end) do coroutine.yield(k) end return "end" end) return c(), c(41), c(), c(7), c(), c(nil) end)
t("yield meta", function() local c = coroutine.wrap(function() return setmetatable({}, {__index = function(t, k) return coroutine.yield(k) end}).foo .. "!" end) return c(), c("bar") end)
t("sort", function() local a = {5, 2, 8, 1} table.sort(a, function(x, y) return x > y end) return table.concat(a, " ") end)
t("goto", (load("local n = 0 ::top:: n = n + 1 if n < 5 then goto top end do goto done end n = 100 ::done:: return n")) or function() end)
t("escapes", loadstring('return "\\x41\\u{48}\\z\n   b\\065\\10c"') or function() end)
t("long", function() return [==[
a]]b]==], #"\r\n" end)
t("int ops", function() return 7 % 3, -7 % 3, 7 % -3, 5.5 % 2, -5.5 % 2, 2^10, 10 / 2, 7 / 2, 1 % (1/0), -1 % (1/0), 5 % 0 ~= 5 % 0 end)
t("string arith", function() return "10" + 5, "3" * "4", 10 .. 20, -"2", "0x10" + 0, "1e1" * 1, 1 < 2, "a" < "b", "10" == 10 end)
t("for", function() local r = {} for i = 1, 3 do r[#r + 1] = i end for i = 3, 1, -1 do r[#r + 1] = i end for i = 0, 1, 0.25 do r[#r + 1] = i end for i = 1, 0 do r[#r + 1] = "x" end return table.concat(r, " ") end)
t("names", function() local r = {} for k in pairs(_G) do r[#r + 1] = k end for _, l in ipairs{"string", "table", "math", "os", "io", "debug", "coroutine", "package", "jit", "bit"} do for k in pairs(_G[l]) do r[#r + 1] = l .. "." .. k end end table.sort(r) return table.concat(r, " ") end)
t("package", function() return type(package.loaders), package.searchers, package.config:sub(1, 1), type(package.preload), package.loaded._G == _G, package.searchpath("nope", "./?.lua;./x/?.lua") end)
t("io", function() local n = os.tmpname() local f = assert(io.open(n, "w")) local w = f:write("1 2.5\nline two\n\nlast") f:seek("set") f:close() local r = {io.type(f), type(w)} f = io.open(n) r[#r + 1] = f:read("*n") r[#r + 1] = f:read("*n") r[#r + 1] = f:read("*l") r[#r + 1] = f:read("*L") r[#r + 1] = f:read(0) r[#r + 1] = f:read("*a") r[#r + 1] = tostring(f:read("*a")) r[#r + 1] = tostring(f:read("*l")) f:close() for a, b in io.lines(n, 1, "*l") do r[#r + 1] = a .. "/" .. tostring(b) end os.remove(n) return unpack(r) end)
t("os errs", function() return os.remove("/nonexistent/x"), os.rename("/nonexistent/x", "/y"), io.open("/nonexistent/x") end)
t("tostring f", function() return tostring(print):sub(1, 9), tostring(function() end):sub(1, 9), type(io.stdout), tostring(io.stdout):sub(1, 6) end)
t("assert", function() return select("#", assert(1, 2, 3)), pcall(assert, false), pcall(assert, nil, "m"), pcall(assert, false, {}) end)
t("jit", function() local f, r = function() local s = 0 for i = 1, 1000 do s = s + i end return s end, {} jit.off(f) r[1] = f() jit.on(f, true) r[2] = f() jit.off() r[3] = jit.status() r[4] = f() jit.on() r[5] = jit.status() jit.flush() jit.flush(f) return r[1], r[2], r[3], r[4], r[5], pcall(jit.off, 5), pcall(jit.opt.start, "bad"), pcall(jit.opt.start, 2, "+cse", "hotloop=10") end)
t("clear", function() local clear, new = require("table.clear"), require("table.new") local a = new(4, 4) a[1], a.x = 1, 2 clear(a) return next(a), #a end)
t("util", function() local u = require("jit.util") local i = u.funcinfo(function(a, b, ...) return a end) return i.linedefined == i.lastlinedefined, i.params, i.isvararg, u.funcinfo(print).ffid ~= nil end)
t("profile", function() local p, n = require("jit.profile"), 0 p.start("i2", function(th, samples, state) n = n + samples assert(#state == 1 and type(p.dumpstack(th, "fl;", 3)) == "string") end) local e = os.clock() + 0.2 while os.clock() < e do end p.stop() return n > 5 end)
t("large loops", function()
  local r = {}
  local function run(a, b, c) local n, s, last = 0, 0, 0 for i = a, b, c do n = n + 1 s = s + (i + 1) - (i - 1) + i * 2 % 7 last = i if n >= 300 then break end end r[#r + 1] = string.format("%d %.17g %.17g", n, s, last) end
  for _ = 1, 100 do r = {}
    run(1, 1000, 1) run(2^53 - 200, 2^53 + 50, 1) run(2^53 - 3, 2^53 - 1, 1) run(-2^53 - 4, -2^53 + 400, 2) run(1, math.huge, 1) run(1, 2^60, 2^52) run(2^49 - 5, 2^49 + 5, 1) run(2^50, 2^50 + 900, 3) run(5, -math.huge, -2^51) run(1, 3, 0.5) run(2^62, 2^63, 2^60) run(3, 1, 1)
  end
  return table.concat(r, ", ") end)
t("rounding", function()
  local function f(a, b) return a + b, a - b, a * b, -a end
  local s, o = 2^53 - 1000, { v = 2^53 - 500 }
  for i = 1, 3000 do s = s + 1 o.v = o.v + 3 f(i, i) end
  local p = 1 for i = 1, 100 do p = p * 3 end
  local z = 0 for i = 1, 200 do z = z + 1 / (0 * -i) end
  return string.format("%.17g %.17g %.17g %.17g", s, o.v, p, z), f(2^53 - 1, 2) end)
-- Results of functions that pass 2^53 in the middle of a compiled loop.
for _, b in ipairs { 2^53, 2^53 - 1, 2^53 + 2, 2^60, 2^62, -2^53, -2^53 - 2, 9e18 } do
  for _, src in ipairs { "-math.floor(b)", "math.ceil(b) + 1", "math.floor(b) + math.floor(b)", "math.abs(math.floor(b)) + 1", "-math.abs(-math.floor(b))", "math.floor(i < 250 and 1.5 or b) - 1", "math.floor(b * (i % 3 + 1)) * 3" } do
    local f = assert(loadstring("local n, b, z = ... local m, s, c = 0, 0 for i = 1, n do c = " .. src .. " if c < z then m = m + 1 end s = s + c end return string.format('%d %.17g %.17g', m, s, c), tostring(c)"))
    print(b, src, f(300, b, 0))
  end
end
-- Sums in compiled loops whose numbers stay small for a while and then don't.
do
  local function run(name, n, s, f) local a, b, c = f(n, s) print(name, string.format("%.17g %.17g %.17g", a, b or 0, c or 0)) end
  for _, from in ipairs { 0, 2^45, 2^46 - 100, 2^52 - 100, 2^53 - 100, -2^52 + 50, -2^53 + 90 } do
    run("count " .. from, 400, from, function(n, s) for i = 1, n do s = s + 1 end return s end)
    run("down " .. from, 400, from, function(n, s) for i = 1, n do s = s - 3 end return s end)
    run("two " .. from, 400, from, function(n, s) local v = from for i = 1, n do v = v + 1 s = s + v end return s, v end)
    run("jump " .. from, 400, from, function(n, s) local t = {} for i = 1, n do t[i] = i < 300 and i or 2^50 + i end for i = 1, n do s = s + t[i] end return s end)
    run("fixed " .. from, 400, from, function(n, s) local x, r = from, 0 for i = 1, n do r = r + x s = s - x end return s, r end)
    run("chain " .. from, 400, from, function(n, s) local r = 1 for i = 1, n do s = s + bit.band(i, 7) + r r = r + r % 5 + 1 end return s, r end)
    run("self " .. from, 60, from, function(n, s) local r = 1 for k = 1, 5 do r = 1 for i = 1, n do r = r + r s = s + i end end return s, r end)
    run("call " .. from, 400, from, function(n, s) local o = { v = s } local function add(o, x) o.v = o.v + x return o.v end local r = 0 for i = 1, n do r = r + add(o, i % 9) end return r, o.v end)
    run("list " .. from, 200, from, function(n, s) local t = { 70368744177663, -70368744177664, 70368744177664, 9007199254740991, 3 } local x for i = 1, n do local k = i % 5 + 1 x = t[k] + t[(k + 1) % 5 + 1] s = s + (t[k] - i) t[k] = t[k] + 1 end return s, x, t[1], t[2], t[3], t[4] end)
    run("undo " .. from, 400, from, function(n, s) local b, d, t, c = -1, 65537, { 1, 2 }, 5 for i = -20, n do c = c + i + (-i - c) b = i * (b + i + math.abs(9007199254740992)) if b > 1e100 then b = 0 end b = t[2] c = math.floor(c) + 0 end return s, c, b end)
    run("product " .. from, 400, from, function(n, s) local r = 0 for i = 1, n do r = r + (s + i) * (i - 200) * .5 end return r, 1 / ((from == 0 and 0 or 1) * -n) end)
  end
end
