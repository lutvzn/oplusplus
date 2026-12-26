-- Loops that stay in registers and get code of their own after their function has some, which then goes there.
local function sum(t, n) local s = 0 for i = 1, n do s = s + t[i] end return s end
local function cnt(n) local a, b = 0, 0 for i = 1, n do a = a + i % 3 if i % 7 == 0 then b = b + a end end return a, b end
local function wh(n) local i, s = 0, 0 while i < n do i = i + 1 if i % 5 ~= 0 then s = s + i end end return s, i end
local function fl(n) local x = 0.5 for i = 1, n do x = x * 0.5 + i end return x end
local function hole(t, n) local s, k = 0, 0 for i = 1, n do local v = t[i] if v then s = s + v else k = k + 1 end end return s, k end
local function nest(t, n) local s = 0 for j = 1, 3 do for i = j, n do s = s + t[i] * j end s = s % 100007 end return s end
local t, h = {}, {} for i = 1, 300 do t[i] = i h[i] = i % 11 ~= 0 and i or nil end
for r = 1, 400 do local n = r % 300 + 1
  print(r, sum(t, n), cnt(n), wh(n), fl(n % 20), hole(h, n), nest(t, n)) end
