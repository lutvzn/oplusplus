-- `ipairs` and comparisons where the interpreter works in place, and where it cannot.
local function show(t) local s = {} for i, v, x in ipairs(t) do s[#s+1] = i .. "=" .. tostring(v) .. tostring(x) end print(table.concat(s, " ")) end
show({})
show({1, 2.5, "three", false, true})
show({1, nil, 3})
local h = {} h[2] = "b" h[1] = "a" show(h)
show(setmetatable({"a"}, {__index = function(_, i) if i < 4 then return "m" .. i end end}))
show(setmetatable({}, {__index = {"x", "y"}}))
local grow = {1} for i, v in ipairs(grow) do if i < 5 then grow[#grow+1] = v + 1 end end print(#grow)
local cut = {1, 2, 3, 4} for i in ipairs(cut) do cut[#cut] = nil io.write(i, " ") end print()
local f, s = ipairs({7, 8}) print(f(s, 1)) print(f(s, 2)) print(f(s, -1)) print(pcall(f, s, "1"))
for _, x in ipairs({-1, 0, 1, 2.5, -2.5, 0/0, 1/0, math.mininteger}) do
  print(x < 1, x <= 1, x > 1, x >= 1, x == 1, x + 1, x - 1, x * 2)
end
