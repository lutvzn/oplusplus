#!/usr/bin/env python3
"""Random loops through functions with `...`: how many arguments they get and pass on, where those go, and what
interrupts them: errors, other types, tail calls, coroutines, closures and garbage collections."""
import random, sys

r = random.Random(int(sys.argv[1]))
LITERALS = ["1", "2", "3", "0", "-4", "1.5", "nil", "true", "'s'", "'7'", "i", "i", "i % 3", "i * 2", "acc", "{i}"]
funcs = []  # names of those that can be called so far, so that nothing calls itself


def args(inside, names, lo=0, hi=5):
    """An argument list; `inside` a vararg function it may end in `...`."""
    out = [r.choice(names if names and r.random() < 0.5 else LITERALS) for _ in range(r.randint(lo, hi))]
    if inside and r.random() < 0.6: out.append(r.choice(["...", "...", "...", "(...)", "select(2, ...)", "unpack({...}, 1, 2)"]))
    elif funcs and r.random() < 0.15: out.append(f"{r.choice(funcs)}({', '.join(r.choice(LITERALS) for _ in range(r.randint(0, 3)))})")
    if r.random() < 0.25: out.append("unpack(L)")
    return ", ".join(out)


def statement(names, vararg):
    k = r.random()
    # A list that `unpack` reads, which grows and shrinks but has no holes.
    if r.random() < 0.08: return f"if i % {r.choice([3, 7, 41])} == 0 then L[#L + 1] = {r.choice(['i', '2.5', repr('x')])} end if #L > {r.randint(2, 6)} then L = {{ i }} end"
    if r.random() < 0.05: return f"if i % {r.choice([5, 11, 37])} == 0 then L[#L] = nil end"
    if r.random() < 0.06: return f"local w1, w2, w3 = unpack(L) acc = acc + num(w1) + num(w3)"
    if k < 0.2 and vararg:
        new = [f"v{r.randint(1, 6)}" for _ in range(r.randint(1, 4))]
        names += new
        return f"local {', '.join(new)} = {r.choice(['...', '...', 'i, ...', '(...)', 'select(2, ...)'])}"
    if k < 0.35 and vararg: return "acc = acc + select('#', ...)"
    if k < 0.45 and vararg: return f"local t = {{ {r.choice(['...', 'i, ...', '..., i'])} }} acc = acc + num(t[{r.randint(1, 3)}])"
    if k < 0.52 and vararg: return f"for k = 1, select('#', ...) do acc = acc + num((select(k, ...))) end"
    if k < 0.75 and funcs:
        f = r.choice(funcs)
        new = [f"v{r.randint(1, 6)}" for _ in range(r.randint(1, 3))]
        call = f"{f}({args(vararg, names)})" if r.random() < 0.85 else f"pcall({f}{', ' if (a := args(vararg, names)) else ''}{a})"
        s = f"local {', '.join(new)} = {call}"
        names += new
        return s
    if k < 0.8 and names: n = r.choice(names); return f"local f = function() {n} = i return {n} end acc = acc + num(f())"
    if k < 0.84: return f"if i % {r.choice([37, 50, 90])} == 0 then collectgarbage() end"
    if k < 0.88: return f"if i == {r.randint(60, 180)} then error('stop') end"
    if k < 0.92 and names: return f"{r.choice(names)} = {r.choice(LITERALS)}"
    return f"acc = acc + num({r.choice(names + ['i'])})"


def function(n):
    params = [f"p{k}" for k in range(r.randint(0, 3))]
    vararg = r.random() < 0.85
    names = list(params)
    body = [statement(names, vararg) for _ in range(r.randint(0, 4))]
    if r.random() < 0.3: body.append(f"if i % {r.randint(2, 40)} == 0 then return {args(vararg, names, 0, 2)} end")
    f = r.choice(funcs) if funcs else None
    body.append("return " + (f"{f}({args(vararg, names)})" if f and r.random() < 0.4 else args(vararg, names, 0, 3)))
    print(f"local function g{n}({', '.join(params + ['...'] * vararg)})")
    for s in body: print("  " + s)
    print("end")
    funcs.append(f"g{n}")


print("local i, acc = 0, 0 local unpack = table.unpack or unpack local L = { 1, 2 }")
print("local function num(x) if type(x) == 'number' and x == x and x > -1e6 and x < 1e6 then return x elseif x then return 1 end return 0 end")
print("local function show(...) local t = {} for k = 1, select('#', ...) do local x = select(k, ...) t[k] = type(x) == 'table' and 'T' or type(x) == 'number' and ('%.6g'):format(x) or tostring(x) end return table.concat(t, ' ') end")
for n in range(r.randint(2, 6)): function(n)
top = funcs[-1]
print(f"for round = 1, {r.randint(120, 260)} do i = round acc = acc % 100003")
for _ in range(r.randint(1, 3)):
    f = r.choice(funcs + [top])
    k = r.random()
    if k < 0.45: print(f"  local a, b, c = {f}({args(False, [])}) acc = acc + num(a) + num(b) + num(c)")
    elif k < 0.75: print(f"  local ok, a, b = pcall({f}{', ' if (a := args(False, [])) else ''}{a}) acc = acc + (ok and num(a) + num(b) or 7)")
    elif k < 0.9: print(f"  if i % {r.randint(20, 60)} == 0 then print(i, show(pcall({f}{', ' if (a := args(False, [])) else ''}{a}))) end")
    else: print(f"  local w = coroutine.wrap(function(...) coroutine.yield(...) return {f}(...) end) w(i, 2) acc = acc + select('#', pcall(w))")
print("end")
print("print(('%.6g'):format(acc))")
