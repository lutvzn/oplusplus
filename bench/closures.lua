local function counter() local n = 0 return function(k) n = n + k return n end end
local s = 0
for i = 1, 3000000 do local c = counter() c(1) c(2) s = s + c(i) end
print(s)
