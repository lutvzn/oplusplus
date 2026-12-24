-- Lists in Lua 5.1 mode, two elements to a cell: each step is compared with a table that has string keys and so no list.
local function same(t, m, n, what)
  for i = 0, n + 3 do
    local v, w = t[i], m["k" .. i]
    if v ~= w or type(v) ~= type(w) then error(("%s: [%d] is %s, not %s"):format(what, i, tostring(v), tostring(w)), 2) end
  end
  local seen = 0
  for k, v in pairs(t) do seen = seen + 1 assert(v == m["k" .. k], what) end
  for _ in pairs(m) do seen = seen - 1 end
  assert(seen == 0, what)
end
local f, co = function() end, coroutine.create(function() end)
local values = { 1, -1, 0.5, "text", true, false, f, co, print, io.stdout, {}, 2 ^ 46 - 1, -2 ^ 46, 2 ^ 46, 2 ^ 53, -2 ^ 53, 1 / 0, -1 / 0, 0, "" }

for n = 0, 9 do
  -- Built one at a time, by a constructor's call and by insert; then with holes, and filled again.
  local t, m, u, w = {}, {}, {}, { unpack(values, 1, n) }
  for i = 1, n do t[i] = values[i] m["k" .. i] = values[i] table.insert(u, values[i]) end
  same(t, m, n, "built") same(u, m, n, "inserted") same(w, m, n, "called")
  assert(#t == n and #u == n and #w == n)
  for i = 1, n, 2 do t[i] = nil m["k" .. i] = nil end
  same(t, m, n, "holes")
  for i = n, 1, -1 do t[i] = values[i + 5] m["k" .. i] = values[i + 5] end
  same(t, m, n, "filled")
  t[n + 2] = "later" m["k" .. n + 2] = "later" same(t, m, n + 2, "gap")
  t[n + 1] = "next" m["k" .. n + 1] = "next" same(t, m, n + 2, "closed")
  assert(#t == n + 2)
end

-- Every kind of value through compiled loops, in and out.
for round = 1, 3 do
  local a, b = {}, {}
  for i = 1, 6000 do a[i] = values[(i * round) % #values + 1] end
  for i = 1, #a do b[#b + 1] = a[i] end
  for i = 1, #a do assert(rawequal(b[i], values[(i * round) % #values + 1])) end
  local n = 0 for i, v in ipairs(b) do n = n + 1 assert(v == a[i]) end
  assert(n == 6000)
  for i = 6000, 1, -1 do assert(table.remove(b) == a[i]) end
  assert(#b == 0 and next(b) == nil)
end

-- Whole numbers around the largest that fits, written by one loop and read by another.
local big = {}
for i = 1, 4000 do big[i] = 2 ^ 46 - 2000 + i end
local whole = 70368744177664 - 2000
for i = 1, 4000 do assert(big[i] == whole + i) big[i] = -whole - i end
for i = 1, 4000 do assert(big[i] == -whole - i and big[i] % 2 == i % 2) end

-- NaNs that look like something else: as an element, that would be an object which isn't there.
local nans = {}
for i = 1, 3000 do nans[i] = string.unpack("<d", string.rep("\255", 8)) end
for i = 1, 3000 do assert(type(nans[i]) == "number" and nans[i] ~= nans[i]) end
nans[1] = string.unpack("<f", "\255\255\255\255") nans[2] = -(0 / 0) nans[3] = 0 / 0
for i = 1, 3 do assert(type(nans[i]) == "number" and nans[i] ~= nans[i]) end
collectgarbage()

-- Sorting, moving and clearing while walking.
local s = {} for i = 1, 501 do s[i] = i * 7919 % 1009 / 2 end
table.sort(s, function(x, y) return x > y end) for i = 2, #s do assert(s[i - 1] >= s[i]) end
table.sort(s) for i = 2, #s do assert(s[i - 1] <= s[i]) end
table.insert(s, 2, "in") assert(s[2] == "in" and #s == 502 and table.remove(s, 2) == "in" and #s == 501)
for k in pairs(s) do s[k] = nil end
assert(next(s) == nil and #s == 0)

-- Only what is in the list is kept alive.
local weak = setmetatable({}, { __mode = "v" })
local keep = {} for i = 1, 101 do keep[i] = { i } weak[i] = keep[i] end
for i = 1, 101, 2 do keep[i] = nil end
collectgarbage() collectgarbage()
for i = 1, 101 do assert((weak[i] == nil) == (i % 2 == 1)) end
print("packed lists hold")
