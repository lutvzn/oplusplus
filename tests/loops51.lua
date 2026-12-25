-- Loops that only Lua 5.1 and LuaJIT have the functions for: compared with LuaJIT itself.
local bit = require("bit")
local names = { "tobit", "bnot", "bswap", "band", "bor", "bxor", "lshift", "rshift", "arshift", "rol", "ror" }
local values = { 0, 1, -1, 255, 0x7fffffff, 0x80000000, -0x80000000, 0xffffffff, 2 ^ 40 + 7, -2 ^ 45 - 9, 31, 32, 33, -31 }
for i, n in ipairs(names) do
  local f, s = bit[n], 0
  local one = i <= 3
  local function g(a, b) if one then return f(a) end return f(a, b) end
  for _ = 1, 40 do for _, a in ipairs(values) do for _, b in ipairs(values) do s = (s * 3 + g(a, b)) % 1000000007 end end end
  print(n, s)
end
local band, bxor, rol = bit.band, bit.bxor, bit.rol
local function mix(a, b, c, d, x, s) return rol(bxor(d, band(b, bxor(c, d))) + a + x, s) + b end
local a, b, c, d = 1, 2, 3, 4
for i = 1, 500 do a = mix(a, b, c, d, i + 0xd76aa478, 7) d = mix(d, a, b, c, i, 12) c = band(mix(c, d, a, b, 5, 17), -1) b = bit.tobit(b + c) end
print(a, b, c, d)
local function odd(x) return pcall(band, x, 3) end
for i = 1, 200 do odd(i) end
print(odd("7"), odd(6.5 - 1.5), (odd({})))
local function sum(n) local t, s = { 1 }, 0 for i = 2, n do local j = band(i * 7, 1023) local x = t[j] if x then s = s + x end t[i] = i end return s end
print(sum(100), sum(2000), sum(3000))
-- A variable that is a whole number now and then, in what comes after a way out of its loop.
do
  local function f(n, a, b, c, d)
    local t = { 1, 2, 3 }
    for i = -20, n do
      d = ((c + (d - a)) * ((9007199254740991 - b) + 33)) if d ~= d or d > 1e100 or d < -1e100 then d = -70368744177664 end
      a = ((i * (c * 65537)) * ((d - a) + (i + d))) if a ~= a or a > 1e100 or a < -1e100 then a = 2 end
      d = d + t[i % 3 + 1]
    end
    return ("%.17g %.17g"):format(a, d)
  end
  for i = 1, 3 do print(f(300, 1000003, 1000, 3, 1000003), f(150, 2, 1, 70368744177663, 0.5)) end
  local function h1(n, x)
    local s, u = 0, 0
    for i = 1, n do
      u = (u + x * 1.5) % 1000
      if i % 9 == 0 then u = u + x end
      if i % 2 == 0 then x = x * 0.5 end
      s = s + math.sin(i) * 0 + x
    end
    return s, u, x
  end
  local function h2(n, x)
    local s, u, t = 0, 0, { 1, 2, 3 }
    for i = 1, n do
      s = s + t[i % 3 + 1]
      if x > 24 then x = 5 end
      if x < 5 then u = u + x end
      x = x * 0.5 + 1
      if i % 3 == 0 then x = 5 end
    end
    return s, u, x
  end
  local function h3(n, x, c)
    local u = 0
    for i = 1, n do
      u = u + x
      if c then x = x / 2 end
      if x < 5 then u = u + x end
    end
    return u, x
  end
  for _, h in ipairs { h1, h2, h3 } do for i = 1, 3 do print(h(300, 8, true)) print(h(300, 0.5, false)) print(h(300, 2, false)) print(h(200, 7, false)) end end
end
-- Functions that are made anew for each loop, left in the middle, with much garbage: the first one is long gone.
do
  local function range(n) return function(n, i) if i < n then local t = { i } if i % 37 == 0 then t[1] = t[1] .. "" end return i + 1, t[1] * 2 end end, n, 0 end
  local function twice(x) return x * 2 end
  local s, keep = 0, {}
  for r = 1, 400 do
    for i, d in range(60) do s = s + d if i % 13 == 0 then keep[i] = { tostring(i) } end end
    local f = function(x) if x % 41 == 0 then x = x .. "" end return x + 1 end
    for i = 1, 60 do s = s + f(i) end
    if r % 20 == 0 then collectgarbage() end
    local other = { math.floor, print, function() return r end, twice }
    keep[r % 7] = other
  end
  print(s)
