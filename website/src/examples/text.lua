local text = [[
The moon is a harsh mistress.
The moon has no light of its own;
the light of the moon is the light of the sun.]]

-- Count the words with a pattern.
local count, words = {}, {}
for word in text:lower():gmatch("%a+") do
  if not count[word] then words[#words + 1] = word end
  count[word] = (count[word] or 0) + 1
end

table.sort(words, function(a, b)
  if count[a] ~= count[b] then return count[a] > count[b] end
  return a < b
end)

for i = 1, 6 do
  local w = words[i]
  print(string.format("%-6s %2d %s", w, count[w], ("#"):rep(count[w])))
end

-- Captures can rearrange text.
print((("2026-12-23"):gsub("(%d+)-(%d+)-(%d+)", "%3.%2.%1")))
