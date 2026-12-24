-- LuaJIT's syntax beyond Lua 5.1. What this prints with LuaJIT is in syntax.txt.
local function show(...)
  local t = {n = select("#", ...), ...}
  for i = 1, t.n do t[i] = tostring(t[i]) end
  return table.concat(t, " ")
end
local function run(...)
  for _, s in ipairs{...} do
    local f, e = loadstring(s, "=t")
    -- Only that it is refused counts, not how: the parsers differ in when they notice.
    if f then print(s, "=>", show(pcall(f))) else print(s, "=> refused") end
  end
end

-- Operators and how tightly they bind.
run("return 5 & 3, 5 | 3, 5 ~ 3, ~5, 1 << 4, -16 >> 2, -16 ~>> 2, 1 << 33, 1 << -1", "return 0xffffffff & -1, 2^40 | 0, ~0",
  "return 1 | 2 ~ 3 & 4 << 1 + 1", "return 1 + 2 << 3, 6 & 3 == 2", "return -2 ~>> 1 ~>> 0, - 3 & 7",
  "local a, b = 12, 10 return a & b, a | b, a ~ b, ~a, a << b, a >> 1, a ~>> 1, (a & b) + (a | b)", "local x = 0 for i = 1, 300 do x = (x << 1) ~ (i & 0xff) | (x >> 31) end return x",
  "return !nil, !0, !!nil, true && 1, false || 2, 1 != 2, 1 != 1, !(1 != 2) || 5 && 6", "return 7 // 2", "return not 1 == 2, !1 == 2", "return a !b")
-- Choices.
run("local a = 1 return a ? 2 : 3, !a ? 2 : 3", "local a return a ? 2 : a ? 3 : 4", "return true ? false ? 1 : 2 : 3", "return true ? nil : 3, nil ? 1 : nil", "local t = {f = 4} return true ? t.f : 0",
  "local t = {m = function(s, x) return x end} return true ? (t:m(5)) : 6, false ? 1 : t:m(7)", "return true ? {t = 1}.t : 2", "return (true ? 'a' : 'b') .. 'c', 1 < 2 ? 'y' : 'n'", "local f = function(...) return ... end return f(true ? f(1, 2) : 3)",
  "local n = 0 local function g(x) n = n + 1 return x end local r = g(false) ? g(1) : g(2) return r, n", "return true ? 1", "return 1 ? 2 : 3 ? 4 : 5", "local a, b = true ? 1 : 2, 3 return a, b", "return true and nil ? 1 : 2 or 3",
  "local r = {} for i = 1, 200 do r[#r + 1] = i % 3 == 0 ? 'a' : i % 5 == 0 ? 'b' : 'c' end return table.concat(r)")
run("local a return a ?? 5, false ?? 1, nil ?? nil ?? 3, nil ?? false ?? 3, 0 ?? 1", "local n = 0 local f = || -> n + 1 local x = 1 ?? error('no') return x, f()", "return nil ?? 1 + 1, (nil ?? 2) * 3, nil or nil ?? 4, false or nil ?? 4",
  "local s = 0 for i = 1, 200 do local v if i % 2 == 0 then v = i end s = s + (v ?? 1) end return s", "local t = {} t.x = t.x ?? 9 return t.x", "local function f() return 1, 2 end return f() ?? 3")
