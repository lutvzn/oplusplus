-- Errors can be any value, and pcall catches them.
local function withdraw(balance, amount)
  if amount > balance then
    error({ code = "funds", missing = amount - balance })
  end
  return balance - amount
end

print(pcall(withdraw, 100, 30))

local ok, err = pcall(withdraw, 100, 250)
print(ok, err.code, err.missing)

-- A <close> variable cleans up, whatever happens.
local function open(name)
  print("open " .. name)
  return setmetatable({}, { __close = function() print("close " .. name) end })
end

print(pcall(function()
  local file <close> = open("data")
  local x = nil
  return x.field
end))

-- An error nobody catches ends the program with a traceback.
error("the end")
