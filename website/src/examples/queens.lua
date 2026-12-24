-- Place 8 queens so that none attacks another.
local N = 8
local col = {}

local function safe(row, c)
  for r = 1, row - 1 do
    if col[r] == c or row - r == math.abs(col[r] - c) then return false end
  end
  return true
end

local solutions = 0
local function place(row)
  if row > N then
    solutions = solutions + 1
    if solutions == 1 then
      for r = 1, N do
        print((". "):rep(col[r] - 1) .. "Q " .. (". "):rep(N - col[r]))
      end
    end
    return
  end
  for c = 1, N do
    if safe(row, c) then
      col[row] = c
      place(row + 1)
    end
  end
end

place(1)
print(solutions .. " solutions")
