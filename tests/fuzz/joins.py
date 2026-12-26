#!/usr/bin/env python3
"""Random loops that join strings and numbers, with parts of strings, `tostring`, `%q` and `string.rep`, and collections in between."""
import random, sys
r = random.Random(int(sys.argv[1]))
def num():
    return r.choice(['i', '-i', 'i % 7', 'i * 1000003', 'i / 4', '(i % 50) / 10', 'i + 0.5', '2 ^ (i % 60)', 'n', '#s', '1e14 - i', '1e14 + i', 'i / 3'])
def val(d=0):
    k = r.randrange(12)
    if k < 3: return '(' + num() + ')'
    if k == 3: return r.choice(['"a"', '""', '"long constant text"', '"\\0"'])
    if k == 4: return 's'
    # Sometimes in a function, which is compiled on its own.
    if k == 5: return r.choice(['s:sub(%d, %s)', 'cut(s, %d, %s)', 'cut(s .. s, %d, %s + 9)']) % (r.randint(1, 3), r.choice(['-1', '-2', '4', 'i % 5 + 1']))
    if k == 9: return 'tail(s, %s)' % r.choice(['1', '-7', 'i % 9 + 1', 'i % 70 + 1'])
    # Quoted, in place and in a function, with characters that need it.
    if k == 10: return r.choice(['quote(s, %s)', '(("<%%q|%%s>"):format(s, %s))', '(("%%q"):format(s .. %s))']) % r.choice(['i', 'i % 3', '"a\\"b"', '"c\\\\\\n"', '"\\r\\t\\127\\200"'])
    if k == 11: return r.choice(['"q\\"\\\\"', '"two\\nlines"'])
    if k == 6: return 'tostring(%s)' % num()
    if k == 7: return '(%s):rep(i %% %d%s)' % (r.choice(['"x"', '"ab"', 's:sub(1, 2)']), r.randint(1, 9), r.choice(['', ' - 2']))
    return '(' + val(d + 1) + ' .. ' + val(d + 1) + ')' if d < 3 else '"z"'
print('local function cut(s, i, j) local t = s:sub(i, j) return t end\nlocal function tail(s, i) local t = s:sub(i) return t end\nlocal function quote(s, x) local t = ("%q %s"):format(s, x) return t end')
print('local s, n, h, seen = "seed", 0, 0, {}\nlocal function add(x) for k = 1, #x, 3 do h = (h * 31 + x:byte(k)) % 1000003 end end')
for f in range(r.randint(1, 3)):
    print('for i = 1, %d do' % r.choice([80, 200, 600]))
    for _ in range(r.randint(1, 5)):
        e = ' .. '.join(val() for _ in range(r.randint(2, 9)))
        print(r.choice(['  s = @', '  add(@)', '  local t = @ n = n + #t', '  local t = @ seen[t] = (seen[t] or 0) + 1', '  if i %% %d == 0 then s = @ end' % r.randint(2, 40), '  if i > 90 then add(@) end']).replace('@', e))
    print('  if #s > 60 then s = s:sub(1, 9) end')
    if r.random() < .3: print('  if i %% 64 == 0 then collectgarbage(%s) end' % r.choice(['', '"step"']))
    print('end')
print('local c = 0 for k, v in pairs(seen) do c = c + #k * v end print(s, n, h, c)')
