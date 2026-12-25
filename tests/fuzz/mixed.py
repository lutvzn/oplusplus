# For LuaJIT mode: loops and functions where whole numbers and floats mix, lists read where nothing is, whole floats as
# keys, powers, calls of built-in functions in calls, several bytes at once, `assert`, iterators written in Lua, and
# coroutines that share variables.
import random, sys
R = random.Random(int(sys.argv[1])); c = R.choice
print("""local bit = require('bit') local band, bor, bxor, bnot, shl, shr, rol, tobit = bit.band, bit.bor, bit.bxor, bit.bnot, bit.lshift, bit.rshift, bit.rol, bit.tobit
local floor, sqrt, abs, max, min, byte, huge = math.floor, math.sqrt, math.abs, math.max, math.min, string.byte, math.huge
local function show(v) if type(v) == 'number' then return ('%.11g'):format(v + 0) end if type(v) == 'table' then return 't' .. #v end return (tostring(v):gsub('0x%x+', '')) end
local function out(...) local t = {} for i = 1, select('#', ...) do t[i] = show((select(i, ...))) end print(table.concat(t, ' ')) end
local function range(n) return function(n, i) if i < n then return i + 1, i * 2 end end, n, 0 end
local function step(a, b, s) return function() a = a + s if a <= b then return a, a / 2 end end end
local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function len(a) return sqrt(dot(a, a)) end
local function sub(a, b) return a[1] - b[1], a[2] - b[2], a[3] - b[3] end
local function pick(x, y, z) return bor(band(x, y), band(bnot(x), z)) end
local function mix(x, n) return tobit(rol(bxor(x, shl(x, 3)), n)) end
local function whole(x) return floor(sqrt(abs(x))) end
local function three(s, i) local a, b, c = byte(s, i, i + 2) return a, b, c end
local C = {} C.__index = C function C:get(d) return self.v + d end function C:set(v) self.v = v return self end
local function obj(v) return setmetatable({v = v}, C) end
local text = ('The quick brown fox jumps over the lazy dog'):rep(4)
local shared = 0""")
def num(d=0):
    if d > 2 or R.random() < .25: return c(["i", "n", "m", "shared", str(R.randint(-3, 9)), "0.5", "2.5", "1.0", "u[1]", "v[2]", "o:get(1)", "(l[i % 9 + 1] or 2)"])
    a = lambda: num(d + 1)
    w = lambda: f"({num(d + 1)} % 1000)"
    return c([lambda: f"({a()} + {a()})", lambda: f"({a()} - {a()})", lambda: f"({a()} * {c(['2', '3', '0.5'])})", lambda: f"({a()} / {c(['2', '4', '3'])})", lambda: f"(({a()}) % {c(['5', '9', '2.5'])})",
        lambda: f"({w()} ^ {c(['2', '0.5', '3', '1.5'])})", lambda: f"(i ^ {c(['2', '0.5', '-1'])})", lambda: f"pick({w()}, {w()}, {w()})", lambda: f"mix({w()}, {R.randint(0, 31)})", lambda: f"band({w()}, bxor({w()}, {w()}))", lambda: f"bor(shl({w()}, {R.randint(0, 9)}), shr({w()}, {R.randint(0, 9)}))",
        lambda: f"whole({w()})", lambda: f"floor({w()})", lambda: f"max({w()}, floor({w()}))", lambda: f"min(abs({w()}), {a()})", lambda: "len(u)", lambda: "dot(u, v)", lambda: f"(l[{key()}] or {R.randint(0, 5)})", lambda: f"assert({w()})", lambda: f"(byte(text, {c(['i', 'i % 90 + 1', '3'])}) or 0)",
        lambda: "three(text, i % 150 + 1)", lambda: "(select(2, three(text, i)) or 1)", lambda: f"({cond(d + 1)} and {a()} or {a()})", lambda: "#l"])()