-- Access to what may not be there.
run("local a return a?.b, a?.b.c.d, a?.[1], a?.(1), a?.:m(2), a?.b:c(4).d, a?.'x', a?.{}", "local a = {b = {c = 1}} return a?.b.c, a?.b?.c, a.x?.c.d, a?.['b'].c, a.b.c?.x", "local a = {} return a?.b.c", "local a = false return a?.b",
  "local t = {m = function(s, x, y) return x, y end} return t:m?.(1, 2), t:n?.(3), t?.:m(4), (t:m?.(5, 6))", "local t = {m = function(s, x, y) return x, y end} local a, b, c = t:m?.(1, 2) local d, e = t:n?.(1) return a, b, c, d, e",
  "local n = 0 local f = || -> do n = n + 1 return n end local a a?.(f()) a?.[f()].x = f() return n", "local f = function(...) return ... end return f?.(1, 2, 3)", "local f = function(...) return select('#', ...) end local g return f(g?.()), f(f?.()), {g?.()}[1]",
  "local a a?.b = 1 a?.b.c += 2 a?.m() a?.:m() return a", "local a = {b = {c = 1}} a?.b.c = 5 a.b?.c += 2 a.x?.c = 1 return a.b.c, a.x", "local a, b a?.b, b = 1, 2", "local a = {} b, a?.c = 1, 2", "local t = {} return t?:f()", "local t = {} return t?.", "local t = {} t?.x",
  "local s = 0 local l = {n = 1, r = {n = 2, r = {n = 3}}} for i = 1, 200 do s = s + (l?.r?.r?.n ?? 0) + (l?.l?.r.n ?? 1) end return s", "local x = 'abc' return x?.:upper(), ('q')?.:rep(3), x:nope?.()", "return true ? nil?.x : 1", "local t = {} return t?.x ? 1 : 2, t?.x == nil, not t?.x, t?.x or 7",
  "local t = {a = 1} return -t?.a, #(t.b?.c ?? 'four'), t?.a .. t?.a, {t?.a, t.b?.c, 3}[3]")
-- Assignment with an operator.
run("local a = 1 a += 2 a *= 3 a -= 1 a /= 2 a %= 3 return a", "local a = 6 a &= 3 a |= 8 a ~= 1 a <<= 2 a >>= 1 a ~>>= 1 return a", "local s = 'a' s ..= 'b' s ..= 1 .. 2 return s", "x = 1 x += 1 local r = x x = nil return r", "local a = 2 a ^= 2", "local a, b = 1, 2 a, b += 1", "local a = 1 a + = 1", "f() += 1",
  "local n, t = 0, {5, 6} local function k() n = n + 1 return n end t[k()] += 10 t[k()] *= 2 return t[1], t[2], n", "local t = {a = {b = 1}} t.a.b += 1 t.a['b'] += t.a.b return t.a.b", "local u = 1 local f = function() u += 1 return u end f() return f(), u", "local a = 1 a += 1 a += a + a return a",
  "local t = setmetatable({}, {__index = function(t, k) return k end}) t.x ..= 'y' t[3] += 4 return t.x, t[3]", "local t, s = {}, 0 for i = 1, 200 do t[i] = i t[i] += i s += t[i] end return s", "local a = 1 local b = a ~= 2 a ~= 2 return a, b", "const a = 1 a += 1", "local a = 1 a -= 1 a = a == 0 return a", "local a = {} a.b.c += 1", "local a = 3 a += 1 b = a return b")
-- Names, constants and loops.
run("goto = 1 return goto", "local goto = 1 goto = goto + 1 return goto", "local t = {goto = 1, continue = 2, const = 3} return t.goto, t.continue, t.const", "goto x local a ::y:: do return 1 end ::x:: goto y", "local continue = 3 continue = continue + 1 return continue", "local const = 3 return const", "const = 4 return const", "local function const(x) return x end const{1} return const(5)",
  "const x = 5 return x", "const x = 5 x = 6", "const x, y = 1, 2 return x + y", "const x = 5 local x = 6", "const x = 5 do local x = 6 end", "const x = 5 return function(x) end", "const x = 5 return function() x = 1 end", "local x = 1 const x = 2 return x", "do const x = 1 end local x = 2 return x",
  "const function f(n) return n < 2 ? n : f(n - 1) + f(n - 2) end return f(15)", "const function f() end f = 1", "const t = {} t.x = 1 return t.x", "const x x = 1", "const k = 'a' local t = {[k] = 1} return t.a, k .. k")
