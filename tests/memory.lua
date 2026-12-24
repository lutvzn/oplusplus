-- Memory must not grow without end in programs that run for long.
local function used() collectgarbage() collectgarbage() return collectgarbage("count") / 1024 end

local function rss()
  local f = io.open("/proc/self/status")
  if not f then return 0 end
  local s = f:read("a") f:close()
  return tonumber(s:match("VmRSS:%s+(%d+)")) * 1024
end

-- Small tables are compact. This comes first and keeps them all, as freed memory would hide what is used.
local tables = {}
do
  local function check(limit, make)
    local list = {}
    for i = 1, 50000 do list[i] = false end
    used()
    local before = rss()
    for i = 1, 50000 do list[i] = make(i) end
    local each = (rss() - before) / 50000
    assert(each < limit, each)
    tables[#tables + 1] = list
  end
  check(145, function(i) return { x = i, y = i } end)
  check(300, function(i) local t = {} for k = 1, 10 do t[k] = i end return t end)
end

-- Loaded functions are small and count in full, and loading a large source takes no memory for long.
do
  local before, at = used(), rss()
  local f = assert(load("return {" .. ("function() end,"):rep(20000) .. "}"))
  local counted = (used() - before) * 2^20
  assert(counted < 20000 * 160, counted)
  assert(rss() - at < counted * 1.6, rss() - at)
  local n, piece = 0, "function f() local a = 1 return a end --" .. ("x"):rep(200) .. "\n"
  at = rss()
  f = assert(load(function() n = n + 1 return n <= 20000 and piece or nil end))
  assert(rss() - at < 6e6, rss() - at)
end

-- Waiting coroutines are small from the start, not only after a collection.
do
  used()
  local list, before = {}, rss()
  collectgarbage("stop")
  for i = 1, 30000 do list[i] = coroutine.wrap(function(a) while true do a = a + coroutine.yield(a) end end) list[i](i) end
  local each = (rss() - before) / 30000
  collectgarbage("restart")
  assert(each < 3000, each)
  tables = nil
  for round = 1, 3 do for i = 1, 30000 do assert(list[i](1) == i + round) end end
end
used()

-- A table that takes over a dead one's memory counts in full, or the next collection comes too late.
for _, make in ipairs { function(i) return { i, i, i, i } end, function(i) local t = {} for k = 1, 4 do t[k] = i end return t end } do
  for _ = 1, 3 do
    used()
    collectgarbage("stop")
    local list = table.create(20000)
    local before = collectgarbage("count")
    for i = 1, 20000 do list[i] = make(i) end
    local each = (collectgarbage("count") - before) * 1024 / 20000
    collectgarbage("restart")
    assert(each > 85, each)
  end
end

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

-- The stack's limit is the same again after a message handler had some room above it.
do
  collectgarbage("stop")
  local function fits(n) return (pcall(function() return select("#", table.unpack({}, 1, n)) end)) end
  local function deep() return 1 + deep() end
  local low, high = 1, 1 << 21
  while high - low > 1 do local mid = (low + high) // 2 if fits(mid) then low = mid else high = mid end end
  assert(not xpcall(deep, function() return pcall(deep) end))
  assert(fits(low) and not fits(low + 1))
  collectgarbage("restart")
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