def key(): return c(["i", "i / 2", "i % 12", "i * 1.0", "i % 7 / 2", "-i", "n % 10", "i + 1", "0", "i / 1 - 1"])
def cond(d=0): return c([f"i % {R.randint(2, 9)} == 0", f"i > {R.randint(50, 190)}", f"{num(d + 2)} < {num(d + 2)}", f"l[{key()}]", f"not l[{key()}]", f"band(i, {c(['1', '3', '4'])}) ~= 0", "o.v == n", "u[1] > v[1]"])
def stmt(d=0):
    k = R.random()
    if k < .34: return f"{c(['n', 'n', 'm'])} = {num()}"
    if k < .42: return f"{c(['u', 'v'])}[{R.randint(1, 3)}] = {num(1)} % 100"
    if k < .48: return c(["u[1], u[2], u[3] = sub(v, u)", "u = {n % 9, 0, 1}", "v = {0.5, m % 5, i}", "u, v = v, u"])
    if k < .56: return c([f"g[{c(['i', 'i / 2', 'i % 30', 'i * 1.0', '0', 'i % 5 / 4'])}] = {num(1)}", f"n = n + (g[{key()}] or 1)", "l[#l + 1] = i", f"l[min(i % 8, #l) + 1] = {num(1)}", "l = {i, n, 3}"])
    if k < .62: return c([f"o:set({num(1)} % 1000)", f"o = obj({num(1)} % 50)", "shared = shared + 1", f"shared = {num(1)} % 77"])
    if k < .67: return c([f"local a, b, c = three(text, {c(['i', 'i % 40 + 1', 'i - 20'])}) n = n + (a or 1) - (b or 2) + (c or 3)", "local a, b = byte(text, i, i + 1) m = m + (a or 0) * (b or 1) % 7"])
    if k < .72: return f"assert({c(['i', 'n', 'l', 'true', 'i > 0'])}, 'x')"
    if d < 2:
        b = " ".join(stmt(d + 1) for _ in range(R.randint(1, 2)))
        if k < .78: return f"for a, b in range({c(['i % 5', '3', '12', '0'])}) do n = n + a * b {b} end"
        if k < .82: return f"for a, b in step({c(['0', '0.5', '-1'])}, {c(['4', '7.5', 'i % 6'])}, {c(['1', '0.5', '1.5'])}) do n = n + a + b {'if a > 5 then break end' if R.random() < .3 else ''} {b} end"
        if k < .87: return c([f"for a, b in ipairs(l) do n = (n + a * b) % 5000 {b} end", f"for a, b in ipairs(kids) do n = n + b:get(a) {'' if d else b} end"])
        if k < .92: return f"for {c(['j', 'k'])} = {c(['1, 4', '0.5, 3', '3, 1, -1', '1, i % 4', '1, 2.5'])} do {b} end"
        if k < .96: return f"if {cond()} then {b} else {stmt(d + 1)} end"
        return f"while n > {R.randint(5, 40)} do n = n / 2 - 1 end"
    return "n = n + 1"
for f in range(3):
    print(f"local function run{f}(n, m) local o, l, g, u, v, kids = obj({c(['1', '2.5'])}), {{1, 2, 3, 4, 5}}, {{}}, {{0, 0, 0}}, {{1, 0.5, {c(['2', '-1.5'])}}}, {{obj(1), obj(2.5), obj(0)}}")
    for _ in range(R.randint(1, 2)):
        kind = R.random()
        print("for i = %s do" % c(['1, 200', '200, 1, -1', '1, 260, 2', '0, 150', '1.0, 200']) if kind < .8 else "for i in range(200) do")
        for _ in range(R.randint(2, 5)): print(" do " + stmt() + " end")
        print(c(["", " if i % 50 == 0 then out(i, n, m, o.v, l, shared) end"]))
        print(" if not (n < 1e6 and n > -1e6) then n = 1 end if not (m < 1e6 and m > -1e6) then m = 2.5 end if not (shared < 1e6 and shared > -1e6) then shared = 0 end if #l > 40 then l = {1, 2} end for j = 1, 9 do local x = l[j] if x and not (x < 1e6 and x > -1e6) then l[j] = 1 end end for j = 1, 3 do if not (abs(u[j]) < 1e6) then u[j] = 1 end if not (abs(v[j]) < 1e6) then v[j] = 0.5 end end end")
    print("return n, m, o.v, l[1], l[2], g[1], g[2], g[2.5], g[0], u[1], u[2], u[3], v[1], v[2], shared end")
    for a in ["0, 1", "1.5, 2", "-3, 0.25"]: print(f"out(pcall(run{f}, {a})) shared = 0")
print("""local co = {} for i = 1, 3 do co[i] = coroutine.wrap(function(n) while true do shared = shared + n n = coroutine.yield(run%d(n %% 9, i)) end end) end
for i = 1, 12 do out(pcall(co[i %% 3 + 1], i)) end out(shared)""" % R.randint(0, 2))
