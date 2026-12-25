-- The length of lists with nils, which programs for Lua 5.1 expect to be like this. LuaJIT gives others.
local function n(...) return #{...} end
print(#{5, nil, 6}, #{nil, 2}, #{nil, nil, 3}, n(1, nil, 3), n(nil, 2), table.maxn({1, nil, 3}), select("#", unpack({1, nil, 3})))
for i = 1, 200 do local t = {i, nil, 3} assert(#t == 3 and n(i, nil, 3) == 3) end
