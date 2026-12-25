-- string.buffer with C data and dictionaries. The expected output in buffer.txt is LuaJIT's.
local buffer, ffi = require "string.buffer", require "ffi"
local function show(...) local t = { ... } for i = 1, select("#", ...) do t[i] = tostring(t[i]) end print(table.concat(t, " ")) end
local function fails(f, ...) local ok, e = pcall(f, ...) return ok and "no error" or (e:gsub("to '[^']*'", "to it")) end
local function hex(s) return (s:gsub(".", function(c) return ("%02x"):format(c:byte()) end)) end
local b = buffer.new()
-- reserve, commit, ref
local p, n = b:reserve(10) show(ffi.istype("uint8_t *", p), n >= 10, #b)
for i = 0, 4 do p[i] = 65 + i end show(b:commit(5) == b, #b, b:tostring())
local q, m = b:ref() show(q[0], m, ffi.string(q, m)) q[1] = 0x7a show(b:get(3), b, #b)
show(fails(b.commit, b, 1e6), fails(b.commit, b, -1), fails(b.reserve, b, -1), fails(b.reserve, b, "x"))
b:reset() show(#b, select(2, b:ref()))
for i = 1, 300 do local p = b:reserve(7) ffi.copy(p, ("%07d"):format(i), 7) b:commit(7) if i % 3 == 0 then b:skip(10) end end show(#b, b:get(20))
-- putcdata, set
b:reset() local a = ffi.new("char[8]", "abcdefg") b:putcdata(a, 3):putcdata(a + 4, 2) show(b)
show(fails(b.putcdata, b, a), fails(b.putcdata, b, "x", 1), fails(b.putcdata, b, a, -1), fails(b.putcdata, b, 5LL, 1))
show(b:set("hello"), b:get(2), b:put("!"), b:set(a, 4), #b, b:put("x"), b:free(), #b) show(fails(b.set, b, a), fails(b.set, b, {}))
-- arguments
show(b:put(1, 1.5, "x", -3, 1e15, 2^53, 0.1, 1e300, 123456789012), b:putf("%5d|%-4s|%s", 3, "a", {} ~= nil)) show(b:get(0) == "", b:get(1, 2, nil))
show(fails(b.put, b, b), fails(b.put, b, {}), fails(b.put, b, nil), fails(b.put, 1), fails(b.get, b, -1), fails(b.get, b, "x"), fails(b.skip, b))
local c = buffer.new(100):put("other") show(b:reset():put(c, c, 1), b .. "x", "x" .. b, b .. c, #c)
show(fails(buffer.new, -1), fails(buffer.new, "x"), fails(buffer.new, 10, 5), tostring(buffer.new(10, {})) == "")
-- encode: C data, lists from 0, numbers
show(hex(buffer.encode(5LL)), hex(buffer.encode(-1ULL)), hex(buffer.encode(ffi.new("complex", 1, 2))), hex(buffer.encode(1.5)), hex(buffer.encode({ [0] = 1, 2 })), hex(buffer.encode({ 1, 2 })))
for _, v in ipairs { 5LL, 7ULL, ffi.new("complex", 1, 2) } do local x = buffer.decode(buffer.encode(v)) show(x, ffi.typeof(x) == ffi.typeof(v), x == v) end
show(fails(buffer.encode, ffi.new("int[2]")), fails(buffer.encode, print), fails(buffer.encode, a), fails(buffer.encode, io.stdout), fails(buffer.encode))
local deep = {} for _ = 1, 98 do deep = { deep } end show(#buffer.encode(deep), #buffer.encode({ deep }), fails(buffer.encode, { { deep } }))
-- dictionaries
local mt, mt2 = { __index = { kind = "mt" } }, { __index = { kind = "mt2" } }
local options = { dict = { "name", "value", false, "name" }, metatable = { mt, false, mt2 } }
local e, d = buffer.new(options), buffer.new(0, options)
local s = e:encode({ name = setmetatable({}, mt) }):encode(setmetatable({ value = 1 }, mt2)):encode(setmetatable({}, {})):encode("name"):get() show(hex(s))
d:set(s) local x, y, z, w = d:decode(), d:decode(), d:decode(), d:decode() show(x.name.kind, y.kind, y.value, getmetatable(z), w, #d, getmetatable(x.name) == mt)
show(fails(buffer.new, { dict = { 1 } }), fails(buffer.new, { metatable = { "x" } }), tostring(buffer.new({ dict = 5 })) == "")
show(fails(buffer.decode, s), fails(d.decode, d:set("\15\2")), fails(d.decode, d:set("\15\9")), fails(d.decode, d:set("\14\1\8")), fails(d.decode, d:set("\14\0\1")))
-- what is wrong
for _, bad in ipairs { "", "\3x", "\19", "\31", "\10\2\0", "\9\2\33a\1\33a\1", "\9\1", "\224", "\255\1", "\7abc", "\16abc", "\40abc", "\1\1", "\13\9\9\1" } do show(fails(buffer.decode, bad)) end
-- in loops
local str = "some text"
local function run(n) b:reset() for i = 1, n do b:put("a", i, str):put(str:sub(i % 5 + 1, i % 5 + 2), -i) if #b > 100 then b:skip(90) end end return b:get() end show(run(50)) show(run(1000))
local function big(n) b:free() for i = 1, n do b:put("0123456789") end return #b end show(big(100), big(100000)) b:free()
local function mixed(n) local c = buffer.new() for i = 1, n do c:put(i % 2 == 0 and "x" or i) if i > 990 then c:put(i + .5) end end return #c, c:get(30) end show(mixed(1000))
show(pcall(function() for i = 1, 500 do b:put("k") b:skip(i < 400 and 1 or -1) end end)) show(#b)
for i = 1, 300 do local x = buffer.new() x:put(("y"):rep(i * 50)) if i % 100 == 0 then collectgarbage() show(#x, x:get(3)) end end
do -- `put` in compiled code: strings, numbers, more than one, results, long texts, what is no buffer, and `put` of tables.
  local function p(b, s) b:put(s) end local function q(b, s) return (b:put(s)) end local function r(b, s) return b:put(s) end local function two(b, x, y) b:put(x, y) end
  local b = buffer.new() for i = 1, 500 do p(b, "ab" .. i % 10) end print(#b, b:get(12), #b) local same = 0 for i = 1, 500 do if q(b, "x") == b and r(b, "y") == b then same = same + 1 end end print(same, #b)
  b:reset() for i = 1, 300 do p(b, i % 50 == 0 and i or "-") p(b, i % 60 == 0 and i + 0.5 or "") two(b, "<", i % 3) end print(#b, b:tostring():sub(-60))
  local big, h = buffer.new(), 0 local s = ("0123456789"):rep(500) for i = 1, 400 do p(big, s) p(big, "\0") h = h + #big end print(#big, h) big:skip(#big - 3) print(big:get() == "89\0") big:free() p(big, "again") print(big:get())
  local n = 0 for i = 1, 200 do for _, x in ipairs { {}, true, b } do if not pcall(p, b, x) then n = n + 1 end end end print(n) for i = 1, 200 do if not pcall(p, io.stdout, "x") then n = n + 1 end end print(n, (pcall(p, nil, "x")))
  local t = { n = 0, put = function(t, s) t.n = t.n + #s end } for i = 1, 300 do p(t, "abc") p(b, "d") end print(t.n) local put = b.put for i = 1, 300 do put(b, "e") end print(#b)
  local mt = { __tostring = function() return "T" end } b:reset() for i = 1, 200 do p(b, i % 20 == 0 and setmetatable({}, mt) or "u") end print(b)
  local c for i = 1, 3000 do c = buffer.new() for k = 1, 5 do p(c, "text " .. k) end if i % 500 == 0 then collectgarbage() end end print(c) local x = 0 for i = 1, 300 do local a, z = i, i * 1.5 b:reset() for k = 1, 5 do b:put("k") x = x + a * k + z end end print(x, #b)
end
