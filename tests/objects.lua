-- Tables of many sizes made and dropped, `==` of objects, `table.remove` from the middle and strings in order, from hot
-- functions. Runs in all modes.
local remove = table.remove
local function eq(a, b) return a == b end
local function ne(a, b) if a ~= b then return "ne" else return "eq" end end
local function lt(a, b) return a < b end
local function le(a, b) return a <= b end
local function take(t, i) return remove(t, i) end
local function drop(t, i) remove(t, i) end
local plain, named = {}, {__index = {}, __name = "x", __lt = function() return true end}
local same = {__eq = function(a, b) return a.v == b.v end}
local objs = {{}, {}, setmetatable({}, plain), setmetatable({}, plain), setmetatable({}, named), setmetatable({v = 1}, same), setmetatable({v = 1}, same), setmetatable({v = 2}, same), 1, 1.0, "a", "b", true, false}
local function class(o) return getmetatable(o) end
local function is(o, c) return eq(class(o), c) end
local n, out = 0, {}
for r = 1, 200 do local s = "" for i = 1, #objs do for j = 1, #objs do s = s .. (eq(objs[i], objs[j]) and 1 or 0) .. ne(objs[i], objs[j]):sub(1, 1) end end
  if out[1] and out[1] ~= s then print("changed", r) os.exit(1) end out[1] = s
  for i = 1, 8 do for _, c in ipairs{plain, named, same} do if is(objs[i], c) then n = n + i end end end end
print(out[1], n)
-- An `__eq` that comes later.
local a, b = setmetatable({}, plain), setmetatable({}, plain)
for i = 1, 300 do if i == 200 then plain.__eq = function() return true end end n = n + (eq(a, b) and 1 or 0) end plain.__eq = nil print(n, eq(a, b))
local words = {"", "a", "ab", "b", "a\0", "a\0b", "a\0a", "\255", "Z", "aa", ("x"):rep(300), ("x"):rep(300) .. "y", "10", "9"}
for r = 1, 100 do local s = "" for i = 1, #words do for j = 1, #words do s = s .. (lt(words[i], words[j]) and 1 or 0) .. (le(words[i], words[j]) and 1 or 0) end end
  if out[2] and out[2] ~= s then print("changed", r) os.exit(1) end out[2] = s end
print(out[2])
for i = 1, 100 do n = n + (lt(i, i + 1) and 1 or 0) + (le(i + 0.5, i) and 1 or 0) + (lt(objs[5], objs[5]) and 1 or 0) end print(n)
print(pcall(lt, "a", 1)) print(pcall(le, {}, "x")) print(pcall(lt, 1, "1"))
for r = 1, 200 do local t = {} for i = 1, r % 23 + 2 do t[i] = i % 7 == 0 and i + 0.5 or i % 5 == 0 and "s" .. i or i end
  local s = "" while #t > 0 do local k = (r * 7 + #t) % #t + 1 s = s .. tostring(take(t, k)) .. "," if #t > 0 then drop(t, 1) end s = s .. #t .. ";" end
  t[1] = r t[2] = 2 s = s .. #t if r > 190 then print(s) end end
local t = {1, 2, 3} for i = 1, 50 do t[4] = 4 assert(take(t, 4) == 4) assert(#t == 3) end
print(pcall(take, t, 9)) print(pcall(take, t, "2")) print(#t, pcall(take, t, {})) print(pcall(take, 5, 1)) print(take({}, 0), take({}, 1))
local big = {} for i = 1, 100 do big[i] = 2^60 + i * 1024 end for i = 1, 90 do n = n + take(big, i % 9 + 1) % 1000 end print(n, #big)
local keep, sum = {}, 0
for i = 1, 60000 do local k = i % 6
  local o = k == 0 and {} or k == 1 and {x = i} or k == 2 and {x = i, y = 2} or k == 3 and {a = 1, b = 2, c = i} or k == 4 and {a = 1, b = 2, c = 3, d = 4, e = i} or {i, 2, 3}
  keep[i % 701 + 1] = o for key, v in pairs(o) do sum = sum + v end o.new = i sum = sum + o.new
  if i % 9000 == 0 then collectgarbage() end if i % 7000 == 0 then keep = {} end end
print(sum)
