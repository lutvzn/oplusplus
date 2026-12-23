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
  local hot = load(src, "=f")
  for i = 1, 60 do pcall(hot, 1, 2) end
  for i = 1, #args() do for j = 1, #args() do
    local cold = load(src, "=f")
    local x, y = args(), args()
    local want, got = show(pcall(cold, x[i], x[j])), show(pcall(hot, y[i], y[j]))
    if want ~= got then error(("%s\n  arguments %d, %d\n  interpreted %s\n  compiled    %s"):format(body, i, j, want, got)) end
    count = count + 1
  end end
end
print(count .. " results are the same compiled and interpreted")
