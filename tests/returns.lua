-- Returns and `unpack` with an open number of results, and `string.len`, from hot functions. Runs in all modes.
local unpack = unpack or table.unpack
local function rest(...) return ... end
local function two(...) return 1, rest(...) end
local function un(t) return unpack(t) end
local function pre(t) return "a", unpack(t) end
local function close(t) local q = t local g = function() return q end g() return rest(unpack(t)) end
local function count(...) return select("#", ...) end
local ts = {{}, {1}, {1, nil}, {1, 2.5, "x"}, {nil, 2}, {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}, {1 , 2, 3, nil}, {{}, false, true}}
local big = {} for i = 1, 230 do big[i] = i end ts[#ts + 1] = big
local small = {} for i = 1, 200 do small[i] = i * 0.5 end ts[#ts + 1] = small
local wide = {2^60, 2, "s"} ts[#ts + 1] = wide
local gap = {1, 2, 3} gap[3] = nil ts[#ts + 1] = gap
local odd = {1, 2, 3} odd[2] = nil ts[#ts + 1] = odd
local m = setmetatable({}, {__index = function(_, i) return i end, __len = function() return 3 end}) ts[#ts + 1] = m
local function show(...) local s = select("#", ...) .. ":" for i = 1, math.min(select("#", ...), 12) do local v = select(i, ...) s = s .. (type(v) == "table" and "t" or tostring(v)) .. "," end return s end
local seen = {}
for r = 1, 300 do for i = 1, #ts do local t = ts[i]
  local a, b, c = un(t) local d = un(t) local e, f, g, h = pre(t) un(t)
  local x, y = unpack(t) local z = unpack(t)
  local s = show(un(t)) .. show(pre(t)) .. show(two(un(t))) .. show(close(t)) .. count(un(t)) .. show(a, b, c, d, e, f, g, h, x, y, z) .. show((un(t))) .. show(pcall(un, t)) .. show(rest(rest(un(t))))
  if r == 1 then seen[i] = s print(#s, s) elseif seen[i] ~= s then print("changed", r, i, s) os.exit(1) end
end end
for _, bad in ipairs{1, "x", false} do for r = 1, 3 do print(pcall(un, bad)) end end
print(pcall(un)) print(pcall(string.len)) print(pcall(string.len, {}))
local len = string.len local n = 0 for i = 1, 500 do n = n + len("a\0b") + len(i) + string.len("") end print(n)
local co = coroutine.wrap(function(...) while true do coroutine.yield(un{...}) end end)
for i = 1, 300 do assert(co(i, 2) == 1 or i) end
local o = setmetatable({}, {__add = function(a, b) return un{b, 7} end, __eq = function(a, b) return un{} end, __index = function(t, k) return un{k, 1} end})
for i = 1, 300 do assert(o + i == i) assert(o.k == "k") assert(not (o == setmetatable({}, getmetatable(o)))) end
print("ok")
