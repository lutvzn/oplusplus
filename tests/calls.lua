-- `assert` puts the caller's position before a message that is a string, like `error`.
do
  local function fails(...) assert(false, ...) end
  local _, text = pcall(fails, "text")
  assert(text:find("calls%.lua:%d+: text$"))
  local t = {}
  assert(select(2, pcall(fails, t)) == t)
  assert(select(2, pcall(assert, false, "text")) == "text")
end

-- `pcall` nests about 200 deep, however often it is used and left, and by an error or not.
do
  local function deep(n) local ok, r = pcall(deep, n + 1) if ok then return r end return n, r end
  local function deepx(n) local ok, r = xpcall(deepx, type, n + 1) if ok then return r end return n end
  local function thrown(n) local ok, r = pcall(thrown, n + 1) error(ok and 0 or type(r) == "number" and r or n, 0) end
  for i = 1, 20 do
    pcall(error) pcall(pcall, error) pcall(thrown, 1)
    local n = deep(1)
    assert(n > 190 and n < 205, n)
    assert(math.abs(deepx(1) - n) < 3)
    local co = coroutine.wrap(function() pcall(coroutine.yield) return deep(1) end) co()
    assert(math.abs(co() - n) < 3)
  end
  local n, e = 0
  local function last(k) local ok, r = pcall(last, k + 1) if not ok then e = e or r end end
  last(1)
  assert(e == "C stack overflow", e)
end

-- The loop checks its math calls, but the recursive tail call isn't inlined.
-- Replacing its upvalue must invalidate the compiled call.
do
  local abs = math.abs
  local function descend(n)
    local sum = 1
    for i = 1, n do
      sum = sum + abs(i) + abs(i)
      if i == n then return descend(n - 1) end
    end
    return sum
  end
  local original = descend
  for i = 1, 100 do assert(original(2) == 1) end
  debug.setupvalue(original, 2, function(n) return n end)
  assert(original(40) == 39)
end
print("errors and nested calls are as in the reference")
