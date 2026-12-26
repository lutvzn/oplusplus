-- LuaJIT's `bit` library in Lua 5.1 mode. This prints the same in LuaJIT.
local bit = require("bit")
print(bit == _G.bit)
local values = { 0, 1, -1, 255, 2 ^ 31 - 1, 2 ^ 31, 2 ^ 32 - 1, 2 ^ 32, -2 ^ 31, 2 ^ 40 + 7, 0x12345678, 0xdeadbeef, 1.5, 2.5, -1.5, -0.25, "0xff", "12" }
for _, name in ipairs { "tobit", "bnot", "bswap", "tohex" } do
  local out = {}
  for i, v in ipairs(values) do out[i] = tostring(bit[name](v)) end
  print(name, table.concat(out, " "))
end
for _, name in ipairs { "band", "bor", "bxor", "lshift", "rshift", "arshift", "rol", "ror" } do
  for _, a in ipairs(values) do
    local out = {}
    for i, b in ipairs(values) do out[i] = bit[name](a, b) end
    for n = 0, 33 do out[#out + 1] = bit[name](a, n) end
    print(name, a, table.concat(out, " "))
  end
end
print(bit.band(7), bit.band(15, 6, 12), bit.bor(1, 2, 4, 8), bit.bxor(1, 3, 7))
print(bit.tohex(-1, 4), bit.tohex(0xabc, -6), "[" .. bit.tohex(1, 0) .. "]", bit.tohex(1, 12))
print(pcall(bit.band) == false, pcall(bit.band, 1, {}) == false, pcall(bit.bnot, "x") == false, pcall(bit.lshift, 1) == false)

-- FNV-1a, in a loop hot enough to be compiled.
local h = bit.tobit(2166136261)
for i = 1, 200000 do
  h = bit.bxor(h, i % 256)
  h = bit.tobit(h + bit.lshift(h, 1) + bit.lshift(h, 4) + bit.lshift(h, 7) + bit.lshift(h, 8) + bit.lshift(h, 24))
end
print(bit.tohex(h))

-- Each function in a loop, with shifts by a constant and by what changes.
do
  local b, s = bit, 0
  local x, y, z, w, v, u = 1, 2, 3, 4, 5, 6
  for i = 1, 30000 do
    x = b.bxor(x, i, b.lshift(x, 5)) y = b.tobit(y * 33 + b.rshift(x, i)) z = b.rol(z + y, i % 40) w = b.ror(b.bnot(w), 7)
    v = b.bor(b.band(v, x), b.arshift(y, i - 9)) u = b.bswap(u + v) s = (s + b.lshift(x, y % 64) + b.rol(z, 0) + b.arshift(w, 33) + b.rshift(y, 0)) % 1e9
    if i % 5000 == 0 then print(x, y, z, w, v, u, s) end
  end
end
do -- `bit` with floats, as LuaJIT rounds them: in loops and in compiled functions
  local band, bor, bxor, bnot, tobit = bit.band, bit.bor, bit.bxor, bit.bnot, bit.tobit
  local shl, shr, sar, rol, ror, swap = bit.lshift, bit.rshift, bit.arshift, bit.rol, bit.ror, bit.bswap
  local vals = { 0, -0.0, 1, -1, 0.5, 1.5, 2.5, -0.5, -1.5, -2.5, 0xffffffff, 0x100000000, 0x1ffffffff, 4294967295.5, -4294967296.5, 2^31, -2^31, 2^31 - 0.5,
    2^32 + 2^31, 2^50, -2^50, 2^51 - 1000, -2^51 + 1000, 3.99999, -3.99999, 0xedb88320, 123456.75 }
  local function all(x, y)
    return table.concat({ tobit(x), bnot(x), swap(x), band(x, y), bor(x, y), bxor(x, y, 7), shl(x, y), shr(x, y), sar(x, y), rol(x, y), ror(x, y), band(y, x, x) }, " ")
  end
  local r = {}
  for n = 1, 120 do for i = 1, #vals do local x, y = vals[i], vals[(i + n) % #vals + 1] local s = all(x, y) if n <= 2 or n == 120 then r[#r + 1] = s end end end
  print(#r, table.concat(r, ";"):len())
  local h = 0
  for n = 1, 60 do for i = 1, #vals do local x, y = vals[i], vals[(i * 7 + n) % #vals + 1]
    h = (h * 3 + tobit(x) + bnot(x) + swap(x) + band(x, y) + bor(x, y) + bxor(x, y) + shl(x, y) + shr(x, y) + sar(x, y) + rol(x, y) + ror(x, y)) % 1000000007
  end end
  print(h, table.concat(r, ";", 1, 6))
  for _, x in ipairs(vals) do local s = 0 for i = 1, 200 do s = bxor(s, band(x, i * 2.5), tobit(x + i)) end io.write(s, " ") end print()
end
