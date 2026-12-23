-- Everything a program can do to hide an object from a collection that is under way, with enough other objects alive
-- that it takes many steps. Each kind of store runs in a function of its own, so that it becomes machine code.
local ballast = {}
for i = 1, 30000 do ballast[i] = { i, name = "b" .. i } end

local serial = 0
local function new() serial = serial + 1 return { id = serial, text = "t" .. serial, sub = { serial } } end
local function good(o, id) assert(o.id == id and o.text == "t" .. id and o.sub[1] == id) end

-- Each kind: put(i, o) hides o in place i, get(i) brings it back.
local N, kinds = 64, {}
do
  local t = {}
  for i = 1, N do t[i] = false end
  kinds.array = { function(i, o) t[i] = o end, function(i) return t[i] end }
end
do
  local t = {}
  for i = 1, N do t[i] = {} end
  kinds.field = { function(i, o) t[i].x = o end, function(i) return t[i].x end }
end
do
  local t = {}
  for i = 1, N do t[i] = {} end
  kinds.key = { function(i, o) t[i] = nil t[i] = { [o] = i } end, function(i) return (next(t[i])) end }
end
do
  local t = {}
  kinds.newkey = { function(i, o) t["k" .. i] = nil t["k" .. i] = o end, function(i) return t["k" .. i] end }
end
do
  local t = {}
  for i = 1, N do t[i] = {} end
  kinds.append = { function(i, o) local l = t[i] if #l > 5 then l = {} t[i] = l end l[#l + 1] = o end, function(i) return t[i][#t[i]] end }
  local u = {}
  for i = 1, N do u[i] = {} end
  kinds.insert = { function(i, o) if #u[i] > 5 then table.remove(u[i], 1) end table.insert(u[i], o) end, function(i) return u[i][#u[i]] end }
  local w = {}
  for i = 1, N do w[i] = {} end
  kinds.front = { function(i, o) table.insert(w[i], 1, o) if #w[i] > 5 then table.remove(w[i]) end end, function(i) return w[i][1] end }
end
do
  local set, get = {}, {}
  for i = 1, N do local v set[i] = function(o) v = o end get[i] = function() return v end end
  kinds.variable = { function(i, o) set[i](o) end, function(i) return get[i]() end }
end
do
  local get = {}
  for i = 1, N do get[i] = { f = print } end
  kinds.closed = { function(i, o) local v local f = function() return v end get[i].f = f v = o end, function(i) return get[i].f() end }
end
do
  local get = {}
  -- The variable is the coroutine's until that is gone.
  kinds.dropped = { function(i, o)
    local co = coroutine.wrap(function() local v get[i] = function() return v end coroutine.yield() v = o coroutine.yield() end)
    co() co()
  end, function(i) return get[i]() end }
  local cos = {}
  local function body(o) while true do o = coroutine.yield(o) or o end end
  for i = 1, N do cos[i] = coroutine.create(body) coroutine.resume(cos[i]) end
  kinds.coroutine = { function(i, o) coroutine.resume(cos[i], o) end, function(i) return select(2, coroutine.resume(cos[i])) end }
end
do
  local t = {}
  for i = 1, N do t[i] = {} end
  kinds.metatable = { function(i, o) setmetatable(t[i], o) end, function(i) return getmetatable(t[i]) end }
  local u = {}
  for i = 1, N do u[i] = setmetatable({}, { __newindex = function(_, k, v) rawset(ballast[i], k, v) end }) end
  kinds.newindex = { function(i, o) ballast[i].z = nil u[i].z = o end, function(i) return ballast[i].z end }
end
do
  local a, b = {}, {}
  for i = 1, N do local v a[i] = function() return v end end
  kinds.join = { function(i, o) local v = o debug.upvaluejoin(a[i], 1, function() return v end, 1) end, function(i) return a[i]() end }
  for i = 1, N do local v b[i] = function() return v end end
  kinds.setupvalue = { function(i, o) debug.setupvalue(b[i], 1, o) end, function(i) return b[i]() end }
  local cos = {}
  for i = 1, N do cos[i] = coroutine.create(function() local v = 0 while true do coroutine.yield(v) end end) coroutine.resume(cos[i]) end
  kinds.setlocal = { function(i, o) assert(debug.setlocal(cos[i], 1, 1, o)) end, function(i) return select(2, debug.getlocal(cos[i], 1, 1)) end }
end
do
  local t = setmetatable({}, { __mode = "k" })
  local keys = {}
  kinds.ephemeron = { function(i, o) keys[i] = { o.id } t[keys[i]] = o end, function(i) return t[keys[i]] end }
end
do
  local t = {}
  kinds.code = { function(i, o) t[i] = load("local o = ... return function() return o, 'c" .. o.id .. "' end")(o) end,
    function(i) local o, s = t[i]() assert(s == "c" .. o.id) return o end }
end
do
  local t = {}
  -- What only a finalizer can reach has to be there when it runs.
  kinds.finalizer = { function(i, o) t[i] = o local id, mine = o.id, new() local mid = mine.id
    setmetatable({}, { __gc = function() good(o, id) good(mine, mid) end }) end, function(i) return t[i] end }
end

-- The garbage in between moves the collection on, to another place each time.
local function wait(n) local s for i = 1, n do s = { i, "w" .. i } end return s end
for name, k in pairs(kinds) do
  local put, get, ids = k[1], k[2], {}
  for round = 1, 60 do
    for i = 1, N do
      if ids[i] and (round + i) % 3 == 0 then good(get(i), ids[i]) end
      local o = new()
      ids[i] = o.id
      put(i, o)
      o = nil
      wait((round * 7 + i * 13) % 40)
    end
  end
  for i = 1, N do good(get(i), ids[i]) end
end

-- A big table that is sorted, moved about and rebuilt while the collector goes through it.
do
  local big, sum = {}, 0
  for i = 1, 20000 do big[i] = { v = (i * 7919) % 20011 } sum = sum + big[i].v end
  for round = 1, 3 do
    table.sort(big, function(a, b) local t = { a } return t[1].v < b.v end)
    for i = 1, #big, 2 do local j = (i * 31) % #big + 1 big[i], big[j] = big[j], big[i] if i % 9 == 0 then wait(3) end end
    local other, n = {}, 0
    for i, o in ipairs(big) do other["k" .. i] = o big[i] = false end
    for i = 1, 20000 do big[i] = other["k" .. i] other["k" .. i] = nil n = n + big[i].v end
    assert(n == sum)
  end
end

-- Texts that die and come back.
do
  local seen = {}
  for i = 1, 200000 do
    local s = "again" .. i % 5000
    seen[s] = (seen[s] or 0) + 1
    if i % 5000 == 0 then for k in pairs(seen) do if #k % 2 == 0 then seen[k] = nil end end end
  end
  for k, n in pairs(seen) do assert(n == 40 and k:sub(1, 5) == "again") end
end
for i = 1, #ballast do assert(ballast[i][1] == i and ballast[i].name == "b" .. i) end
collectgarbage()
print("nothing alive is lost")
