-- Fields and elements of C data in hot functions, of all types and with all sorts of keys and values. As in LuaJIT.
local ffi = require "ffi"
ffi.cdef[[typedef struct { int8_t a; uint16_t b; int32_t c; double d; float e; bool f; uint8_t s[4]; const int k; int64_t w; } All; ]]
local names = {"a", "b", "c", "d", "e", "f"}
local function get(o, k) return o[k] end
local function set(o, k, v) o[k] = v end
local function geta(o) return o.a, o.b, o.c, o.d, o.e, o.f, o.k, tostring(o.w) end
local function puts(o, x) o.a = x o.b = x o.c = x o.d = x o.e = x o.f = x > 3 end
local function first(o) return o[0], o[1] end
local function put1(o, v) o[1] = v end
local o = ffi.new("All") local r = {}
for i = 1, 400 do
  puts(o, i % 9) local s = table.concat({tostring(get(o, "a")), tostring(o.f), select(3, geta(o)) + 0}, ",")
  local ok, e = pcall(set, o, "k", 3) if i == 1 or i == 400 then print(s, ok, e) print(geta(o)) end
  for _, k in ipairs(names) do pcall(set, o, k, i * 1.5) r[#r + 1] = tostring(get(o, k)) end
  set(o.s, i % 4, i) r[#r + 1] = get(o.s, i % 4)
  local ok, e = pcall(get, o, "zz") if i == 400 then print(ok, (e:gsub("struct %d+", "struct"))) end
  local ok, e = pcall(set, o, "a", "x") if i == 400 then print(ok, (e:gsub("struct %d+", "struct"))) end
  local ok, e = pcall(set, o, "a", nil) if i == 400 then print(ok, (e:gsub("struct %d+", "struct"))) end
end
print(#r, table.concat(r, " ", 2300))
for _, t in ipairs{"int8_t", "uint8_t", "int16_t", "uint16_t", "int32_t", "uint32_t", "float", "double", "int64_t", "uint64_t", "bool"} do
  local a = ffi.new(t .. "[8]") local p = ffi.cast(t .. "*", a) local n = 0 local u = {}
  for i = 1, 200 do local v = t == "bool" and i % 3 == 0 or t ~= "bool" and (i * 77777 - 3000000) or false
    pcall(set, a, i % 8, v) pcall(put1, p, v) u[i % 16 + 1] = tostring(get(p, i % 8)) .. tostring(get(a, 1)) .. tostring(p[2.0]) .. tostring((first(p))) end
  print(t, table.concat(u, " "))
end
-- Types that come and go, and tables where C data was.
for i = 1, 300 do local n = i % 5 + 1 local T = ffi.typeof("struct { char pad[" .. n .. "]; int v; short z; }") local x = T() set(x, "v", i) set(x, "z", -i) assert(get(x, "v") == i and get(x, "z") == -i) if i % 50 == 0 then collectgarbage() end
  local t = {v = i} set(t, "z", 1) assert(get(t, "v") == i) assert(first({[0] = 5, 6}) == 5) end
local a = ffi.new("int32_t[8]", 1, 2, 3, 4, 5, 6, 7, 8) local n = 0 for i = 1, 400 do n = n + get(a, i % 8 / 2) + get(a, (i % 4) * 1.0) set(a, i % 8 * 0.5, i) end print(n, get(a, -0.5), get(a, 7.9))
print(pcall(get, a, "x")) print(pcall(get, a, {})) print(pcall(get, a, nil)) print(pcall(set, a, true, 1))
print(pcall(get, nil, "a")) print(pcall(set, 5, 1, 1)) print("done")
do local a, b = ffi.new("uint8_t[32]"), ffi.new("uint8_t[32]") for i = 0, 31 do b[i] = i end
  for i = 1, 100 do ffi.copy(a, b, i % 32 + 0.0) ffi.fill(a + 3, 2.0, 9) ffi.copy(a + 8, "hello", 3.0) end
  print(ffi.string(a, 12):byte(1, -1)) end
