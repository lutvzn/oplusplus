local t, n = {}, 0
for i = 1, 1000000 do t[#t + 1] = "k" .. i % 5000 .. ":" .. i end
local s = table.concat(t, ",")
for k, v in s:gmatch("(k%d+):(%d+)") do n = n + #k + tonumber(v) % 3 end
print(n, #s:gsub("%d", "x"), s:upper():find("K4999:999", 1, true))
