# Hot loops with string methods, pcall, operators on objects, recursion, lists with holes, pairs, math functions, globals
# and conditions, functions that go another way late. No `#` of a list with holes: that may be one of several.
import random, sys
R = random.Random(int(sys.argv[1])); c = R.choice
print("""local V = {} V.__index = V
local function new(x) return setmetatable({x = x, n = 0}, V) end
V.__add = function(a, b) return new((type(a) == 'table' and a.x or a) + (type(b) == 'table' and b.x or b)) end
V.__sub = function(a, b) if type(b) == 'number' then return a.x - b end return new(a.x - b.x) end
V.__mul = function(a, b) return 3 end
V.__eq = function(a, b) return a.x == b.x end V.__lt = function(a, b) return a.x < b.x end V.__le = function(a, b) return a.x <= b.x end
V.__call = function(s, p, q) s.n = s.n + 1 return s.x + (p or 1) end
function V.get(s) return s.x end function V.put(s, x) s.x = x return s end function V.step(s, d) return s:put(s:get() + d) end
local function show(v) if type(v) == 'number' then return math.type(v) == 'float' and ('%.10g'):format(v) .. 'f' or tostring(v) end if getmetatable(v) == V then return 'V' .. show2(v.x) .. ',' .. v.n end if type(v) == 'table' then return '#' .. #v end return (tostring(v):gsub('0x%x+', '')) end
function show2(v) return math.type(v) == 'float' and ('%.10g'):format(v) .. 'f' or tostring(v) end
local function out(...) local t = table.pack(...) for i = 1, t.n do t[i] = show(t[i]) end print(table.concat(t, ' ')) end
local function fails(x, y) if x % y == 0 then error(x) end return x, y end
local function rec(n) if n < 2 then return n end return rec(n - 1) + rec(n - 2) end
local function down(n, a) if n <= 0 then return a end return down(n - 1, a + n) end
local up = 0 local function count(d) up = up + d return up end
local same = function(x) return x + 1 end local late = function(x) return x * 2 end local function both(x) return same(late(x)) end
G = 1 local function glob(x) G = G + x return G end""")
def num(d=0):
    o = ["i", "n", "m", "up", str(R.randint(-3, 9)), c(["0.5", "2.0", "7", "100"]), "o.x", "p.x", "#s", "#l", "l[1]", "k"]
    if d < 2:
        a = lambda: num(d + 1)
        o += [f"({a()} + {a()})", f"({a()} - {a()})", f"({a()} * {c(['2', '3', '0.5'])})", f"(i % {R.randint(2, 9)})", f"(i // {R.randint(2, 9)})",
              f"o:get()", f"p({a()})", f"(o - {a()})", f"count({R.randint(0, 2)})", f"rec(i % {R.randint(3, 9)})", f"down(i % {R.randint(3, 12)}, {a()})",
              f"#s:sub({idx()}, {idx()})", f"#s:sub({idx()})", f"(s:byte({idx()}) or -1)", f"#s:upper()", f"#('ab'):rep({R.randint(0, 4)})",
              f"select('#', s:byte(1, {R.randint(0, 5)}))", f"math.max({a()}, {a()})", f"math.{c(['max', 'min'])}({a()}, {a()}, {a()})", f"math.floor({a()})", f"(l[i % 7 + 1] or 0)", f"math.{c(['sin', 'cos', 'exp'])}({a()} % 9)", f"({a()} ^ {c(['2', '0.5', '3', '-1'])})", f"(w[{c(['i', 'i % 40', 'i * 2 % 40'])}] or 1)", f"both({a()})", "h.a", "(h.d or 0)", "G", f"glob({a()} % 5)", f"({cond(d + 1)} and {a()} or {a()})"]
    return c(o)
