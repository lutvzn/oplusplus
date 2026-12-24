---
title: 8-byte lists
description: Why a value in a list takes 8 bytes, how that works with 64-bit whole numbers, and what it costs.
sidebar: { order: 2 }
---

Lists had [16 bytes for each value](/docs/internals/memory/#values-in-lists) in normal mode up to release 0.3, and 8 in Lua 5.1 mode. The source code after it uses 8 in all modes, and in Lua 5.1 mode, large whole numbers in lists no longer become floats.

## How it works

- **One list slot is 8 bytes.** Decimals are stored as they are. Everything else hides in number patterns that no decimal uses: a type, and 47 bits for the content.
- **Whole numbers between -2^46 and 2^46 fit.** They are stored with a fixed offset, so packing is one addition and unpacking another.
- **A larger whole number changes all lists.** The first time one goes into a list, O++ converts every list to 16 bytes, drops its machine code and carries on. Results stay exact.
- **Two slots share a cell of 16 bytes.** A bit in the table says whether the second half of the last cell is in use. Without it, `#` gives other answers for lists with gaps.

## What it brings

Compared with the source code just before, on builds without profile data. Most of the 24 benchmarks stay within 3%; these change most:

| Benchmark | Speed | Peak memory |
|---|---|---|
| `sieve` | 27% faster | 75 MB instead of 113 |
| `trees` | 10% faster | 43 MB instead of 50 |
| `matmul` | 4% faster | about the same |
| `insert` | 2% faster | 15 MB instead of 25 |
| `pairs` | 4% slower | about the same |
| `vararg`, `gc` | 5% slower | about the same |

Over all benchmarks it is about 1% faster, and the peak memory is 1.03 times that of standard Lua instead of 1.09.

## What it costs

- Reading and writing a list has to convert between 8 and 16 bytes, since values outside lists keep 16.
- Changing over takes a moment: about 60 ms with a million small lists. Programs that keep 64-bit hashes in lists would see that once.

- A pointer from a module written in C has room for 47 bits, enough for every address of a program. Anything wider changes all lists too.

## Mistakes it uncovered

In release 0.3, Lua 5.1 mode damages most pointers (light userdata) that a module written in C puts into a list. It can also give a wrong length for a list with gaps:

```lua
local t = {}
t[3] = "c"
table.insert(t, "x")
print(#t)  --> 1 in Lua 5.1, 3 in O++ with --lua51
```

The next `table.insert` then puts its value in the wrong place. Normal mode is right in both cases, and the source code after 0.3 is right in all modes.
