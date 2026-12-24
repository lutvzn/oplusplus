"""Random programs whose numbers get big, become -0 or go back: python3 big.py SEED. For Lua 5.1 and LuaJIT mode, where
all numbers are floats."""
import random, sys
r = random.Random(int(sys.argv[1]))
names = ["a", "b", "c", "d"]
consts = ["0", "1", "2", "3", "-1", "-3", "7", "33", "1000", "65537", "1000003", "94906267", "4503599627370496", "70368744177663", "70368744177664", "-70368744177664", "9007199254740991", "9007199254740992", "-9007199254740991", "9007199254740993", "0.5", "1e15", "0xffffffff", "0x1fffffffffffff"]
def atom(): return r.choice(names + ["i", "i"] + [r.choice(consts)])
def expr(d=0):
    k = r.random()
    if d > 2 or k < .3: return atom()
    if k < .85: return "(%s %s %s)" % (expr(d + 1), r.choice("++--***"), expr(d + 1))
    if k < .92: return "mod(%s, %s)" % (expr(d + 1), r.choice(["7", "1000003", "2147483648", "9007199254740881"]))
    if k < .96: return "-(%s)" % expr(d + 1)
    return "(%s(%s) + 0)" % (r.choice(["math.floor", "math.abs"]), expr(d + 1))
def limit(n): return "if %s ~= %s or %s > 1e100 or %s < -1e100 then %s = %s end" % (n, n, n, n, n, r.choice(consts))
print('local function show(...) local t = { ... } for i = 1, #t do t[i] = string.format("%.17g", t[i]) end print(unpack(t)) end')
# Integers from 2^52 on have an exact rest in O++, which floats need not have; and floor(-0) is 0 there.
print('local function mod(x, n) if x > -9.1e15 and x < 9.1e15 and (x > 4e15 or x < -4e15) then return x end return x % n end')
for f in range(r.randint(2, 4)):
    print("local function f%d(n, a, b, c, d)" % f)
    print("  local t = { 1, 2, 3 }")
    print("  for i = %s, n%s do" % (r.choice(["1", "0", "-20"]), r.choice(["", "", ", 3"])))
    for _ in range(r.randint(2, 5)):
        k = r.random(); n = r.choice(names)
        # Sums that go round, of small numbers, of what a list has and of each other.
        if r.random() < .3: print("    %s = %s %s %s %s" % (n, n, r.choice("++-"), r.choice(names + ["i", "i % 7", "1", "3", "t[1]", "t[i % 3 + 1]", "65537", "(i + 1)"]), r.choice(["", "", limit(n)])))
        elif k < .6: print("    %s = %s %s" % (n, expr(), limit(n)))
        elif k < .75: print("    if %s %s %s then %s = %s %s end" % (atom(), r.choice(["<", "<=", "==", "~="]), atom(), n, expr(), limit(n)))
        elif k < .9: print("    t[%d] = %s %s = t[%d] %s" % (r.randint(1, 3), expr(), n, r.randint(1, 3), limit(n)))
        else: print("    if i %% 37 == 0 then show(%s, 1 / (%s)) end" % (atom(), atom()))
    print("  end\n  show(a, b, c, d, t[1], t[2], t[3]) return a\nend")
    for _ in range(2):
        print("f%d(%s, %s)" % (f, r.choice(["150", "300"]), ", ".join(r.choice(consts) for _ in names)))
