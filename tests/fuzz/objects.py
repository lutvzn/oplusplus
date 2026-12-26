# Random loops that make tables and keep them somewhere, with collections in between: python3 objects.py SEED; odd ones are for LuaJIT mode
import random, sys
seed = int(sys.argv[1]); r = random.Random(seed); old = seed % 2 == 1
def num(): return r.choice(['i', 'i * 2', 'i + 0.5', 'n', 'h', str(r.randint(0, 9))])
def val(d=0): return r.choice([num(), num(), num(), '"v" .. i % 7', 'true', 'false', 'keep[i % 5 + 1]', 'nil', new(d + 1) if d < 2 else 'i'])
def full(d=0):
    v = val(d)
    return v if v != 'nil' and not v.startswith('keep') else 'i'
def new(d=0):
    k = r.random()
    if k < .45: return '{ %s }' % ', '.join((full if r.random() < .8 else val)(d) for _ in range(r.randint(1, 5)))
    if k < .8: return '{ %s }' % ', '.join('%s = %s' % (f, val(d)) for f in r.sample('xyzwvab', r.randint(1, 7)))
    if k < .9: return '{ %s, x = %s }' % (full(d), val(d))
    return '{}'
def place(): return r.choice(['keep[i % 5 + 1]', 'keep[#keep + 1]', 'keep[%d]' % r.randint(1, 5), 'map["k" .. i % 6]', 'box.x', 'box.y', 'up', 'o.next', 'o[1]', 'o.x'])
def stat(d=0):
    # A constructor: the fields are added after the table is there, sometimes more than a small table has room for.
    if r.random() < .15:
        names = r.sample('xyzwvabcd', r.randint(1, 9))
        made = r.choice(['{}', 'setmetatable({}, V)', 'setmetatable({}, V)', 'setmetatable({}, mt)', '{ x = i }'])
        return 'local t = %s %s %s = t %s' % (made, ' '.join('t.%s = %s' % (f, val()) for f in names), place(), r.choice(['', 'note(t)', 't.%s = i' % r.choice('xyzq')]))
    k = r.random()
    if k < .4: return '%s = %s' % (place(), new())
    # Not after a nil in the list: any border may be its length then.
    if k < .45: return 'local t = { %s } %s = t t[#t + 1] = i' % (', '.join(full() for _ in range(r.randint(0, 4))), place())
    if k < .6: return 'local t = %s %s = t %s' % (new(), place(), r.choice(['', 't.x = i', 't[1] = i', 'note(t)', 'o = t', 't.x = nil', 't.y = t']))
    if k < .75: return 'note(%s)' % r.choice(['keep[i % 5 + 1]', 'map["k" .. i % 6]', 'box.x', 'box.y', 'up', 'o'])
    if k < .82: return 'if #keep > %d then keep[#keep] = nil end' % r.choice([5, 60])
    if k < .88: return 'if i %% %d == 0 then collectgarbage(%s) end' % (r.choice([31, 90]), r.choice(["'step'", '']))
    if k < .94: return 'local t = setmetatable(%s, %s) %s = t %s' % (new(), r.choice(['mt', 'V', 'V']), place(), r.choice(['', 'note(t)', 't.x = i', 'note(t + i)', 'note(t + t)', '%s = t + i' % place(), 'if t < 5 then h = h + 1 end', 'if t == o then h = h + 1 end', 'note(t(i))', 'note(t:get())', 'o = t']))
    if k < .96: return r.choice(['if i == 70 then V.__add = add2 end', 'if i % 40 == 0 then V.get = function(s) return i end end', 'if i == 60 then V.__lt = nil V.__lt = function() return i % 2 == 0 end end', 'local t = setmetatable({}, V) setmetatable(t, mt) %s = t' % place()])
    if d < 2: return 'if i %% %d == 0 then %s else %s end' % (r.randint(2, 6), stat(d + 1), stat(d + 1))
    return 'o = %s' % new()
print('''local keep, map, box, up, h, o = { 1, 2, 3, 4, 5 }, {}, {}, nil, 0, {}
local mt = { __index = function(t, k) return nil end }
local V = {} V.__index = V
local function num(v) if type(v) == "table" then v = rawget(v, "x") end return type(v) == "number" and v or 1 end
V.__add = function(a, b) return setmetatable({ x = num(a) + num(b) }, V) end V.__eq = function(a, b) return num(a) == num(b) end V.__call = function(s, n) return num(s) + n end V.get = function(s) return num(s) end
V.__lt = function(a, b) return num(a) < num(b) end local function add2(a, b) return setmetatable({ x = num(b), y = i }, V) end
local function note(v, d)
  d = d or 0
  if type(v) == "table" then h = (h * 3 + 1) % 1000003 if d < 3 then note(v[1], d + 1) note(v[2], d + 1) note(rawget(v, "x"), d + 1) note(rawget(v, "y"), d + 1) note(rawget(v, "z"), d + 1) note(rawget(v, "next"), d + 2) end
  elseif type(v) == "number" then h = (h * 31 + v * 2) % 1000003 elseif v == nil then h = (h * 7 + 2) % 1000003 else h = (h * 5 + #tostring(v)) % 1000003 end
end''')
if not old and r.random() < .3: print('local wide = { 1 << 60 }')
for f in range(3):
    print('local function run%d(n) for i = 1, n do %s if #keep > 200 then for j = #keep, 6, -1 do keep[j] = nil end end if type(o) ~= "table" then o = {} end end end' % (f, ' '.join('do %s end' % stat() for _ in range(r.randint(1, 5)))))
    print('for r = 1, 4 do print(pcall(run%d, r == 4 and 2000 or 150)) for i = 1, #keep do note(keep[i]) end note(up) note(o) for i = 0, 5 do note(map["k" .. i]) end print(("%%.1f"):format(h), #keep) end' % f)
