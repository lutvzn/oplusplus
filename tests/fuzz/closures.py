"""A random program whose functions make closures on each call and call them in loops: python3 closures.py SEED"""
import random, sys
R = random.Random(int(sys.argv[1]))
pick, chance = R.choice, lambda p: R.random() < p
# Upvalues: of the main chunk (assigned or not), of the function with the loop (assigned or not, a number or a function).
out = ['local g, h = %d, %d' % (R.randint(1, 9), R.randint(1, 9)), 'local function twice(x) return x * 2 end', 'local function inc(x) return x + 1 end']
p = out.append
def expr(names, d=0):
    c = [lambda: str(R.randint(-9, 9)), lambda: pick(names), lambda: pick(names)]
    if d < 2: c += [lambda: '(%s %s %s)' % (expr(names, d + 1), pick('+-*'), expr(names, d + 1)), lambda: '%s(%s)' % (pick(['twice', 'inc', 'f']), expr(names, d + 1))]
    return pick(c)()
count = R.randint(1, 3)
for n in range(count):
    p('local function run%d(k, n)' % n)
    p('  local f = %s' % pick(['k % 3 == 0 and twice or inc', 'inc', 'function(x) return x + k end']))
    p('  local fixed, s, t = k %% %d, 0, {}' % R.randint(2, 7))
    if chance(.5): p('  local j = k')
    else: p('  local j = %d' % R.randint(0, 5))
    names = ['g', 'h', 'fixed', 's', 'j', 'x']
    body = []
    for _ in range(R.randint(1, 3)):
        kind = R.randrange(4)
        if kind == 0: body.append('s = (s + %s) %% 100003' % expr(names))
        elif kind == 1: body.append('j = (%s) %% 1009' % expr(names))
        elif kind == 2: body.append('if %s %s %s then s = s + 1 else j = j + 1 end' % (expr(names), pick(['<', '==', '>']), expr(names)))
        else: body.append('t[#t + 1] = %s' % expr(names))
    p('  local function step(x) %s return (s + j) %% 1000 end' % ' '.join(body))
    if chance(.5): p('  local function outer(x) return step(x) + %s end' % pick(['fixed', '1', 'j % 3'])); call = 'outer'
    else: call = 'step'
    p('  local sum = 0')
    if chance(.5): p('  for i = 1, n do sum = (sum + %s(i)) %% 100003 end' % call)
    else: p('  local i = 0 while i < n do i = i + 1 sum = (sum + %s(i)) %% 100003 end' % call)
    p('  return sum, s, j, #t')
    p('end')
p('local out = {}')
p('for k = 1, %d do' % R.randint(3, 90))
if chance(.3): p('  if k == %d then g = g + 1 end' % R.randint(2, 40))
p('  local run = %s' % ('({ %s })[k %% %d + 1]' % (', '.join('run%d' % n for n in range(count)), count) if count > 1 and chance(.5) else 'run0'))
p('  local a, b, c, d = run(k, %s)' % pick(['100', '40 + k % 5 * 30', '70', 'k * 3']))
p('  out[#out + 1] = a + b * 3 + c * 7 + d')
p('end')
p('print(table.concat(out, " "))')
print('\n'.join(out))
