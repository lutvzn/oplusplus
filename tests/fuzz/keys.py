#!/usr/bin/env python3
"""Random loops that add keys to tables, also ones with two names, and look for, change and remove others in between;
metatables that come late, and collections."""
import random, sys

r = random.Random(int(sys.argv[1]))
T = ["t1", "t2", "t3", "same"]
print("""local objs = {} for i = 1, 500 do objs[i] = i % 4 == 0 and function() return i end or { i } end
local t1, t2, t3, n, h = {}, {}, {}, 0, 0 local same = t1
local function note(x) local y = type(x) == "number" and x or type(x) == "table" and x[1] or type(x) == "string" and #x or x and 1 or 0 h = (h * 31 + y) % 1000003 end""")


def key():
    m = r.choice([5, 40, 100, 499])
    if r.random() < .4: return r.choice(['i * 7919 %% %d' % r.choice([50, 1009, 4001]), 'i * 1000', '-i', 'i %% %d' % m, '(i * 31 %% %d) / 1' % r.choice([97, 2003]), '%d - i' % m, 'i * i', 'i + 0.5', '%d' % r.randint(-1, 9)])
    return r.choice(['"k" .. i %% %d' % m, 'objs[i %% %d + 1]' % m, '"c%d"' % r.randint(1, 6), '("a" .. i):sub(1, %d)' % r.randint(2, 4)])


def val():
    return r.choice(["i", "i / 2", '"v" .. i', "true", "false", "objs[i % 500 + 1]", "{ i }", "n", "print"])


def step(d=0):
    t, k = r.choice(T), key()
    c = r.randrange(11)
    if c < 4: return "%s[%s] = %s" % (t, k, val())
    if c < 6: return "local k = %s if not %s[k] then %s[k] = %s n = n + 1 else note(%s[k]) end" % (k, t, r.choice(T), val(), t)
    if c == 6: return "note(%s[%s])" % (t, k)
    if c == 7: return "%s.c%d = %s note(%s.c%d)" % (t, r.randint(1, 6), val(), r.choice(T), r.randint(1, 6))
    if c == 8: return "if i %% %d == 0 then %s[%s] = nil end" % (r.choice([7, 50]), t, k)
    if c == 9: return "note(getmetatable(%s))" % t
    return "if i %% %d == %d then %s end" % (r.randint(2, 60), r.randint(0, 1), step(d + 1)) if d < 2 else "n = n + 1"


for _ in range(r.randint(1, 4)):
    if r.random() < .3: print("%s = {}" % r.choice(T[:3]))
    print("for i = 1, %d do" % r.choice([100, 300, 900]))
    for _ in range(r.randint(1, 5)): print("  do %s end" % step())
    if r.random() < .3: print("  if i %% %d == 0 then collectgarbage(%s) end" % (r.choice([60, 150]), r.choice(["", '"step"'])))
    if r.random() < .3: print("  if i == %d then setmetatable(%s, { %s }) end" % (r.randint(50, 250), r.choice(["t1", "t2", "same"]), r.choice(["__index = t3", "__index = function(_, k) return #tostring(type(k)) end", "__newindex = function(s, k, v) n = n + 1 rawset(s, k, v) end", "7"])))
    print("end")
print("""for _, t in ipairs { t1, t2, t3, same } do local c, s = 0, 0 for k, v in pairs(t) do c = c + 1
  local x = type(k) == "string" and #k * 7 + k:byte(-1) or type(k) == "table" and k[1] or type(k) == "number" and k or k() s = s + x * (type(v) == "number" and v * 2 or type(v) == "string" and #v or 3) end print(c, ("%.1f"):format(s)) end
print(("%.1f"):format(n), ("%.1f"):format(h))""")
