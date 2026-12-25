local class = require "middleclass"
local A = class("A") function A:initialize(x) self.x = x end function A:area() return self.x end function A.__add(a, b) return a.class:new(a.x + b.x) end
local B = class("B", A) function B:initialize(x, y) A.initialize(self, x) self.y = y end function B:area() return A.area(self) * self.y end
local n = 0 for i = 1, 300000 do local a, b = A:new(i % 7), B:new(i % 5, 2) n = n + a:area() + b:area() + (a + a).x + (b:isInstanceOf(A) and 1 or 0) end print(("%d"):format(n))
