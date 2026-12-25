---
title: The loop compiler
description: How hot loops become machine code in detail, the rules for changing that code, and the mistakes behind them.
sidebar: { order: 4 }
---

[From source to machine code](/docs/internals/compiler/) has the overview. This page is for changing `lua/trace.blood`, which records loops, and `lua/tcode.blood`, which makes machine code from the recording. The design follows LuaJIT's.

## The life of a loop

1. **Recording.** While the interpreter runs one round, O++ notes each step, with the types it saw. Calls are followed into the function.
2. **The second round.** The recording is repeated once with the results of the first. Whatever comes out the same is done before the loop. The rest is the loop.
3. **Machine code.** Values get registers, and each check gets a way out. A *snapshot* says where every value has to go if the loop is left there.
4. **Side paths.** A way out that is taken often is recorded too and joined on. It starts with its values still in registers.
5. **Starting over.** If a guess about the loop itself turns out wrong, the loop is recorded again without it.

If the loop is left inside a function that it called, the machine code builds that function's call itself and goes on in the function's own compiled code.

## Size checks

In Lua 5.1 and LuaJIT mode, whole numbers are exact up to 2^53 and become decimals beyond. Checking every sum for that is slow, so most checks are left out:

- **Known limits:** O++ tracks the largest value each number can have. A byte is at most 255, the result of a bit operation has 32 bits, and a whole number from an 8-byte list is below 2^46. A sum that can't reach 2^53 needs no check.
- **Tighter checks:** where a sum does need one, it is checked against 2^46. The sums that build on it then mostly need none.
- **Running totals** are looked at once every few rounds.

If a number does grow larger, the loop is made again with all checks. Lua 5.5 mode has none of this, since its whole numbers just wrap around at 64 bits.

## Rules

Each of these comes from a bug.

- **What is moved out of a loop must hold in every round.** Test it with two variables that swap their values, `a, b = b, a`.
- **`nan` is not equal to itself.** Comparing a value with itself may only be skipped if it is no decimal.
- **A side path can't be made again from its start,** because it begins with values in registers. It gets another side path instead.
- **Remaking a loop can clear all recordings** when the room for machine code is full. Nothing may use an old recording afterwards.
- **Don't trust what a recording remembers** about functions or objects when leaving a loop. They may be gone by then. Read them from the stack.
- **Text and functions that machine code refers to** must be marked for the garbage collector.
- **`for` and `while` loops differ:** the first keeps its step in a variable, the second often has a constant. Test both.

## Testing a change

`tests/loops.lua` has the cases for all modes and `tests/loops51.lua` those for the old ones. These generators in `tests/fuzz` write random programs for loops:

| Generator | What it mixes |
|---|---|
| `loops.py`, `walks.py` | loops in general; lists and text, up to and past their ends |
| `inline.py`, `methods.py` | calls that become part of a loop |
| `changes.py`, `mixed.py`, `made.py` | values that change type; whole numbers and decimals; functions made in loops |
| `big.py`, `sums.py` | numbers around the limits; growing sums, bit operations and text used as numbers |
