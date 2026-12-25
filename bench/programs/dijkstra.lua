local N = 20000 local adj, x = {}, 5 for i = 1, N do local e = {} for k = 1, 5 do x = (x * 16807) % 2147483647 e[k] = { to = x % N + 1, w = x % 97 + 1 } end adj[i] = e end
local function run(s) local d, h, n = {}, { { 0, s } }, 1 d[s] = 0
  while n > 0 do local t = h[1] local l = h[n] h[n] = nil n = n - 1
    if n > 0 then local i = 1 while true do local c = i * 2 if c > n then break end if c < n and h[c + 1][1] < h[c][1] then c = c + 1 end if h[c][1] >= l[1] then break end h[i] = h[c] i = c end h[i] = l end
    if t[1] == d[t[2]] then for _, e in ipairs(adj[t[2]]) do local nd = t[1] + e.w if not d[e.to] or nd < d[e.to] then d[e.to] = nd n = n + 1 local i = n while i > 1 do local p = (i - i % 2) / 2 if h[p][1] <= nd then break end h[i] = h[p] i = p end h[i] = { nd, e.to } end end end
  end local m = 0 for i = 1, N do m = m + (d[i] or 0) end return m end
local n = 0 for s = 1, 6 do n = n + run(s) end print(n)
