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
