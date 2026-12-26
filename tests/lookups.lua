-- `v[k]` and `v:name()` that end at an `__index` function, for tables and strings, and number keys that are missing. Runs in
-- all modes.
local function get(t, k) return t[k] end
local function up(s) return s:shout("!") end
local function two(t, k) local a, b = t[k], t[k] return a, b end
local calls = 0
local lazy = setmetatable({1, 2, 3, x = 5}, {__index = function(t, k) calls = calls + 1 if k == 9 then rawset(t, 9, "kept") end return type(k) == "number" and k * 2 or tostring(k) end})
local plain = setmetatable({1, nil, 3}, {__name = "p"})
local class = setmetatable({}, {__index = {10, 20, 30, [100] = "far", y = 1}})
local deep = setmetatable({}, {__index = lazy})
local late = setmetatable({}, {})
local meta = getmetatable("")
local old, words = meta.__index, {shout = function(s, x) return s .. x end}
local out = {}
for round = 1, 3 do
  for i = 1, 200 do
    local s = ""
    for _, t in ipairs{lazy, plain, class, deep, late} do
      for _, k in ipairs{1, 2, 3, 4, 0, -1, 9, 100, 2^40, 1.5, 3.0, "x", "y", "zz", true} do s = s .. tostring(get(t, k)) .. " " end
      s = s .. tostring(select(2, two(t, 7))) .. ";"
    end
    if i % 100 == 1 then out[#out + 1] = s end
    if round == 2 and i == 120 then getmetatable(late).__index = function(_, k) return "L" .. tostring(k) end end
    if round == 3 and i == 120 then getmetatable(late).__index = nil getmetatable(plain).__index = function(_, k) return k end end
  end
end
for _, s in ipairs(out) do print(s) end
print(calls)
meta.__index = function(s, k) calls = calls + 1 if type(k) == "number" then return old.sub(s, k, k) end return words[k] or old[k] end
local n = 0
for i = 1, 500 do n = n + #up("ab") + #up("") + up("x"):len() local c = get("hello", i % 5 + 1) n = n + c:byte() end
print(n, calls, pcall(get, "a", nil))
words.shout = nil print(pcall(up, "a")) words.shout = function(s, x) error("no " .. s .. x, 0) end
for i = 1, 100 do local ok, e = pcall(up, "b") if i % 50 == 0 then print(ok, e) end end
meta.__index = old
for i = 1, 100 do local ok = pcall(up, "b") if i % 50 == 0 then print(ok) end end
-- One that yields, and one that fails, from inside a hot function.
local co = coroutine.wrap(function() local t = setmetatable({}, {__index = function(_, k) return k * coroutine.yield(k) end}) local s = 0 for i = 1, 150 do s = s + get(t, i) end return "end " .. s end)
local v = co() while type(v) == "number" do v = co(2) end print(v)
local bad = setmetatable({}, {__index = function(_, k) if k > 90 then error("at " .. k, 0) end return k end})
print(pcall(function() local s = 0 for i = 1, 100 do s = s + get(bad, i) end return s end))
-- Built-in functions that a call can't be known to be before it runs, and that change later.
local lib = {size = string.len, meta = getmetatable, round = math.floor, kind = type}
local function call(f, x) return f(x) end
local function pick(n) return (n > 0 and math.floor or math.ceil)(n) end
local function field(l, s) return l.size(s) + (l.meta(s) == meta and 1 or 0) + l.round(2.5) + #l.kind(s) end
local sum = 0
for i = 1, 600 do
  if i == 400 then lib.size = function(s) return 100 end end
  if i == 500 then lib.round = math.ceil lib.meta = type end
  sum = sum + field(lib, "abc") + call(i < 300 and math.floor or i < 500 and string.len or tostring, i) + pick(i % 7 - 3.5) + ("xy"):rep(i % 3):len()
end
print(sum, pcall(call, string.len), pcall(call, math.floor, "x"))
-- Whole float keys past the end of a list.
local grid = {[1] = "a", [2] = "b", [1000] = "c", [-3] = "d"}
local hits = 0
for i = 1, 400 do for _, k in ipairs{1.0, 2.0, 3.0, 1000.0, -3.0, 0.0, 2^53, 0.5} do if get(grid, k) then hits = hits + 1 end end end
print(hits)
