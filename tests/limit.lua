-- Run with `-m 64`: scripts can catch running out of memory, and go on.
local function fails(f)
  local ok, e = pcall(f)
  assert(not ok and e == "not enough memory", e)
  collectgarbage()
  assert(collectgarbage("count") < 8 * 1024, collectgarbage("count"))
end

local big = ("x"):rep(1 << 20)
for round = 1, 2 do
  fails(function() local t = {} for i = 1, 1e9 do t[i] = i end end)
  fails(function() local t = {} for i = 1, 1e9 do t["k" .. i] = i end end)
  fails(function() local t = {} for i = 1, 1e9 do t[i] = { i } end end)
  fails(function() local t for i = 1, 1e9 do t = { t } end end)
  fails(function() local t for i = 1, 1e9 do local u = t t = function() return u end end end)
  fails(function() local t = {} for i = 1, 1e9 do t[i] = coroutine.wrap(print) end end)
  fails(function() local t = {} for i = 1, 1e9 do table.insert(t, i) end end)
  fails(function() local s = "x" while true do s = s .. s end end)
  fails(function() return ("x"):rep(1 << 30) end)
  fails(function() local t = {} for i = 1, 1000 do t[i] = big end return table.concat(t) end)
  fails(function() return (("x"):rep(1000):gsub("x", big)) end)
  fails(function() return (("%s"):rep(100)):format(table.unpack(setmetatable({}, { __index = function() return big end }), 1, 100)) end)
  fails(function() return table.create(1 << 26) end)
  fails(function() local t = {} for i = 1, 1e9 do t[i] = i .. "" end end)
  -- Inside a coroutine, a metamethod and a finalizer's reach.
  fails(coroutine.wrap(function() local t = {} for i = 1, 1e9 do t[i] = { i } end end))
  fails(function() return setmetatable({}, { __index = function() local t = {} while true do t = { t } end end }).x end)
  -- No handler sees it, as in the reference.
  local ok, e = xpcall(function() local t while true do t = { t } end end, function() return "handled" end)
  assert(not ok and e == "not enough memory")
end

-- Garbage is not counted, whatever kind it is and whether the collector is stopped or not.
for _, how in ipairs { "restart", "stop" } do
  collectgarbage(how)
  for i = 1, 200 do local s = big .. i; assert(#s > 1 << 20) end
  for i = 1, 300 do assert(#table.concat({ big, big }, i) > 2 << 20) end
  local done = 0
  for i = 1, 500000 do setmetatable({ i, i, i }, { __gc = function() done = done + 1 end }) end
  assert(done > 0 or how == "stop")
end
collectgarbage("restart")
print("memory limit holds")
