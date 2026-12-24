for y = -1.2, 1.2, 0.1 do
  local line = {}
  for x = -2.1, 0.7, 0.045 do
    local r, i, n = 0.0, 0.0, 0
    while n < 60 and r * r + i * i < 4 do
      r, i, n = r * r - i * i + x, 2 * r * i + y, n + 1
    end
    line[#line + 1] = n == 60 and "#" or (" .:-=+*%"):sub(n % 8 + 1, n % 8 + 1)
  end
  print(table.concat(line))
end
