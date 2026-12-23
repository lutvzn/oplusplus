local n, c = 5000000, 0
for _ = 1, 3 do
  local p = {}
  for i = 2, n do p[i] = true end
  for i = 2, n // 2 do if p[i] then for j = i * i, n, i do p[j] = false end end end
  c = 0
  for i = 2, n do if p[i] then c = c + 1 end end
end
print(c)
