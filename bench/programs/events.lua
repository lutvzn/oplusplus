local E = {} E.__index = E function E.new() return setmetatable({ h = {} }, E) end function E:on(k, f) local l = self.h[k] or {} self.h[k] = l l[#l + 1] = f end function E:emit(k, ...) local l = self.h[k] if l then for i = 1, #l do l[i](...) end end end
local bus, n = E.new(), 0 for i = 1, 5 do bus:on("tick", function(a, b) n = n + a * i + b end) end bus:on("tock", function(...) n = n + select("#", ...) end)
for i = 1, 1000000 do bus:emit("tick", i % 10, 1) if i % 4 == 0 then bus:emit("tock", 1, 2, 3) end end print(("%d"):format(n))
