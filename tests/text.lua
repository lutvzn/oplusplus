-- Files with both kinds of line ends, opened with and without "b". The output must be as C Lua's on the same system.
local name = os.tmpname()
local function write(mode, s) local f = assert(io.open(name, mode)) f:write(s) f:close() end
local function raw() local f = assert(io.open(name, "rb")) local s = f:read("a") f:close() return s end
for _, s in ipairs { "a\nb\n", "a\r\nb\r\n", "\r\n\n\r\r\nx\r", "\r", "", "one\ntwo\r\nthree" } do
  for _, mode in ipairs { "w", "wb" } do
    write(mode, s)
    print(("%q %s %q"):format(s, mode, raw()))
    for _, r in ipairs { "r", "rb" } do
      local f = assert(io.open(name, r)) io.write(("  %q"):format(f:read("a")))
      f:seek("set") for l in f:lines("L") do io.write((" %q"):format(l)) end
      if mode == "wb" then f:seek("set") f:read(2) io.write(" ", #(f:read("a"))) end
      print() f:close()
    end
  end
end
-- positions after reading lines of a file that is all of one kind
local t = {} for i = 1, 30000 do t[i] = ("x"):rep(i % 7) .. i end
write("w", table.concat(t, "\n") .. "\n")
local f = assert(io.open(name, "r")) local n, at = 0, {}
for l in f:lines() do n = n + 1 assert(l == t[n]) if n % 6007 == 0 then at[#at + 1] = { n, f:seek() } end end
for _, p in ipairs(at) do f:seek("set", p[2]) assert(f:read() == t[p[1] + 1]) io.write(p[2], " ") end
print(n, f:seek("end")) f:close()
f = assert(io.open(name, "r+")) f:read() f:seek("cur", 0) f:write("Y") f:seek("cur", 0) print((f:read())) f:close()
f = assert(io.open(name, "a")) f:write("end\n") f:close() print(#raw())
os.remove(name)
