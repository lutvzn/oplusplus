-- Binary chunks: what `string.dump` writes loads again and does the same, and a damaged one is refused instead of run.
local load = loadstring or load
local sources = {
  "local s = 0 for i = 1, 300 do s = s + i % 7 end return s",
  "local t = {} for i = 1, 9 do t[i] = function() return i end end return t[4]() + #t",
  "local function f(...) local t = { 1, 2, ... } return #t, ... end return f(7, 8)",
  "local s = 0 for k, v in pairs({ a = 1, b = 2, 3, 4, { 5 } }) do if v == 3 then s = s + v end end return s",
  "local x = ... while true do x = (x or 0) + 1 if x > 5 then break end end return x .. 'a' .. x, not x",
}
-- LuaJIT mode's bit operators are calls that the chunk names.
if jit then sources[#sources + 1] = "local a = ... a = a or 77 return a & 5, ~a, a << 2, a ~ 3, a | 8, a >> 1" end
local function text(a, b, c, d, e, f) return ("%s %s %s %s %s %s"):format(tostring(a), tostring(b), tostring(c), tostring(d), tostring(e), tostring(f)) end
local function all(f) return text(f()) end
for _, s in ipairs(sources) do
  for _, strip in ipairs { false, true } do
    local d = string.dump(assert(load(s)), strip)
    local f = assert(load(d))
    assert(string.dump(f, strip) == d, s)
    for _ = 1, 60 do assert(all(f) == all(load(s)), s) end
  end
end

-- Byte `o` of the last instruction that looks like `find`, becomes `to`.
local function damage(source, find, o, to)
  local d, at = string.dump(assert(load(source)), true), nil
  for i = 41, #d - 7 do if d:sub(i, i + #find - 1) == find then at = i end end
  assert(at, source)
  assert(load(d))
  return load(d:sub(1, at + o - 1) .. string.char(to) .. d:sub(at + o + 1))
end
local call = "\64\0\2\0\1\0\0\0" -- CALL a = 0 b = 2 c = 1
local none = "\67\0\1\0\0\0\0\0" -- RETURN0
local list = "\74\0\2\0\0\0\0\0" -- SETLIST a = 0 b = 2 c = 0
for i, c in ipairs {
  { "print(1)", call, 0, 99 }, -- no such instruction
  { "print(1)", call, 1, 200 }, -- no such register
  { "print(1)", call, 2, 0 }, -- takes a list that nothing has left
  { "print(1)", call, 4, 0 }, -- leaves a list that nothing takes
  { "print(1)", call, 6, 1 }, -- a bit without a meaning
  { "local t = { 1, 2 }", list, 1, 1 }, -- fills what is no table
  { "local t = { 1, 2 }", list, 4, 9 }, -- leaves a gap
  { "x = 'a'", "\14\0\0\0\1\0\1\0", 2, 77 }, -- no such constant
  { "x = 'a'", "\14\0\0\0\1\0\1\0", 1, 3 }, -- no such upvalue
  { "for i = 1, 3 do local a = 1 end", "\1\3\1\0\0\0\0\0", 1, 0 }, -- changes the loop's count
  { "for i = 1, 3 do local a = 1 end", "\70\0\1\0\0\0\0\0", 2, 0 }, -- a loop without an end
  { "while x do end", "\52\0", 2, 3 }, -- jumps out of the function
} do
  local ok, f, e = pcall(damage, c[1], c[2], c[3], c[4])
  assert(ok, f)
  assert(not f and e:find("bad binary format", 1, true), "case " .. i)
end
print "binary chunks are checked"
