-- Each body runs once in a fresh function (interpreted) and in one that is hot (machine code), on all pairs
-- of these arguments. Results and error messages have to be the same.
-- A hot substring can find an existing interned string, or leave for a new
-- allocation, a boundary adjustment or a collection in progress.
do
  local function slice(s, i, j) return string.sub(s, i, j) end
  local s = "a\0bcdefgh"
  for rep = 1, 300 do
    for len = 1, 5 do
      for i = 1, #s - len + 1 do
        local part = slice(s, i, i + len - 1)
        assert(#part == len)
        for k = 1, len do assert(part:byte(k) == s:byte(i + k - 1)) end
      end
    end
    assert(slice(s, -2, -1) == "gh" and slice(s, 2, 1) == "")
    assert(slice(s, 0, 50) == s and slice(s, 10, 11) == "")
    if rep % 10 == 0 then collectgarbage("step") end
  end
end
local mt = {}
mt.__index = function(_, k) return k end
mt.__add = function(a, b) return "add", 2 end
mt.__lt = function(a, b) return true end
mt.__eq = function() return true end
mt.__call = function(_, ...) return ... end
mt.__len = function() return 7 end
local function args()
  return {0, 1, -3, 2.5, -0.0, 0/0, 1/0, 2^53, math.maxinteger, math.mininteger, "10", "abc", "", true, false,
    {5, 6, 7, x = 1}, {}, setmetatable({}, mt), setmetatable({x = 9}, {__index = {y = 8}}), rawlen, function(...) return ... end}
end
local bodies = {
  "return a + b, a - b, a * b", "return a / b, a % b, a // b", "return a & b, a | b, a ~ b, ~a", "return a << b, a >> b",
  "return a + 1, a - 1, a * 2, a / 2, a % 3, a // 3", "return -a, not a, #b", "return a < b, a <= b, a == b, a ~= b",
  "return a < 5, a >= 5, a == 5, a == 'abc', a == nil", "if a then return b else return 0 end", "return a .. b",
  "return a[b]", "return a.x, a.y, a[1], a[4]", "local t = {1, 2, x = 3} t[b] = a return t[b], t.x, #t",
  "a[1] = b return a[1], #a", "a.x = b a.z = 1 return a.x, a.z", "return a:byte(b)", "return a(b, 1)", "return (a(b))",
  "local s, n = 0, 0 for i = a, b do s = s + i n = n + 1 if n > 9 then break end end return s",
  "local s, n = 0, 0 for i = 10, 1, a do s = s + i n = n + 1 if n > 9 then break end end return s",
  "return math.floor(a), math.ceil(a), math.abs(a), math.sqrt(a)", "return math.max(a, b), math.min(a, b)",
  "return select(a, b, 1, 2)", "return (select(a, b, 1, 2)), (select('#', a, b))", "return pcall(a, b)",
  "local ok, x = pcall(function(...) return ... end, a, b) return ok, x", "return (function(...) local x, y, z = ... return z, y, x, ... end)(a, b)",
  "table.insert(a, b) return #a, a[#a]", "return table.remove(a), #a", "local f = function() a = b return a end return f(), a",
  "local n = 0 for k, v in ipairs(a) do n = n + v if k > 9 then break end end return n", "local n = 0 for k in pairs(a) do n = n + 1 end return n",
  "return math.max(a, b)", "return math.floor(a)", "return (a + 1) // 1 | 0", "return rawequal(setmetatable(a, {}), a)", "local function f(n) if n < 1 then return a end return f(n - 1) end return f(5)",
}
-- Loops whose numbers have machine registers: more of them than there are, types that change on the way, and all ways out.
for _, body in ipairs{
  "local s, t, x = 0, 1.5, a for i = 1, 9 do s = s + i t = t * 1.5 - s x = x + b end return s, t, x",
  "local s, x = 0, a for i = 1, 9 do if i == 5 then x = b end s = s + (i & 3) x = x * 2 end return s, x",
  "local p, q, r, s, t, u, v, w = 1, 2, 3, 4, 5, 6, 7, 8 for i = 1, 9 do p = q + i q = r - p r = s ~ q s = t + r t = u & s u = v | t v = w - u w = p * 3 + v end return p, q, r, s, t, u, v, w, a + b",
  "local c, d, e, f, g, h, i, j, k, l, m, n, o, p = 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 1.25, 2.25, 3.25, 4.25, 5.25 for z = 1, 5 do c = d - e d = e * f e = f + g f = g - h g = h + i h = i - j i = j / k j = k + l k = l - m l = m * n m = n + o n = o - p o = p * c p = -c end return c, d, e, f, g, h, i, j, k, l, m, n, o, p, a - b",
  "local s, t = 0, {} for i = 1, 9 do t[i] = i * 2 s = s + t[i] + #t local u = {i} s = s + u[1] end return s, a / b",
  "local s, x = 0, 0.5 for i = 1, 9 do local ok, e = pcall(function() return a + i end) s = s + i x = x + math.sqrt(i) + math.max(i, 3) - math.floor(x) end return s, x",
  "local n, z = 0, 0.25 while n < 9 do n = n + 1 if n == 7 then goto on end z = z * z + 0.5 ::on:: end return n, z, a < b",
  "local x, y = a, b for i = 1, 9 do x, y = y, x if i == 8 then return x, y, i end end",
  "local s = 0 for x = 1.0, 3.0, 0.25 do s = s + x end for i = 9, 1, -2 do s = s - i / 2 end return s, ~a",
  "local s = 0 for i = 1, 9 do for j = i, 3 do s = s + i * j end s = s + (a - b) end return s",
  -- Numbers that stay out of memory until the loop is left, or a call or a type gets in the way.
  "local s, t = 0, 0.5 for i = 1, 30 do s = s + math.floor(i / 3) - math.ceil(t * i) + math.abs(-i) t = t + math.abs(-t) * 0.01 + math.max(i, 3) - math.min(t, 1.5) if s == b then break end end return s, t",
  "local x, y, n = 1.5, 2, 0 for i = 1, 30 do x = -x y = -y n = n + (x < y and i // 2 or i % 3) if i == 20 then x = x + b end end return x, y, n",
  "local s, r = 0, {} for i = 1, 20 do local k = i * 2 r[i] = k r[k + 0.5] = i / 2 r.n = k s = s + r[i] + (r[k] or 1) end return s, r.n, r[4.5], #r",
  "local i, x = 0, 1.0 while true do i = i + 1 x = x * 1.5 if i > 25 then return i, x end if x == i then x = i end if not (i ~= 7) then x = a end end",
  "local x = a for i = 1, 9 do a = 0 for j = 30, 1, -1 do if j > 0 then a = 2 else x = math.sqrt(a) end end end return a, x, b",
  "return math.max(a, b, 2), math.min(a, 1.5, b), math.max(a), math.min(3, 1, 2, a), math.max(0.5, -0.0, 2.5), math.fmod(a, b), math.fmod(a, 7), math.fmod(-7, b), math.fmod(a, -2.5)",
  "return math.type(a), math.type(2.5), math.tointeger(a), math.tointeger(b), math.tointeger(3.0), math.tointeger(2^63), math.tointeger(-2^63)",
  "local s, t = 0, 0 for i = 1, 9 do s = s + math.max(i, 4, a) + math.fmod(i, 4) t = t + (math.type(s) == 'float' and 1 or 2) + (math.tointeger(i / 2) or 0) end return s, t",
  "local t = {} for i, n in ipairs{0, 1, 6, 7, 1000003, 2147483646, 2147483647, 2147483648, 4294967295, 2^53 // 1 | 0, math.maxinteger, -1, -7, math.mininteger, a, b} do t[i] = n // 3 .. ' ' .. n % 7 .. ' ' .. n // 641 .. ' ' .. n % 2147483647 .. ' ' .. n // 1000000007 .. ' ' .. n % 65537 end return table.concat(t, ',')",
  "local s = 0 for x = 1, 5, 0.25 do local y = x * x s = s + y if s > 60 then return x, y, s end end return s, a",
  -- Calls of the C library, which keep no registers, and switches between coroutines.
  "local s, t = 0, 1.5 for i = 1, 9 do s = s + i t = t + math.sin(i) * math.cos(t) - math.exp(-i) + math.log(i) + math.atan(t, i) end return s, t, math.sin(a), math.log(b), math.tan(a)",
  "return a % 2.5, a // 0.5, a % -3, 7.5 % b, a // b, a ^ 0.5, a ^ b, a < b, a <= 2.5, math.max(a, 1.5), math.min(b, 2)",
  "math.randomseed(7) local s, t = 0, 0 for i = 1, 9 do s = s + math.random(i) t = t + math.random() + math.random(-i, i) end return s, t, math.random(a, b)",
  "local y = coroutine.yield local f = coroutine.wrap(function(p, q) for i = 1, 9 do p, q = y(q, i, p) end return 'end' end) local r = {} for i = 1, 10 do r[#r + 1] = (f(a, b)) end return r[1], r[2], r[9], r[10], pcall(f)",
  "local f = coroutine.create(function(...) local n = 0 while true do n = n + select('#', ...) (function() return coroutine.yield(n, ...) end)() end end) local x, y, z for i = 1, 9 do x, y, z = coroutine.resume(f, a, b) end return x, y, z",
  "local n = 0 for x, y in coroutine.wrap(function() for i = 1, 9 do coroutine.yield(i, a) end end) do n = n + x end return n, b",
  "local f f = coroutine.wrap(function() for i = 1, 9 do local ok, e = pcall(function() local x = coroutine.yield(i) return x + 1 end) if not ok then return 'bad' end end end) for i = 1, 5 do n = f(i > 3 and a or i) end return n, pcall(f, b)",
} do bodies[#bodies + 1] = body end
-- Metamethods that end in a tail call of a built-in. Few rounds, or the interpreted one gets compiled too.
bodies[#bodies + 1] = [[local t = {} for _, k in ipairs{"add", "concat", "lt", "eq", "len", "index", "unm"} do t["__" .. k] = function() return setmetatable({v = 1}, t) end end
  local x, y = setmetatable({}, t), setmetatable({}, t) local r
  for i = 1, 3 do r = {(x + a).v, (x .. y .. "z").v, x < y, x == y, (#x).v, x.q.v, (-x).v} end
  return table.unpack(r)]]
local function show(...)
  local t = table.pack(...)
  for i = 1, t.n do
    local v = t[i]
    -- The sign of a NaN means nothing.
    t[i] = v ~= v and "nan" or math.type(v) == "float" and ("%a"):format(v) or type(v) == "table" and "table" or type(v) == "function" and "function" or type(v) .. tostring(v)
  end
  return table.concat(t, " ")
end
local count = 0
for _, body in ipairs(bodies) do
  local src = "local a, b = ... " .. body
  for _, warm in ipairs{1, 1.5} do
  local hot = load(src, "=f")
  for i = 1, 60 do pcall(hot, warm, warm + 1) end
  for i = 1, #args() do for j = 1, #args() do
    local cold = load(src, "=f")
    local x, y = args(), args()
    local want, got = show(pcall(cold, x[i], x[j])), show(pcall(hot, y[i], y[j]))
    if want ~= got then error(("%s\n  arguments %d, %d\n  interpreted %s\n  compiled    %s"):format(body, i, j, want, got)) end
    count = count + 1
  end end
  end
end
-- What goes round in a hot loop: the last round's value next to this one's, also inside tables that are never made.
do
  local V = {} V.__index = V
  V.__add = function(a, b) return setmetatable({ x = a.x + b.x }, V) end
  local function last(a, x) for i = 1, 150 do if i < 77 then a = x + i end x = i end return a, x end
  local function pairs_of(n) local o, p = V.__add({ x = 0 }, { x = 1 }), { x = 0 } for i = 1, n do p = o o = o + p end return o.x, p.x end
  local function text(s) local n = 0 for i = 1, 300 do n = n + #s:sub(i % 9 - 4, i % 7) + (s:byte(i % 5 + 1) or 0) end return n end
  local function errors() local n = 0 for i = 1, 300 do local ok, e = pcall(function(x) if x % 50 == 0 then error(x, 0) end return x end, i) n = n + (ok and 1 or e) end return n end
  for _ = 1, 5 do
    local a, x = last(1, -1.5) assert(a == 151 and x == 150)
    a, x = pairs_of(200) assert(a == 0 and x == 1 << 63 or a == 0 and x == 0)
    a, x = pairs_of(50) assert(a == 1 << 50 and x == 1 << 49)
    assert(text("hello world") == 32267 and errors() == 294 + 1050)
  end
end

-- Recursion that is copied into itself still ends with the stack.
do
  local function down(n) if n == 0 then return 0 end return 1 + down(n - 1) end
  local function deep() return 1 + deep() end
  for _ = 1, 3 do assert(down(150000) == 150000) local ok, e = pcall(deep) assert(not ok and e:find("stack overflow")) end
  -- Two functions that call each other.
  local odd
  local function even(n) if n == 0 then return true end local r = odd(n - 1) return r end
  function odd(n) if n == 0 then return false end local r = even(n - 1) return r end
  for n = 1, 300 do assert(even(n) == (n % 2 == 0) and odd(n) == (n % 2 == 1)) end
  -- Here each level leaves the machine code, since `deep` is a variable of another thread.
  for _ = 1, 3 do local ok, e = coroutine.resume(coroutine.create(deep)) assert(not ok and e:find("stack overflow")) end
end

print(count .. " results are the same compiled and interpreted")

-- What a loop knows of `math` has to go when a program changes it, however it does that.
do
  local sin, real = math.sin, math
  local function fake() return 100 end
  local ways = {
    function(i) if i == 60 then math.sin = fake end return 0 end,
    function(i) if i == 60 then rawset(math, "sin", fake) end return 0 end,
    function(i) if i == 60 then math = setmetatable({ sin = fake }, { __index = real }) end return 0 end,
    function(i) if i == 60 then math.sin = nil setmetatable(math, { __index = { sin = fake } }) end return 0 end,
    function(i) if i == 60 then math.sin = fake elseif i == 70 then math.sin = sin end return 0 end,
  }
  local loops = {
    function(f) local s, z = 0.0, setmetatable({}, { __add = function(_, i) return f(i) end }) for i = 1, 100 do s = s + math.sin(0) + (z + i) end return s end,
    function(f) local s, z = 0.0, setmetatable({}, { __add = function(_, i) return f(i) end }) for i = 1, 100 do s = s + math.sin(z + i) end return s end,
    function(f) local s = 0.0 for i = 1, 100 do s = s + math.sin(0) + math.sin(0) f(i) end return s end,
    function() local s = 0.0 for i = 1, 100 do s = s + math.sin(0) if i == 60 then math.sin = fake end if i == 70 then math.sin = sin end end return s end,
    function() local s, t, k = 0.0, math, "sin" for i = 1, 100 do s = s + math.sin(0) if i == 60 then t[k] = fake end end return s end,
    function() local env = _ENV local _ENV = env local function g() local s = 0.0 for i = 1, 100 do s = s + math.sin(0) if i == 60 then _ENV = { math = { sin = fake } } end end return s end return g() end,
    function()
      local other = _ENV
      local function g() local s = 0.0 for i = 1, 100 do s = s + math.sin(0) if i == 60 then other = { math = { sin = fake } } end end return s end
      local names = {} for i = 1, 5 do local n = debug.getupvalue(g, i) if n then names[n] = i end end
      debug.upvaluejoin(g, names._ENV, g, names.other)
      return g()
    end,
  }
  local want = { { 4000, 4000, 4000, 4000, 1000 }, { 4000, 4000, 4000, 4000, 1000 }, { 8000, 8000, 8000, 8000, 2000 }, { 1000 }, { 4000 }, { 4000 }, { 4000 } }
  for l, loop in ipairs(loops) do
    for w, one in ipairs(want[l]) do
      -- The second round runs what the first one compiled.
      for _ = 1, 2 do
        local got = loop(ways[w])
        math = real setmetatable(math, nil) math.sin = sin
        assert(got == one, "loop " .. l .. ", way " .. w .. ": " .. got)
      end
    end
  end
end

-- The code of small functions goes into the loops that call them, until something else has their name.
do
  local function pack(ok, v) return (ok and "" or "error ") .. tostring(v) end
  local at
  local function area(w, h) return (w - 1) * h / 2 end
  local function big(w, h) if w > h then return w end return h end
  local function set(w) w = w * 2 return w + 1 end
  local function nothing() end
  local function field(t, k) return t[k] end
  local loops = {
    function(n) local s = 0 for i = 1, n do if i == at then area = function(w) return w end end s = s + area(i, 3) end return s end,
    function(n) local s = 0 for i = 1, n do if i == at then area = load("return function(a, b) return a + b end")() collectgarbage() end s = s + area(i, 3) end return s end,
    function(n) local s = 0 for i = 1, n do if i == at then area = 5 end s = s + area(i, 3) end return s end,
    function(n) local s = 0 for i = 1, n do s = s + big(i, 50) - big(2.5, i) end return s end,
    function(n) local s, k = 0, 0 for i = 1, n do k = i s = s + set(k) + k end return s end,
    function(n) local s = 0 for i = 1, n do if nothing(i) == nil then s = s + 1 end end return s end,
    function(n) local s, t = 0, setmetatable({ 1, 2 }, { __index = function(_, k) return k * 2 end }) for i = 1, n do s = s + field(t, i) end return s end,
    function(n) local s = 0 for i = 1, n do s = s + area(i == at and {} or i, 2) end return s end,
    function(n) local s = 0 for i = 1, n do s = s + area(i) end return s end,
    function(n) local s = 0 for i = 1, n do s = s + 0.5 if i == at then return s end end return s end,
    function(n) local s = 0 for i = n, 1, -1 do if i % 3 == 0 then s = s + 0.5 else s = s + 1 end end return s end,
    function(n) local s, i = 0, 0 while i < n do i = i + 1 s = s + i / 2 end return s end,
  }
  local want = {
    { "5846.5", "7425.0", "5050" },
    { "5969.5", "7425.0", "5350" },
    { "error attempt to call a number value (upvalue 'area')", "7425.0", "error attempt to call a number value (upvalue 'area')" },
    { "1223.0", "1223.0", "1223.0" },
    { "15250", "15250", "15250" },
    { "100", "100", "100" },
    { "10097", "10097", "10097" },
    { "error attempt to perform arithmetic on a table value (local 'w')", "4950.0", "error attempt to perform arithmetic on a table value (local 'w')" },
    { "error attempt to perform arithmetic on a nil value (local 'h')", "error attempt to perform arithmetic on a nil value (local 'h')", "error attempt to perform arithmetic on a nil value (local 'h')" },
    { "30.0", "50.0", "0.5" },
    { "83.5", "83.5", "83.5" },
    { "2525.0", "2525.0", "2525.0" },
  }
  local first = area
  for l, loop in ipairs(loops) do
    -- Where to change the function: in the middle, never, and at the start.
    for k, where in ipairs { 60, 1000, 1, 60, 1000 } do
      at = where
      local got = pack(pcall(loop, 100)):gsub("^error .*:%d+: ", "error ")
      area = first
      collectgarbage()
      local right = want[l][k > 3 and k - 3 or k]
      assert(got == right, "pasted loop " .. l .. ": " .. got .. " is not " .. right)
    end
  end
end

-- Operators on tables and calls of them, from machine code: with and without metamethods, on either side.
do
  local V = {}
  V.__index = V
  local function new(x) return setmetatable({ x = x }, V) end
  local function get(v) return type(v) == "table" and v.x or v end
  V.__add = function(a, b) return new(get(a) + get(b)) end
  V.__sub = function(a, b) return get(a) - get(b), "extra" end
  V.__mul = function(a, b, c) return c == nil and new(get(a) * get(b)) end
  V.__idiv = function() end
  V.__lt = function(a, b) return get(a) < get(b) end
  V.__le = function(a, b) return get(a) <= get(b) and "yes" or nil end
  V.__eq = function(a, b) return a.x == b.x end
  V.__call = function(self, ...) return self.x, select("#", ...), ... end
  local plain, other, chain = {}, {}, setmetatable({}, { __call = new(3) })
  local function run(n, late)
    local s, a, b = 0, new(1), new(2)
    for i = 1, n do
      if late and i == 60 then V.__add = function() return 7 end end
      local c = a + b
      if late and i >= 60 then assert(c == 7) else s = s + c.x + (a + i).x + (i + b).x + (2.5 + a).x end
      s = s + (b - a) + (b - 1) + (10 - a) + (a * 3).x + (3 * b).x
      assert(a // b == nil)
      if a < b then s = s + 1 end
      if b < a then s = s + 100 end
      if a <= b then s = s + 1 end
      if not (b <= a) then s = s + 1 end
      if a < 5 then s = s + 1 end
      if a == new(1) then s = s + 1 end
      if a ~= b then s = s + 1 end
      if plain == other or plain == a and false then s = s + 100 end
      if plain ~= other then s = s + 1 end
      local x, count, p, q, r = a(i, nil, "z")
      assert(x == 1 and count == 3 and p == i and q == nil and r == "z")
      s = s + b() + #{ b(1, 2, 3) } + select("#", b(1))
      assert(select("#", chain(1, 2)) == 5)
    end
    return s
  end
  assert(run(100) == run(100))
  assert(run(100) == 14750.0, run(100))
  assert(not pcall(function() for i = 1, 100 do if i == 90 then return plain + i end end end))
  assert(not pcall(function() for i = 1, 100 do local v = i > 90 and plain or new(i) if v < v then return end end end))
  run(100, true)
end

-- Lists that end in a call or `...`, and `pairs` loops whose table changes on the way.
do
  local function some(n, a) if n == 0 then return end if n == 1 then return a end return a, some(n - 1, a and a + 1) end
  local function list(n, ...) return { some(n, 1) }, { 7, some(n, 1) }, { ... }, { some(n, 1), 8 }, { x = 1, some(n, 1) } end

  for round = 1, 30 do
    for n = 0, 20 do
      local a, b, c, d, e = list(n, some(n, 1))
      assert(#a == n and #b == n + 1 and #c == n and #e == n and e.x == 1 and b[1] == 7, n)
      assert(d[1] == (n > 0 and 1 or nil) and d[2] == 8)
      if n > 0 then assert(a[n] == n and b[n + 1] == n and c[n] == n and select("#", table.unpack(a)) == n) end
      a[n + 1] = "end" assert(#a == n + 1)
    end
    local holes = { (function() return 1, nil, 3 end)() }
    assert(holes[1] == 1 and holes[2] == nil and holes[3] == 3)
  end
  local function walk(t, f) local n, s = 0, 0 for k, v in pairs(t) do n = n + 1 s = s + v if f then f(t, k, n) end end return n, s end
  for _ = 1, 60 do
    local t = {} for i = 1, 40 do t["k" .. i] = i end t[1], t[2], t[2.5] = 1, 2, 3
    assert(select(2, walk(t)) == 826)
    assert(walk(t, function(u, k) u[k] = nil end) == 43 and next(t) == nil)
    for i = 1, 40 do t["k" .. i] = i end
    assert(walk(t, function(u, k, n) u[k] = n if n == 20 then collectgarbage() end end) == 40)
    -- The same loop over two tables by turns, one inside the other.
    local u, n = { a = 1, b = 2, c = 3 }, 0
    for _, x in pairs(u) do for _, y in pairs(u) do n = n + x * y end end
    assert(n == 36)
  end
  for k in pairs({ a = 1 }) do local i, name, v = 1 repeat name, v = debug.getlocal(1, i) i = i + 1 assert(v ~= nil or v == nil and not v) until not name end
end

-- `__eq` is only for two tables.
do
  local mt = { __eq = function(a, b) return a[1] == b[1] end }
  local a, b, c = setmetatable({ 1 }, mt), setmetatable({ 1 }, mt), setmetatable({ 2 }, mt)
  local values = { a, b, c, true, false, 1, 1.0, 1.5, "s", print, {}, n = 12 }
  local function eq(x, y) return x == y end
  local function ne(x, y) if x ~= y then return true end return false end
  for _ = 1, 60 do
    for i = 1, 12 do for j = 1, 12 do
      local want = i == j or i + j == 3 or i + j == 13 and i * j == 42
      assert(eq(values[i], values[j]) == want and ne(values[i], values[j]) == not want)
    end end
  end
end

-- `return object(...)` is a tail call too.
do
  local mt = {}
  local count = setmetatable({}, mt)
  function mt.__call(self, n, ...) if n == 0 then return "done", ... end return self(n - 1, ...) end
  local a, b, c, d = count(1000000, 1, nil, 3)
  assert(a == "done" and b == 1 and c == nil and d == 3)
  local nested = setmetatable({}, { __call = setmetatable({}, { __call = function(...) return select("#", ...), debug.getinfo(1, "t").extraargs end }) })
  local n, extra = (function(...) return nested(...) end)(1, nil)
  assert(n == 4 and extra == 2)
  assert(not pcall(function() return mt() end))
  assert(select("#", (function() return setmetatable({}, { __call = select })(1) end)) == 1)
end

-- Methods that change their object, copied into the loop: errors, levels and replaced methods must be as with calls.
do
  local A = {} A.__index = A
  local B = setmetatable({}, { __index = A }) B.__index = B
  local calls, level = 0, nil
  function A:get() return self.n end
  function A:add(d) calls = calls + 1 self.n = self.n + d return self:get() end
  function A:make(d) return setmetatable({ n = self.n + d }, A) end
  function A:check(i) if i == 70 then level = debug.traceback("", 1) end return self:add(i) end
  local function run(o, stop, change)
    local s = 0
    for i = 1, 100 do
      if i == stop then change(o) end
      s = s + o:check(i)
      o = i % 10 == 0 and o:make(0) or o
    end
    return s, o.n
  end
  for _ = 1, 3 do
    calls = 0
    local s, n = run(setmetatable({ n = 0 }, B))
    assert(s == 171700 and n == 5050 and calls == 100)
    local _, lines = level:gsub("\n", "")
    assert(lines >= 4 and level:find("in method 'check'", 1, true))
    local ok, err = pcall(run, setmetatable({ n = 0 }, A), 50, function(o) o.n = nil end)
    assert(not ok and err:find("attempt to perform arithmetic on a nil value (field 'n')", 1, true))
    -- Only this object, which `make` replaces after round 50.
    assert(run(setmetatable({ n = 0 }, A), 50, function(o) o.get = function() return 0 end end) == 171700 - 1275)
    local get = A.get
    assert(run(setmetatable({ n = 0 }, A), 50, function() A.get = function() return 0 end end) == 20825)
    A.get = get
  end
end

-- The object may change between two calls of its method, but does so only later. A function of its own, so that it is
-- compiled in the middle of the loop; a call to `assert` in the loop would keep it from being compiled this way.
local function changes(a, b)
  local bad
  for i = 1, 150 do
    local s = a:m(i)
    if i > 100 then a = b end
    s = a:m(i)
    if s ~= (i > 100 and 2 or 1) then bad = bad or i end
  end
  return bad
end
do
  local A, B = {}, {} A.__index = A B.__index = B
  function A:m(p) self.x = p return 1 end
  function B:m(p) self.x = p return 2 end
  assert(not changes(setmetatable({}, A), setmetatable({}, B)))
end

-- A number that starts as an integer and goes on as a float, around an `if` that sets it or only calls something.
do
  local function nothing() end
  local function calls(x, stop)
    local y = 2.5
    for i = 1, 90 do
      if i > stop then nothing(i) end
      x = 3.75 - x
      y = x
      x = i - 1.0
    end
    return x, y
  end
  local function sets(x, stop)
    local y = 2.5
    for i = 1, 90 do
      if i > stop then x = 2.5 end
      y = x
      x = i - 1.0
    end
    return x, y
  end
  for _ = 1, 3 do
    local x, y = calls(1, 100) assert(x == 89 and y == -84.25)
    x, y = calls(1, 50) assert(x == 89 and y == -84.25)
    x, y = sets(1, 100) assert(x == 89 and y == 88)
    x, y = sets(1, 89) assert(x == 89 and y == 2.5)
  end
end
