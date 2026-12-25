local function lev(a, b) local p = {} for j = 0, #b do p[j] = j end
  for i = 1, #a do local c, ca = { [0] = i }, a:byte(i) for j = 1, #b do c[j] = math.min(p[j] + 1, c[j - 1] + 1, p[j - 1] + (ca == b:byte(j) and 0 or 1)) end p = c end return p[#b] end
local n = 0 for i = 1, 9000 do n = n + lev("optimisation number " .. i, "organisation member " .. i * 7) end print(n)
