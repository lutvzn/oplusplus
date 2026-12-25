local List, lexer, stringx, tablex = require "pl.List", require "pl.lexer", require "pl.stringx", require "pl.tablex"
local h = assert(io.open("penlight/lua/pl/data.lua")) local src = h:read("*a") h:close()
local n = 0
for r = 1, 12 do
  for t, v in lexer.lua(src) do n = n + #t end
  for _, l in ipairs(stringx.splitlines(src)) do n = n + #stringx.split(l) + #stringx.strip(l) end
  local l = List.range(1, 3000):map(function(x) return x * 2 end):filter(function(x) return x % 3 == 0 end) n = n + #l + tablex.reduce("+", l)
end print(("%d"):format(n))