def idx(): return c(["i", "-i", "i % 5", "i % 9 + 1", "i % 20 - 9", "-1", "1", "3", "0", "k", "-3", "i // 40", "i // 30 + 1"])
def text(): return c(["s", "s:sub(i % 9 + 1, 60)", f"s:sub({idx()}, {idx()})", f"s:sub({idx()})", "s:upper()", "s:lower()", "q", "s:reverse()", "'x'", "s:rep(2):sub(1, 40)"])
def obj(): return c(["o", "p", "o + p", f"o + {num(1)}", f"{num(1)} + p", "o - p", f"new({num(1)})", f"o:put({num(1)})", f"p:step({R.randint(0, 2)})"])
def cond(d=0): return c([f"i % {R.randint(2, 11)} == 0", f"i > {R.randint(60, 190)}", f"i == {R.randint(60, 190)}", "o < p", "o == p", "p <= o", "o ~= p", f"{num(2)} < {num(2)}", "s == q", "#s > 3", "ok", "s:byte(1) == 97"])
def stmt(d=0):
    k = R.random()
    if k < .32: return f"{c(['n', 'n', 'm', 'k'])} = {num()}"
    if k < .42: return f"{c(['s', 'q'])} = {text()}"
    if k < .52: return f"{c(['o', 'p'])} = {obj()}"
    if k < .60: return c([f"ok, m = pcall(fails, i, {R.randint(2, 90)}) if not ok then m = 1 end", f"ok, n = pcall(o.get, p)", f"ok = pcall(fails, {num(1)}, 7)", "ok, m = pcall(pcall, fails, i, 50) m = m and 2 or 3", f"ok, m = pcall(rec, i % 7)"])
    if k < .66: return c([f"l[#l + 1] = {num()} or 0", f"l[math.min(i % 5, #l) + 1] = {num()} or 0", "l = {i, n or 1, 3}", f"l = {{x = i, {num()} or 0}}", "o.n = o.n + 1", f"o.x = {num()}", "o.y = i o.y = nil"])
    if k < .68: return f"up = {num()}"
    if k < .70: return c(["o, p = p, o", "s, q = q, s", "n, m = m, n", "n, m, k = m, k, n"])
    if k < .76: return c([f"w[{c(['i', 'i % 40 + 1', 'i % 40', '0', 'i * 3 % 40 + 1', 'i + 1'])}] = {c([num(1), 'nil', 'true and 1', '2'])}", f"h.{c('abcd')} = {c([num(1), 'nil', '1'])}", f"if i == {R.randint(60, 190)} then late = function(x) return {c(['x - 1', '3', 'x'])} end end", f"G = {num(1)}"])
    # Hash keys come in another order than in C Lua: only sums of whole numbers.
    if k < .82 and d < 2: return c([f"do local a, b = {c(['1', '7', '23', '60'])}, {c(['1', '2', '-1', '-2', '-3'])} while a > {c(['-3', '0', '1'])} and a < 90 do m = (m + (w[a] or {R.randint(0, 9)})) % 1000 {c(['a = a + b', 'a = a - 1', 'a = a + 2', 'if n > 5 then n = n % 5 end a = a - 2'])} end n = n + a end", "for a, v in pairs(l) do if type(v) == 'number' then n = n + v end end", f"for j, v in ipairs(l) do if j == {R.randint(2, 9)} then break end {stmt(2)} end", "for a, v in pairs(h) do n = n + v // 1 h[a] = v // 1 % 7 end", "for a, v in next, l do m = (m or 0) + #tostring(a) end", f"for j = 1, 4 do w[i % 9 + j] = j {stmt(2)} end"])
    if d < 2:
        b = " ".join(stmt(d + 1) for _ in range(R.randint(1, 2)))
        if k < .92: return f"if {cond()} then {b} " + (f"else {stmt(d + 1)} " if R.random() < .4 else "") + "end"
        return f"for {c(['j', 'k2', 'i'])} = 1, {c(['3', 'i % 4', '0', '20'])} do {b} end"
    return "n = n + 1"
for f in range(3):
    print(f"local function run{f}(s, q, n, m) local o, p, l, ok, k = new({c(['1', '2.5', '0'])}), new({R.randint(0, 3)}), {{1, 2, 3, 4, 5, 6, 7}}, true, 2 local w, h = {{}}, {{a = 1, b = 2, c = 3}}")
    for _ in range(R.randint(1, 2)):
        print(f"for i = {c(['1, 200', '1, 200', '200, 1, -1', '1, 300, 2'])} do")
        for _ in range(R.randint(1, 4)): print(" " + stmt())
        print(c(["", " if #s < 2 then s = 'abcdefgh' end", " if i % 50 == 0 then out(i, n, m, s, o, p, l, ok) end"]))
        print(" if n ~= n or n > 1e9 or n < -1e9 then n = 1 end if up > 1e9 or up < -1e9 or up ~= up then up = 0 end if m ~= m or m > 1e9 or m < -1e9 then m = 1 end if #l > 50 then l = {1} end if h.d ~= h.d or (h.d or 0) > 1e9 or (h.d or 0) < -1e9 then h.d = 1 end for _, a in ipairs{'a', 'b', 'c'} do local v = h[a] or 1 if v ~= v or v > 1e9 or v < -1e9 then h[a] = 1 end end if G ~= G or G > 1e9 or G < -1e9 then G = 1 end if o.x ~= o.x or o.x > 1e9 or o.x < -1e9 then o = new(1) end if p.x ~= p.x or p.x > 1e9 or p.x < -1e9 then p = new(2) end end")
    print("return s, q, n, m, o, p, l, ok, k, up, h.a, h.b, h.c, h.d, w[1], w[2], w[7], w[39], G end")
    for a in ["'abcdefghij', 'xy', 0, 1", "'aé', 'aé', 1.5, 2", "'Hello World', '', 3, 0.5"]: print(f"out(pcall(run{f}, {a})) up, G = 0, 1")
