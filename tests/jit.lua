-- Each body runs once in a fresh function (interpreted) and in one that is hot (machine code), on all pairs
-- of these arguments. Results and error messages have to be the same.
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
print(count .. " results are the same compiled and interpreted")
