-- Decimal remainders and numbers as text. run.sh compares the output with C Lua's.
do
-- decimal remainders: every kind of operand, in functions, in loops, with constants and registers
local h, n = 0, 0
local function mix(v) n = n + 1 local s = v ~= v and "nan" or ("%a"):format(v) for i = 1, #s do h = (h * 31 + s:byte(i)) & 0xffffffffffff end end
local inf, tiny = math.huge, 0x1p-1074
local vals = { 0.0, -0.0, 1.0, -1.0, 0.5, 1.5, -1.5, 7, -7, 3, 0.1, -0.1, 1e300, -1e300, 1e-300, -1e-300, tiny, -tiny, inf, -inf, 0/0, 2^52, 2^53, 2^53 + 2, 2^63, 1e15, 1e16, 0x1p-900, 0x1p-901, 0x1.8p1000, 5.5, 360.0, math.pi, -math.pi, 1/3 }
local function f(a, b) return a % b end
for _ = 1, 20 do for i = 1, #vals do for j = 1, #vals do local a, b = vals[i], vals[j] if math.type(a) == "float" or math.type(b) == "float" then mix(f(a, b)) mix(a % b) end end end end
print(h, n)
local s = 12345
local function rnd() s = (s * 1103515245 + 12345) & 0x7fffffff return s end
for i = 1, 40000 do
  local a, b = (rnd() - 2^30) * 2.0 ^ (rnd() % 60 - 40), (rnd() - 2^30) * 2.0 ^ (rnd() % 60 - 40)
  mix(a % b) mix(a % 1.5) mix(a % -0.1) mix(i % 0.7) mix((b // 1) * a % b)
end
print(h, n)
local keep, t = {}, 0.0
for i = 1, 30000 do
  local a, b, c, d, e = i * 0.5, i + 0.25, i * 3, i // 2, i * 0.1
  local x = b % 1.5 + b % -360.0 + c % 2.5
  if i % 1000 == 0 then x = x + inf % b + b % inf end
  t = t + x if t ~= t or t == inf then t = 0.0 end
  keep[i % 7 + 1] = a + b + c + d + e + x
end
for i = 1, 7 do mix(keep[i]) end mix(t)
print(h, n)
end

-- Numbers in every format.
do
local s, N = 1, 6000
local function rnd() s = (s * 6364136223846793005 + 1442695040888963407) return s end
local h = 0
local function mix(t) for i = 1, #t do h = h * 31 + t:byte(i) end end
local function show(x)
  mix(tostring(x)) mix(tostring(-x))
  local p = (rnd() >> 40) % 20
  mix(("%." .. p .. "g"):format(x)) mix(("%." .. p .. "e"):format(x)) mix(("%.14g"):format(x)) do
    -- glibc 2.x writes 1.e+03 when that rounds up.
    local g = ("%#." .. p .. "g"):format(x) if not g:find('^1%.0*e') then mix(g) end end mix(("%g %e"):format(x, -x))
  if x < 1e40 then mix(("%." .. p .. "f"):format(x)) mix(("%.2f %.0f %#.0f %f %.3f"):format(x, x, x, x, -x)) end
end
for i = 1, N do
  local r = rnd()
  local x = string.unpack("d", string.pack("i8", r)) if x == x and x ~= 1/0 and x ~= -1/0 then show(math.abs(x)) end
  show((r >> 44) * 0.01) show((r >> 40) / 8) show((r >> 50) * 0.5) show((r >> 12) * 2.0 ^ -52) show((r >> 11) * 1.0) show(((r >> 30) // 1) * 10.0 ^ ((r & 63) - 32)) show(tonumber((r >> 54) .. "." .. (r & 1023) .. "5"))
  if i % 2000 == 0 then print(i, h) end
end
for e = -1074, 1023 do show(2.0 ^ e) if e > -1000 then show(2.0 ^ e * (1 + 2^-52)) show(2.0 ^ e * (1 - 2^-53)) end end
for e = -323, 308 do show(tonumber("1e" .. e)) show(tonumber("9.5e" .. e)) if e < 308 then show(tonumber("9.99999999999999999e" .. e)) end end
for _, x in ipairs { 0.0, 1/0, 0/0, 0x1p-1074, 0x1.fffffffffffffp1023, 0x1p-1022, 0.5, 1.5, 2.5, 0.125, 1e15, 1e16, 1e17, 123456789012345680.0, 2^53, 2^63, 2^64 } do show(x) print(x, -x, ("%.3f %.17g %.0f"):format(x, x, x)) end
print(h)
end

-- Format specifications, right and wrong.
do
local xs = { 0.0, -0.0, 1.5, -2.345678, 1e20, 1/0, -1/0, 123456.789, 7 }
for _, f in ipairs { "%.2f", "%.0f", "%.14g", "%.99f", "%.3g|%.12f", "%5.2f", "%-9.3f|", "%+.2f", "% .2f", "%09.2f", "%#.0f", "%.f", "%.g", "%.123f", "%.2", "%.", "%.2z", "%.3d", "%.3s", "%.10q", "%f", "%8g", "%+g", "%.1f%%", "%.2F", "%.20g", "%.19g", "%.18g", "%.17e", "%.18e" } do
  for _, x in ipairs(xs) do print(f, pcall(string.format, f, x, x)) end
end
end
