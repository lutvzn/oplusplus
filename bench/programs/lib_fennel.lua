local f = require "fennel"
local function read(p) local h = assert(io.open(p)) local s = h:read("*a") h:close() return s end
local n = 0
for r = 1, 3 do for _, m in ipairs { "parser", "view", "utils", "friend", "repl" } do
  n = n + #f.compileString(read("fennel/src/fennel/" .. m .. ".fnl"), { filename = m, allowedGlobals = false, requireAsInclude = false })
end end print(n > 1000)
