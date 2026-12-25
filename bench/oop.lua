local P = {} P.__index = P
function P.new(x, y) return setmetatable({x = x, y = y}, P) end
function P:add(o) return P.new(self.x + o.x, self.y + o.y) end
function P:len2() return self.x * self.x + self.y * self.y end
local a, d, s, keep = P.new(0, 0), P.new(1, 2), 0, {}
-- The objects are kept for a while, so that they have to be made.
for i = 1, 10000000 do a = a:add(d) keep[i % 64 + 1] = a if i % 100 == 0 then s = s + keep[i % 7 + 1]:len2() % 7 end end
print(a.x, a.y, s, #keep)
