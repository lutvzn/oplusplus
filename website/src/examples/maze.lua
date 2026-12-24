-- A new maze on every run.
local W, H = 21, 10
local open, seen = {}, {}

local function visit(x, y)
  seen[y * W + x] = true
  local ways = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  for i = 4, 2, -1 do
    local j = math.random(i)
    ways[i], ways[j] = ways[j], ways[i]
  end
  for _, d in ipairs(ways) do
    local nx, ny = x + d[1], y + d[2]
    if nx >= 0 and nx < W and ny >= 0 and ny < H and not seen[ny * W + nx] then
      -- The wall between two cells is at their sum.
      open[(y + ny) * 2 * W + x + nx] = true
      visit(nx, ny)
    end
  end
end
visit(0, 0)

print("+  " .. ("+--"):rep(W - 1) .. "+")
for y = 0, H - 1 do
  local cells, walls = { "|" }, { "+" }
  for x = 0, W - 1 do
    cells[#cells + 1] = open[2 * y * 2 * W + 2 * x + 1] and "   " or "  |"
    walls[#walls + 1] = (open[(2 * y + 1) * 2 * W + 2 * x] or y == H - 1 and x == W - 1) and "  +" or "--+"
  end
  print(table.concat(cells))
  print(table.concat(walls))
end