end
do -- lookups and stores with keys that change
  local names = {}
  for i = 1, 40 do names[i] = "k" .. i % 13 end
  local count = {}
  for r = 1, 40 do for i = 1, #names do local k = names[i] count[k] = (count[k] or 0) + 1 end end
  local t = {}
  for k, v in pairs(count) do t[#t + 1] = k .. "=" .. v end
  table.sort(t) print(table.concat(t, " "))
  -- a constant key and a changing one can be the same place
  local c, s = { a = 1, b = 2, c = 3 }, 0
  local ks = { "a", "b", "c", "b" }
  for i = 1, 400 do local k = ks[i % 4 + 1] c[k] = c[k] + 1 s = s + c.a c.b = c.b + 2 s = s + c[k] end
  print(s, c.a, c.b, c.c)
  -- two changing keys that are sometimes the same
  local p, q = 0, 0
  for i = 1, 400 do local x, y = ks[i % 4 + 1], ks[i % 3 + 1] c[x] = i p = p + c[y] c[y] = c[x] + 1 q = q + c[x] end
  print(p, q, c.a, c.b, c.c)
  -- tables and functions as keys, values of several types, missing ones
  local o = {}
  for i = 1, 6 do o[i] = i % 2 == 0 and {} or function() return i end end
  local w = { [o[1]] = 1, [o[2]] = 2.5, [o[3]] = "x", [o[4]] = false }
  local n = { 0, 0, 0, 0, 0 }
  for i = 1, 600 do
    local v = w[o[i % 6 + 1]]
    if v == nil then n[1] = n[1] + 1 elseif not v then n[2] = n[2] + 1 elseif v == "x" then n[3] = n[3] + 1 else n[4] = n[4] + v end
    if i % 50 == 0 then w[o[i % 6 + 1]] = i end
    if i % 170 == 0 then w[o[1]] = nil end
  end
  print(table.concat(n, " "))
  -- through a metatable, and __newindex for new keys only
  local log = 0
  local m = setmetatable({ a = 1 }, { __index = { b = 5, c = 7 }, __newindex = function(t, k, v) log = log + 1 if log > 20 then rawset(t, k, v) end end })
  local z = 0
  for i = 1, 300 do local k = ks[i % 4 + 1] z = z + m[k] m[k] = i end
  print(z, log, m.a, m.b, m.c)
  -- keys removed and tables that grow between
  local g, u = {}, 0
  for i = 1, 2000 do local k = names[i % 40 + 1] if g[k] then u = u + g[k] end g[k] = i if i % 97 == 0 then g[k] = nil end if i % 300 == 0 then g["n" .. i] = i end end
  print(u, g.k1, g.k5, g.n600)
end
do -- parts of strings as keys, values and in comparisons
  local text = ("the cat sat on the mat; the dog >ate< the cat's hat, "):rep(30)
  for n = 1, 11, 2 do
    local seen, first, last, kinds = {}, {}, {}, 0
    for i = 1, #text - n + 1 do
      local s = text:sub(i, i + n - 1)
      if not seen[s] then kinds = kinds + 1 end
      seen[s] = (seen[s] or 0) + 1
      first[i % 7 + 1] = s
      last.one = s
    end
    local sum = 0
    for k, v in pairs(seen) do sum = sum + v * #k end
    print(n, kinds, sum, table.concat(first, "|"), last.one, seen["the cat"], seen["t"], seen["the"])
  end
  local a, b, c, d = 0, 0, 0, 0
  for i = 1, #text do
    local s, two = text:sub(i, i), text:sub(i, i + 1)
    if s == ">" then a = a + 1 elseif s == "<" then b = b + 1 end
    if two == "th" then c = c + 1 end
    if s == two then d = d + 1 end
  end
  print(a, b, c, d)
  -- new ones all the time, with collections in between
  local all, t = 0, setmetatable({}, { __mode = "k" })
  for r = 1, 60 do
    local x = text .. r
    for i = #x - 6, #x do local s = x:sub(i, #x) t[s] = (t[s] or 0) + 1 all = all + t[s] end
    if r % 20 == 0 then collectgarbage() end
  end
  print(all)
end
do -- ways through a loop that begin inside functions which it calls, some of them recursive
  local function vec(a, b) return { a, b } end
  local function dot(a, b) return a[1] * b[1] + a[2] * b[2] end
  local function pick(a, i) if i % 3 == 0 then return a[1] elseif i % 3 == 1 then return a[2] - 0.5 end return dot(a, a) end
  local ball, list = {}, {}
  ball.__index, list.__index = ball, list
  function ball:hit(x) if x > self.r then return 0 end return self.r - x end
  function list:hit(x) local s = 0 for _, c in ipairs(self) do if x > 90 and s > 5 then return -s end s = s + c:hit(x + 1) end return s end
  local function make(n) local t = setmetatable({}, list) for i = 1, 4 do t[i] = n == 0 and setmetatable({ r = i * 20 }, ball) or make(n - 1) end return t end
  local tree, s, z = make(2), 0, 0
  local v = { vec(1, 2), vec(0.5, 3), vec(2, 0.25), vec(7, 7) }
  for i = 1, 900 do z = z + pick(v[i % 4 + 1], i) s = s + tree:hit(i % 100) if i == 500 then v[2][1] = 4 end end
  print(s, string.format("%.6g", z))
  -- numbers that are whole at some times, and what else turns up there
  local p, sum, odd = {}, 0, 0
  for i = 1, 8 do p[i] = { x = i % 2 == 0 and i or i + 0.5, n = i } end
  for r = 1, 300 do for i = 1, 8 do local q = p[i] sum = sum + q.x * 0.5 if r % 40 == 0 then q.x = i == r / 40 and "3" or q.x + 1 end end end
  for i = 1, 8 do if type(p[i].x) == "string" then odd = odd + 1 end end
  print(string.format("%.8g", sum), odd)
  -- an inner loop that ends early at first
  local n = 0
  for y = 1, 200 do for x = 1, 40 do for i = 1, 30 do n = n + 1 if y < 60 and i > x % 2 then break end end end end
  print(n)
end
