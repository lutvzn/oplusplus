-- Lua 5.5 can check global names: after this line,
-- only the ones you declare can be used.
global print, load, table

print(load([[
  global print
  prnt("a typo")
]]))

-- A vararg can have a name, and then it is a table.
local function sum(...args)
  local s = 0
  for i = 1, args.n do s = s + args[i] end
  return s, args.n
end
print(sum(3, 4, 5))

-- Loop variables are read-only.
print(load("for i = 1, 3 do i = i + 1 end"))

-- table.create makes room for a list before you fill it.
local t = table.create(1000)
for i = 1, 1000 do t[i] = i * i end
print(#t, t[1000])
