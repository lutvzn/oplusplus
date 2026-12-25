local t = {} for i = 1, 20000 do t[i] = ('%d,"name %d",%d,%s'):format(i, i % 100, i * 3 % 1000, i % 2 == 0 and "yes" or "no") end local text = table.concat(t, "\n") .. "\n"
local n = 0 for r = 1, 5 do local g = {} for line in text:gmatch("(.-)\n") do local f = {} for c in (line .. ","):gmatch("([^,]*),") do f[#f + 1] = (c:gsub('^"(.*)"$', "%1")) end
  g[f[2]] = (g[f[2]] or 0) + tonumber(f[3]) if f[4] == "yes" then n = n + 1 end end n = n + g["name 7"] end print(n)
