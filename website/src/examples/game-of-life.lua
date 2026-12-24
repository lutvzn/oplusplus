-- Conway's Game of Life: a glider and a blinker.
local W, H = 24, 10
local alive = {}
local function key(x, y) return (y % H) * W + x % W end

for _, c in ipairs { { 2, 1 }, { 3, 2 }, { 1, 3 }, { 2, 3 }, { 3, 3 }, { 16, 4 }, { 17, 4 }, { 18, 4 } } do
  alive[key(c[1], c[2])] = true
end

local function step()
  local new = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local n = 0
      for dy = -1, 1 do
        for dx = -1, 1 do
          if (dx ~= 0 or dy ~= 0) and alive[key(x + dx, y + dy)] then n = n + 1 end
        end
      end
      if n == 3 or n == 2 and alive[key(x, y)] then new[key(x, y)] = true end
    end
  end
  alive = new
end

for generation = 0, 12 do
  if generation % 4 == 0 then
    print("generation " .. generation)
    for y = 0, H - 1 do
      local line = {}
      for x = 0, W - 1 do line[#line + 1] = alive[key(x, y)] and "O " or ". " end
      print(table.concat(line))
    end
  end
  step()
end
