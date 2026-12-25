local check = require "luacheck"
local h = assert(io.open("penlight/lua/pl/pretty.lua")) local a = h:read("*a") h:close()
h = assert(io.open("moses/moses.lua")) local b = h:read("*a") h:close()
local n for r = 1, 3 do local rep = check.check_strings({ a, b }) n = #rep[1] + #rep[2] end print(n)
