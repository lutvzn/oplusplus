local cap, map, head, tail, size = 500, {}, {}, {}, 0 head.n = tail tail.p = head
local function cut(e) e.p.n = e.n e.n.p = e.p end
local function put(e) e.n = head.n e.p = head head.n.p = e head.n = e end
local hit, x = 0, 1
for i = 1, 1500000 do x = (x * 16807) % 2147483647 local k = "k" .. x % 900
  local e = map[k] if e then hit = hit + 1 cut(e) put(e) else if size == cap then local o = tail.p cut(o) map[o.k] = nil size = size - 1 end e = { k = k } map[k] = e put(e) size = size + 1 end
end print(hit)
