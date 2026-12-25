# Random loops that clear and refill lists, fields and other entries: python3 clears.py SEED; odd ones are for LuaJIT mode
import random, sys
seed = int(sys.argv[1]); r = random.Random(seed); old = seed % 2 == 1
names = ['a', 'b', 'c']
def idx(): return r.choice(['i', '#%s' % r.choice(names), '#%s + 1' % r.choice(names), 'i %% %d + 1' % r.choice([3, 7, 20]), str(r.randint(0, 6)), 'n - i + 1', 'i * 100'])
def val(): return r.choice(['i', 'i', 'i + 0.5', '"s" .. i % 5', 'true', 'f', 'nil', 'nil'])
def stat(d):
    t, k = r.choice(names), r.random()
    if k < .15: return '%s[#%s + 1] = %s' % (t, t, r.choice(['i', 'i', '"x"', 'i / 2']))
    if k < .3: return '%s[#%s] = nil' % (t, t) if r.random() < .5 else 'if #%s > 0 then h = mix(h, %s[#%s]) %s[#%s] = nil end' % ((t,) * 5)
    if k < .45: return '%s[%s] = %s' % (t, idx(), val())
    if k < .55: return '%s.%s = %s' % (t, r.choice('xyz'), val())
    if k < .65: return 'local k = "k" .. i %% %d if %s[k] then %s[k] = nil else %s[k] = i end' % (r.randint(2, 12), t, t, t)
    if k < .8: return 'h = mix(h, %s[%s])' % (t, idx())
    if k < .87: return 'h = mix(h, %s.%s)' % (t, r.choice('xyz'))
    if d < 2: return 'if i %% %d == %d then %s else %s end' % (r.randint(2, 5), r.randint(0, 1), stat(d + 1), stat(d + 1))
    return 'h = h + 1'
print('local function mix(h, v) if type(v) == "number" then return (h * 31 + v * 2) % 1000003 elseif v == nil or type(v) == "function" then return (h * 7 + 1) % 1000003 end return (h * 5 + #tostring(v)) % 1000003 end')
print('local function show(h) return ("%.1f"):format(h) end')
if not old and r.random() < .5: print('local wide = { 1 << 60 }')
# With holes any border may be the length: only its being one is compared.
print('local function border(t) local n = #t return (n == 0 or t[n] ~= nil) and t[n + 1] == nil end')
print('local function sum(t) local s, c = 0, 0 for k, v in pairs(t) do c = c + 1 s = s + mix(#tostring(k), v) end return c, show(s) end')
for f in range(3):
    holes = r.random() < .5
    if holes: body = [stat(0).replace('#a', 'na').replace('#b', 'nb').replace('#c', 'nc') for _ in range(r.randint(2, 6))]
    else:
        body = []
        for _ in range(r.randint(2, 6)):
            t = r.choice(names)
            body.append(r.choice(['%s[#%s + 1] = i' % (t, t), '%s[#%s + 1] = i + 0.5' % (t, t), 'if #%s > %d then h = mix(h, %s[#%s]) %s[#%s] = nil end' % (t, r.choice([0, 3, 40]), t, t, t, t),
                'if i %% %d == 0 then for j = #%s, %d, -1 do %s[j] = nil end end' % (r.choice([20, 50]), t, r.randint(1, 9), t), 'h = mix(h, #%s)' % t, 'if %s[#%s] then %s[#%s] = i end' % (t, t, t, t), '%s.x = %s' % (t, r.choice(['i', 'nil']))]))
    print('local function run%d(a, b, c, n) local f, h, na, nb, nc = show, 0, 5, 9, 30' % f)
    print(' for i = 1, n do ' + ' '.join('do %s end' % s for s in body) + ' end')
    print(' return show(h), border(a), border(b), border(c)%s end' % ('' if holes else ', #a, #b, #c'))
    print('for r = 1, 4 do local a, b, c = {}, {1, 2, 3}, {x = 1} if r == 3 then b = a end for i = 1, r * 10 do c[i] = i end print(pcall(run%d, a, b, c, r == 4 and 700 or 150)) print(sum(a)) print(sum(b)) print(sum(c)) end' % f)
