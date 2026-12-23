local function make(d) if d == 0 then return {} end return {make(d-1), make(d-1)} end
local function check(t) if t[1] then return 1 + check(t[1]) + check(t[2]) end return 1 end
local keep, n = make(16), 0
for _ = 1, 60 do n = n + check(make(14)) end
print(n, check(keep))
