# Tight loops over lists and strings of many lengths, up to and past their ends, that also change places on the way.
import random, sys
R = random.Random(int(sys.argv[1])); c = R.choice
print("""local L, T = {}, {}
for k = 1, 12 do local n = 4 << (k % 6) local t = {} for i = 1, n do t[i] = k % 3 == 0 and i * 0.5 or i * k end L[k] = t T[k] = ('abcdefgh'):rep(n // 4):sub(1, n - k % 2) end
L[13], T[13] = {}, ''""")
def at(): return c(["i", "i", "i", "i + 1", "i - 1", "i + 2", "j", "i * 2", "n - i"])
def get():
    return c([f"({c('ab')}[{at()}] or {R.randint(0, 9)})", f"({c('st')}:byte({c(['i', 'i', 'i + 1', 'i - 1', 'j'])}) or {R.randint(0, 9)})", "i", "z"])
def stmt():
    k = R.random()
    if k < .5: return f"x = (x {c('+-*')} {get()} {c('+-')} {get()}) % 100003"
    if k < .6: return f"if {get()} == {R.randint(1, 120)} then x = x + 1 end"
    if k < .7: return "a, b = b, a"
    if k < .8: return "s, t = t, s"
    if k < .86: return c(["a = b", "s = t", f"if i == {R.randint(20, 90)} then a = L[{R.randint(1, 13)}] end", f"if i == {R.randint(20, 90)} then s = T[{R.randint(1, 13)}] end"])
    if k < .92: return f"local v = {c('ab')}[i] if v then {c('ab')}[i] = v {c(['+ 1', '* 0.5', '// 1'])} end"
    return "j = j + d"
for f in range(4):
    print(f"local function f{f}(a, b, s, t, p, n, d) local x, z, j = 0, 1, 1 for i = p, n, {c(['d', 'd', '1', '2', '-1'])} do")
    for _ in range(R.randint(1, 4)): print(" " + stmt())
    print("end return x, j end")
    # First where everything fits, then anywhere.
    a, b = R.randint(1, 13), R.randint(1, 13)
    print(f"for r = 1, 4 do f{f}(L[5], L[5], T[5], T[5], 1, 120, 1) end")
    for _ in range(12):
        lo, hi, d = c([(1, R.randint(0, 200), 1), (1, R.randint(0, 200), R.randint(1, 4)), (R.randint(0, 200), 1, -1), (R.randint(0, 130), R.randint(-5, 3), -R.randint(1, 3)), (R.randint(-3, 9), 129, 1)])
        print(f"print(pcall(f{f}, L[{R.randint(1, 13)}], L[{R.randint(1, 13)}], T[{R.randint(1, 13)}], T[{R.randint(1, 13)}], {lo}, {hi}, {d}))")
