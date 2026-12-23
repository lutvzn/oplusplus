-- Memory must not grow without end in programs that run for long.
local function used() collectgarbage() collectgarbage() return collectgarbage("count") / 1024 end

-- Garbage with finalizers: waiting for them must not make every cycle longer than the last.
do
  local done, most = 0, 0
  local keys = setmetatable({}, { __mode = "k" })
  for i = 1, 1000000 do
    local o = setmetatable({ i }, { __gc = function(o) done = done + o[1] // o[1] end })
    keys[o] = { o }
    if i % 1000 == 0 then most = math.max(most, collectgarbage("count") / 1024) end
  end
  assert(most < 60, most)
  collectgarbage() collectgarbage()
  assert(done == 1000000 and next(keys) == nil)
end

-- Idle coroutines give their stacks back, and go on with all their values.
do
  local list, before = {}, used()
  local function body(a, ...)
    local b, c = (...), { a }
    while true do
      local d = coroutine.yield(a + b + c[1])
      a = a + d
      if d == 0 then return (function(...) return select("#", ...), a, b end)(table.unpack({}, 1, 200)) end
    end
  end
  for i = 1, 20000 do list[i] = coroutine.create(body) assert(select(2, coroutine.resume(list[i], i, 2, 3)) == 2 * i + 2) end
  local each = (used() - before) * 1024 * 1024 / 20000
  assert(each < 3000, each)
  for round = 1, 3 do
    for i = 1, 20000 do assert(select(2, coroutine.resume(list[i], 1)) == 2 * i + 2 + round) end
    if round < 3 then used() end
  end
  used()
  for i = 1, 20000 do
    if i % 2 == 0 then assert(coroutine.close(list[i])) else
      local ok, n, a, b = coroutine.resume(list[i], 0)
      assert(ok and n == 200 and a == i + 3 and b == 2 and coroutine.status(list[i]) == "dead")
    end
  end
end

-- Closing idle coroutines runs their `__close`, which needs a stack.
do
  local closed = 0
  local mt = { __close = function() closed = closed + 1 local t = { string.byte(("x"):rep(150), 1, -1) } assert(#t == 150) end }
  local list = {}
  for i = 1, 100 do list[i] = coroutine.wrap(function() local x <close> = setmetatable({}, mt) coroutine.yield() error("e") end) list[i]() end
  local two = {}
  for i = 1, 100 do two[i] = coroutine.create(function() local x <close> = setmetatable({}, mt) coroutine.yield() end) coroutine.resume(two[i]) end
  used()
  for i = 1, 100 do assert(not pcall(list[i])) assert(coroutine.close(two[i])) end
  assert(closed == 200)
end

-- Code that comes and goes, more than the area for machine code can hold.
do
  local before = used()
  for i = 1, 60000 do
    local f = load("local a = " .. i .. " local s = 0 for i = 1, 45 do s = s + a if s < 0 then s = s * 2 end end return s")
    assert(f() == 45 * i)
  end
  assert(used() - before < 5)
end
print("memory stays bounded")
