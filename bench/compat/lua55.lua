-- What LuaJIT's benchmarks need and Lua 5.5 lacks: for LUA_INIT.
unpack, loadstring = table.unpack, load
package.preload.bit = function()
  local function sign(x) return ((x & 0xffffffff) ~ 0x80000000) - 0x80000000 end
  local bit = { tobit = sign }
  function bit.bnot(a) return sign(~a) end
  function bit.band(a, b, ...) if ... then return bit.band(a & b, ...) end return sign(a & b) end
  function bit.bor(a, b, ...) if ... then return bit.bor(a | b, ...) end return sign(a | b) end
  function bit.bxor(a, b, ...) if ... then return bit.bxor(a ~ b, ...) end return sign(a ~ b) end
  function bit.lshift(a, n) return sign(a << (n & 31)) end
  function bit.rshift(a, n) return sign((a & 0xffffffff) >> (n & 31)) end
  function bit.arshift(a, n) return sign(a) // (1 << (n & 31)) end
  function bit.rol(a, n) n = n & 31 a = a & 0xffffffff return sign(a << n | a >> (32 - n)) end
  function bit.bswap(a) return sign(string.unpack(">I4", string.pack("<I4", a & 0xffffffff))) end
  function bit.tohex(a) return ("%08x"):format(a & 0xffffffff) end
  return bit
end
