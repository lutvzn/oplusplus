-- Metatables teach tables what +, *, == and tostring mean.
local Vec = {}
Vec.__index = Vec

local function vec(x, y)
  return setmetatable({ x = x, y = y }, Vec)
end

function Vec.__add(a, b) return vec(a.x + b.x, a.y + b.y) end
function Vec.__mul(a, k) return vec(a.x * k, a.y * k) end
function Vec.__eq(a, b) return a.x == b.x and a.y == b.y end
function Vec.__len(a) return (a.x ^ 2 + a.y ^ 2) ^ 0.5 end
function Vec.__tostring(a) return "(" .. a.x .. ", " .. a.y .. ")" end

local v = vec(1, 2) + vec(2, 2)
print(v, v * 10, #v)
print(v == vec(3, 4))

-- __index can also make up missing fields.
local squares = setmetatable({}, { __index = function(_, n) return n * n end })
print(squares[12])
