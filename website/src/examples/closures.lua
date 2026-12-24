-- A function keeps the variables around it alive.
local function counter()
  local n = 0
  return function(by)
    n = n + (by or 1)
    return n
  end
end

local a, b = counter(), counter()
print(a(), a(), a(10)) --> 1  2  12
print(b())             --> 1

-- Functions are values, so they can wrap each other.
local function memoize(f)
  local seen = {}
  return function(n)
    seen[n] = seen[n] or f(n)
    return seen[n]
  end
end

local fib
fib = memoize(function(n)
  return n < 2 and n or fib(n - 1) + fib(n - 2)
end)
print("fib(90) = " .. fib(90))
