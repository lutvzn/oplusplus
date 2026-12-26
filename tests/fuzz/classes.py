#!/usr/bin/env python3
"""Random class hierarchies: `__index` tables and functions one after the other, `rawget`, methods that call each other,
objects made in the loop, and fields, metatables and functions that change late."""
import random, sys

r = random.Random(int(sys.argv[1]))
KEYS = ["a", "b", "c", "d"]
METHODS = ["m1", "m2", "m3"]
n = r.randint(2, 5)


def key(): return r.choice(KEYS)
def number(): return r.choice(["1", "2", "0.5", "7", "-3", "i", "i % 5"])


def link(k):
    """How class k finds what it does not have itself."""
    up = f"C[{k - 1}]"
    return r.choice([
        up, up, f"function(t, k) return {up}[k] end",
        f"function(t, k) local v = rawget(D[{k}], k) if v == nil then return {up}[k] end return v end",
        f"function(t, k) asked = asked + #k return {up}[k], 1 end",
        f"function(...) local t, k = ... return {up}[k] end",
        f"function(t, k) if k == '{key()}' then return {r.choice(['nil', '4', 'false', 'i'])} end return {up}[k] end"])


def value(me="self"):
    k = r.random()
    if k < .5: return f"num({me}.{key()})"
    if k < .65: return f"num(rawget({me}, '{key()}'))"
    if k < .75: return f"num(rawget({me}, K[i % 4 + 1]))"
    if k < .85: return f"num({me}[K[i % {r.randint(1, 4)} + 1]])"
    return number()


def body(level):
    s = []
    for _ in range(r.randint(0, 2)):
        s.append(r.choice([f"self.{key()} = {value()}", f"x = {value()} + num(x)", f"if x == {number()} then return {value()} end"]))
    # Only a method with a larger number, so that it ends.
    more = METHODS[level + 1:]
    s.append("return " + (f"num(self:{r.choice(more)}({value()})) + {value()}" if more and r.random() < .6 else f"{value()} + {value()}"))
    return " ".join(s)


print("local C, D, asked, i, K = {}, {}, 0, 0, { 'a', 'b', 'c', 'd' }")
print("local function num(x) if type(x) == 'number' then return x % 65536 elseif x then return 1 end return 0 end")
for k in range(1, n + 1):
    print(f"C[{k}] = {{}} D[{k}] = {{ {', '.join(f'{x} = {r.randint(1, 9)}' for x in KEYS if r.random() < .3)} }}")
    for m in METHODS:
        if k == 1 or r.random() < .3: print(f"C[{k}].{m} = function(self, x) {body(METHODS.index(m))} end")
    for x in KEYS:
        if r.random() < .3: print(f"C[{k}].{x} = {r.randint(1, 9)}")
    if k > 1: print(f"setmetatable(C[{k}], {{ __index = {link(k)} }})")
objects = r.randint(1, 3)
for o in range(objects):
    k = r.randint(1, n)
    print(f"local M{o} = {{ __index = {r.choice([f'C[{k}]', f'C[{k}]', f'function(t, k) return C[{k}][k] end'])} }}")
    print(f"local o{o} = setmetatable({{ a = 1, b = 2 }}, M{o})")
    # A constructor that is a table with `__call`, called in tail position.
    print(f"local New{o} = setmetatable({{}}, {{ __call = function(_, v, ...) return setmetatable({{ a = v, b = select('#', ...) }}, M{o}) end }})")
    print(f"local function make{o}(v) if v % 3 == 0 then return New{o}(v, v, v) end return New{o}(v) end")
print(f"local sum = 0 for round = 1, {r.randint(150, 400)} do i = round")
for _ in range(r.randint(1, 4)):
    o = r.randrange(objects)
    k = r.random()
    if k < .15: print(f"  do local new = make{o}(i) sum = (sum + num(new:{r.choice(METHODS)}(i)) + num(new.b)) % 1e9 end")
    elif k < .5: print(f"  sum = (sum + num(o{o}:{r.choice(METHODS)}({number()}))) % 1e9")
    elif k < .7: print(f"  sum = sum + {value(f'o{o}')}")
    elif k < .85: print(f"  do local new = setmetatable({{ {key()} = {number()} }}, M{o}) sum = (sum + num(new:{r.choice(METHODS)}(i))) % 1e9 end")
    else: print(f"  do local ok, v = pcall(o{o}.{r.choice(METHODS)}, o{o}, i) sum = sum + (ok and num(v) or 1) end")
# Stores under a metatable: keys that are new to a larger object, and nil where there may be nothing.
for _ in range(r.randint(0, 3)):
    o, x = r.randrange(objects), r.choice(["x", "y", "z", key()])
    print(r.choice([
        f"  o{o}.{x} = {r.choice(['nil', 'i', 'i % 3'])} sum = sum + num(o{o}.{x})",
        f"  do local new = setmetatable({{ p = 1, q = 2, r = 3, s = 4, t = 5, u = 6, v = 7, w = 8 }}, M{o}) new.{x} = nil new.{x} = i % 5 new.n = i sum = sum + num(rawget(new, '{x}')) + num(new.n) end",
        f"  o{o}['n' .. i % 24] = {r.choice(['i', 'nil', 'i % 2 == 0 or nil'])} sum = sum + num(rawget(o{o}, 'n' .. i % 7))"]))
for _ in range(r.randint(0, 4)):
    k, o = r.randint(1, n), r.randrange(objects)
    print(f"  if i == {r.randint(60, 380)} then " + r.choice([
        f"C[{k}].{key()} = {r.choice(['nil', '11', 'false', '0.25'])}", f"C[{k}].{r.choice(METHODS)} = function(self, x) return {value()} end",
        f"setmetatable(C[{max(k, 2)}], {{ __index = {link(max(k, 2))} }})", f"o{o}.{key()} = {r.choice(['nil', '3', '1.5'])}",
        f"M{o}.__index = C[{k}]", f"M{o}.__newindex = function(t, k, v) asked = asked + 1 rawset(t, k, v) end", f"M{o}.__newindex = {r.choice(['nil', '{}'])}", f"D[{k}].{key()} = {r.choice(['nil', '12'])}", "collectgarbage()",
        f"getmetatable(New{o}).__call = function(_, v) return setmetatable({{ a = v + 1 }}, M{o}) end"]) + " end")
print("end print(('%.10g'):format(sum), asked)")
