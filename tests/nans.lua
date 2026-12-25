-- LuaJIT mode: `min` and `max` with nan and -0.0, as LuaJIT has them.
local min, max, n, z = math.min, math.max, 0/0, -1 / math.huge
local function s(...) local t = {...} for i = 1, #t do t[i] = t[i] ~= t[i] and "nan" or ("%g"):format(t[i]) end return table.concat(t, " ") end
local function two(a, b) return min(a, b), max(a, b) end
local function three(a, b, c) return min(a, b, c), max(a, b, c) end
for _, p in ipairs { { n, 0 }, { 0, n }, { n, 1.5 }, { 1.5, n }, { n, n }, { 1, 2.5 }, { 0, z }, { z, 0 }, { 2, 1 } } do
  local a, b = p[1], p[2]
  local r = s(pcall(min, a, b) and min(a, b), max(a, b))
  local q for i = 1, 100 do q = s(two(a, b)) .. " | " .. s(three(a, b, 1.5)) .. " | " .. s(three(3, a, b)) end
  local x, y = 0, 0 for i = 1, 200 do x = min(a, b) y = max(a, b) end
  local v, w = 0, 0 for i = 1, 200 do v = min(a + 0.0, i % 3) w = max(i % 3, a) end
  print(r, q, s(x, y), s(v, w))
end
