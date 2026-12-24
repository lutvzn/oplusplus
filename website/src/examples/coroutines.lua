local function primes()
  return coroutine.wrap(function()
    local found = {}
    for n = 2, math.huge do
      local prime = true
      for _, p in ipairs(found) do
        if p * p > n then break end
        if n % p == 0 then prime = false break end
      end
      if prime then
        found[#found + 1] = n
        coroutine.yield(n)
      end
    end
  end)
end

local next_prime = primes()
for i = 1, 20 do io.write(next_prime(), " ") end
print()
