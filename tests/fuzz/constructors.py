"""Random table constructors with keys that come up twice, for all modes: python3 constructors.py SEED"""
import random, sys
R = random.Random(int(sys.argv[1]))
pick = R.choice
print('local x, y, z = "x", "y", "z" local function f(...) return ... end local n = 0')
print('local function show(t) n = n + 1 local r = {} for i = -1, 9 do r[#r + 1] = tostring(t[i]) end for _, k in ipairs { "a", "b", 1.5, true, false } do r[#r + 1] = tostring(t[k]) end print(n, table.concat(r, " ")) end')
const = lambda: pick(['1', '2', '3.5', '"s"', 'true', 'false', 'nil', '-4', '"t"'])
loose = lambda: pick(['x', 'y', 'f(z)', 'x .. y', '(x)', 'n * 0', 'not x', 'x and y', 'f(nil)'])
key = lambda: pick(['[1]', '[2]', '[3]', '[4]', '[7]', '[1.0]', '[2.0]', '[1.5]', 'a', 'b', '["a"]', '[true]', '[false]', '[0]', '[-1]'])
for _ in range(60):
    c = []
    for _ in range(R.randint(0, pick([4, 9, 70]))):
        v = const() if R.random() < .6 else loose()
        c.append(f'{key()} = {v}' if R.random() < .5 else v)
    if R.random() < .3: c.append(pick(['f(x, 2, y)', 'f()', '(f(1, 2))']))
    print('show {', ', '.join(c), '}')