run("local n = 0 for i = 1, 5 do if i == 2 then continue end n = n + i end return n", "local n, i = 0, 0 while i < 200 do i = i + 1 if i % 3 == 0 then continue end n = n + i end return n", "local i = 0 repeat i = i + 1 if i < 5 then continue end until i >= 5 return i", "local s = 0 for _, v in ipairs{1, 2, 3, 4} do if v % 2 == 0 then continue; end s = s + v end return s",
  "local f = {} for i = 1, 4 do local j = i * 10 if i == 2 then continue end f[#f + 1] = function() j = j + 1 return j end end return f[1](), f[1](), f[2](), f[3](), #f", "local i = 0 repeat local x = i i = i + 1 if x == 1 then continue end local f = function() return x end until x > 3 return i",
  "for i = 1, 2 do for j = 1, 2 do if j == 1 then continue end if i == 1 then break end return i, j end end", "continue", "for i = 1, 2 do local f = function() continue end end", "for i = 1, 2 do continue print(1) end", "local n = 0 for i = 1, 3 do do local x = i if x == 2 then continue end end n = n + 1 end return n", "while true do if true then break end continue end return 1",
  "local n = 0 for i = 1, 300 do for j = 1, 3 do if (i + j) % 2 == 0 then continue end n += j end if i > 100 then continue end n += 1000 end return n")
-- Functions in short form.
run("local f = |x| -> x + 1 return f(2)", "local f = |x, y| -> do return x * y end return f(2, 3)", "local f = || -> 7 return f()", "local f = x -> x * 2 return f(4)", "local f = |...| -> select('#', ...) return f(1, nil, nil)", "local f = |a, ...| -> ... return f(1, 2, 3)", "local add = a -> b -> a + b return add(1)(2)", "return (x -> x)(5)",
  "local t = {3, 1, 2} table.sort(t, |a, b| -> a > b) return t[1], t[2], t[3]", "local f = x -> do end return f(1), select('#', f(1))", "local f = |x| -> (x, 1)", "local f = |x x + 1", "local t = {a -> a, k = b -> b + 1, |c| -> c} return t[1](1), t.k(1), t[2](3)", "local f = c -> c ? 'y' : 'n' return f(1), f(nil)", "local g = |a, b| -> 1, 2 return type(g)",
  "local f = function(x) return x end return f(x -> x)(3)", "return type(true ? x -> x : 1)", "local c = 0 local inc = || -> do c += 1 return c end inc() return inc(), c", "return string.gsub('abc', '%w', c -> c:upper() .. '.')", "local s = 0 local add = |a, b| -> a + b for i = 1, 300 do s = add(s, i) end return s", "x -> x", "return |x, | -> x", "return |..., x| -> x", "return |x| x + 1")
-- Numbers, lines, and what else is read in its own way.
run("return 1_000, 0xff_ff, 0b1_0, 1__0, 1_, 3.1_4, 1e1_0, 0_1, 0x_1p1_0", "return tonumber('1_0'), tonumber('0b11'), tonumber('0x1p4')", "return 0b2", "return 1_x", "return _1", ";;; return 1", "return 0x.8, 5e+1, 5E-1, 0xep1", "return 3..2", "return 0b11LL == 3, 1_0ULL == 10")
run('# 50 "foo.x"\nerror("x")', '# 50\nerror("x")', '\n#7 "=a b"\n\nerror("x")', '# 5 x', '# 5 "a', 'local t = {1, 2}\nreturn (\n#t)', '#!shebang\nreturn 1', '# 10 "one"\nlocal f = function() error("x") end\n# 20 "two"\nf()', '# 9 "f"\nreturn debug.getinfo(1, "l").currentline, debug.getinfo(1, "S").short_src')
print((show(loadstring("x =", "=t"))))
math.randomseed(42)
local sum = 0
for i = 1, 300 do sum = sum + math.random(100) + math.random(-5, 5) + math.floor(math.random() * 1000) + math.random(3.5) end
print(sum, math.random(), math.random(7), math.random(0), math.random(5, 1), math.random(1.5, 9))
