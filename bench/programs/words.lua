local w = { "the", "quick", "brown", "fox", "jumps", "over", "lazy", "dog", "lorem", "ipsum", "dolor", "sit" } local b, x = {}, 7
for i = 1, 60000 do x = (x * 16807) % 2147483647 b[i] = w[x % #w + 1] .. (x % 5 == 0 and x % 300 or "") end local text = table.concat(b, " ")
local n = 0 for r = 1, 6 do local c = {} for s in text:gmatch("%a+%d*") do local u = s:upper() c[u] = (c[u] or 0) + 1 end
  local k = {} for s in pairs(c) do k[#k + 1] = s end table.sort(k, function(a, b) if c[a] ~= c[b] then return c[a] > c[b] end return a < b end) n = n + #k + c[k[1]] end print(n)
