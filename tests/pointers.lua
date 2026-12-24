-- Light userdata keeps its value in a list, whose values may be packed into 8 bytes. The wide ones come last: they change all lists.
local pointer = require("cmod").pointer
for _, h in ipairs { "0", "1000", "5555deadbee0", "7f12deadbee0", "7fffffffffff", "800000000000", "8123456789abcdef", "ffffffffffffffff" } do
  local v, before = pointer(h), {}
  for i = 1, 300 do before[i] = i % 3 == 0 and "s" .. i or i end
  local t = {}
  for i = 1, 300 do t[#t + 1] = v end
  t[301] = pointer(h)
  for i = 1, 301 do assert(t[i] == v and tostring(t[i]) == tostring(v), h) end
  for i = 1, 300 do assert(before[i] == (i % 3 == 0 and "s" .. i or i)) end
  local u = { v, 1.5, v }
  assert(u[1] == v and u[2] == 1.5 and u[3] == v and #u == 3 and ({ [v] = h })[u[3]] == h, h)
end
print("pointers are right in lists")
