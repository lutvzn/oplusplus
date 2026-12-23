import sys
# Numbers as text, in every precision. `%#g` is left out: glibc drops a zero when a tie like 99.5 rounds up to 1.0e+02.
print('''math.randomseed(%s) local r = math.random
local special = {0.0, 5e-324, 1.7976931348623157e308, 2.0^63, 9.5, 99.5, 999999.5, 2.3456789012e76}
local kinds = {function() return string.unpack("d", string.pack("i8", r(0))) end, function() return r(0) + 0.0 end, function() return r(1000) / 2^r(12) end,
  function() return (r(2^20) * 2 + 1) * 2.0^r(-60, 200) end, function() return 10.0^r(-320, 308) end, function() return r(9999) * 10.0^r(-30, 30) end,
  function() return r(2^53) * 2.0^r(-1074, 900) end, function() return (r(99) * 10 + 5) * 10.0^r(20) end, function() return special[r(#special)] end}
for _ = 1, 500 do
  local x = kinds[r(#kinds)]() if r(2) == 1 then x = -x end
  local kind = ({"e", "f", "g", "E", "G"})[r(5)] local flag = ({"", "#", "+"})[r(3)] if kind:lower() == "g" and flag == "#" then flag = "" end
  local f = "%%" .. flag .. "." .. (r(4) == 1 and r(0, 99) or r(0, 22)) .. kind
  if x == x then print(f, ("%%a"):format(x), f:format(x), x, tonumber(tostring(x)) == x) end
end'''%sys.argv[1])
