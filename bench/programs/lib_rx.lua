local Rx = require "rx"
local n = 0 for r = 1, 120 do
  Rx.Observable.fromRange(1, 1000):map(function(x) return x * 3 end):filter(function(x) return x % 2 == 0 end):scan(function(a, b) return a + b end, 0):takeLast(3):subscribe(function(x) n = n + x end)
end print(("%d"):format(n))
