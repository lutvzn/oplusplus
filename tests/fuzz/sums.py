# Random loops with sums that grow, bit operations on them, text used as numbers and functions that call themselves.
import random, sys
R = random.Random(int(sys.argv[1]))
V = ['a', 'b', 'c', 'd']
def num():
    return R.choice([str(R.randint(-9, 99)), str(R.randint(1, 2**33)), '2 ^ %d' % R.randint(20, 47), 'i', 'i', 't[i % 16 + 1]', 's[i % 7 + 1]', '"%d"' % R.randint(-50, 5000), '"%.2f"' % R.uniform(-9, 9)])
def low(x): return '(%s) %% 2 ^ 48' % x
def ex(d=0):
    k = R.randint(0, 11 if d < 3 else 1)
    if k == 0: return num()
    if k == 1: return R.choice(V)
    if k < 6: return '(%s %s %s)' % (ex(d + 1), R.choice('++-'), ex(d + 1))
    if k == 6: return '(%s * %s)' % (R.choice(V), R.choice(['2', '3', '0.5', '7', '"2"', '65536', '-1']))
    if k == 7: return '(%s %% %d)' % (ex(d + 1), R.choice([7, 256, 1000003, 2**31, 2**45]))
    if k == 8: return 'rec(%d, %s)' % (R.randint(1, 5), R.choice(V))
    f = R.choice(['band', 'bor', 'bxor', 'bxor', 'lshift', 'rshift', 'arshift', 'rol', 'tobit', 'bnot'])
    if f in ('tobit', 'bnot'): return '%s(%s)' % (f, low(ex(d + 1)))
    if 'shift' in f or f == 'rol': return '%s(%s, %d)' % (f, low(ex(d + 1)), R.randint(0, 31))
    return '%s(%s, %s)' % (f, low(ex(d + 1)), low(ex(d + 1)))
def st(ind, d=0):
    k = R.randint(0, 9)
    v = R.choice(V)
    if k < 5 or d > 1: return ind + '%s = %s\n' % (v, ex())
    if k == 5: return ind + 't[i %% 16 + 1] = %s\n' % ex(1)
    if k == 6: return ind + 'if %s %s %s then\n' % (R.choice(V), R.choice(['<', '>', '~=']), num().replace('"', '').replace('s[', 't[')) + st(ind + '  ', d + 1) + ind + 'else\n' + st(ind + '  ', d + 1) + ind + 'end\n'
    if k == 7: return ind + "if %s > 2 ^ %d or %s < -2 ^ %d then %s = %s %% %d end\n" % (v, R.randint(40, 52), v, R.randint(40, 52), v, v, R.randint(3, 10**9))
    if k == 8: return ind + 'for j = 1, %d do\n' % R.randint(1, 9) + st(ind + '  ', d + 1) + ind + 'end\n'
    return ind + '%s = %s + %s\n' % (v, v, ex(1))
print('local bit = require "bit"\nlocal band, bor, bxor, bnot, tobit, lshift, rshift, arshift, rol = bit.band, bit.bor, bit.bxor, bit.bnot, bit.tobit, bit.lshift, bit.rshift, bit.arshift, bit.rol')
print('local function rec(n, x) if n == 0 then return x end if n % 2 == 0 then return rec(n - 1, x) end return (rec(n - 1, x)) + n end')
print('local function show(x) return string.format("%.14g", x) end')
for f in range(3):
    print('local function f%d(n, a, b, c, d)\n  local t, s = {}, { "1", "22", " 3 ", "-4", "5.5", "0x10", "7e2" }\n  for i = 1, 16 do t[i] = i * %d end\n  for i = 1, n do' % (f, R.choice([1, 3, 2**30, 2**44])))
    for _ in range(R.randint(2, 6)): sys.stdout.write(st('    '))
    print('    for _, v in ipairs { "a" } do end' if R.random() < .1 else '    if a ~= a or a > 1e15 or a < -1e15 then a = i end\n    if b ~= b or b > 1e15 or b < -1e15 then b = 1 end\n    if c ~= c or c > 1e15 or c < -1e15 then c = 2 end\n    if d ~= d or d > 1e15 or d < -1e15 then d = i end')
    print('  end\n  for i = 1, 16 do t[i] = show(t[i]) end\n  print(show(a), show(b), show(c), show(d), table.concat(t, " "))\nend')
for f in range(3):
    for n, x in ((200, 1), (300, '2 ^ 45'), (900, -7)): print('print(pcall(f%d, %d, %s, 2, 3, %s))' % (f, n, x, R.choice(['4', '2 ^ 46 - 9', '0.5'])))
