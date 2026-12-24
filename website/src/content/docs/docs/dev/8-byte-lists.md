---
title: 8-byte lists
description: A prototype that halves the size of lists in Lua 5.5 mode, how it works and what it costs.
sidebar: { order: 2 }
---

:::caution[Not in O++ yet]
This describes a prototype from December 2026. It is not in the source code or in any release.
:::

O++ uses [16 bytes for each value in a list](/docs/internals/memory/#values-in-lists), and 8 in Lua 5.1 mode. The prototype uses 8 bytes in normal mode too.

## How it works

- **One list slot is 8 bytes.** Decimals are stored as they are. Everything else hides in number patterns that no decimal uses: a type, and 47 bits for the content.
- **Whole numbers between -2^46 and 2^46 fit.** They are stored with a fixed offset, so packing is one addition and unpacking another.
- **A larger whole number changes all lists.** The first time one goes into a list, O++ converts every list to 16 bytes, drops its machine code and carries on. Results stay exact.
- **Two slots share a cell of 16 bytes.** A bit in the table says whether the second half of the last cell is in use. Without it, `#` gives other answers for lists with gaps.

## What it brings

Compared with the source code after release 0.3, on builds without profile data. Most of the 24 benchmarks stay within 3%; these change most:

| Benchmark | Speed | Peak memory |
|---|---|---|
| `sieve` | 27% faster | 75 MB instead of 113 |
| `trees` | 10% faster | 43 MB instead of 50 |
| `matmul` | 4% faster | about the same |
| `insert` | 2% faster | 15 MB instead of 25 |
| `pairs` | 4% slower | about the same |
| `vararg` | 4% slower | about the same |

Over all benchmarks it is about 1% faster, and the peak memory is 1.03 times that of standard Lua instead of 1.09.

## What it costs

- Reading and writing a list has to convert between 8 and 16 bytes, since values outside lists keep 16.
- Changing over takes a moment: about 60 ms with a million small lists. Programs that keep 64-bit hashes in lists would see that once.

## Still open

- Speed on the build with profile data, and the playground.
- Random programs in Lua 5.1 mode.
- Unusual decimals (NaNs) and large pointers that come from modules written in C.

## A mistake it uncovered

In release 0.3, Lua 5.1 mode can give a wrong length for a list with gaps:

```lua
local t = {}
t[3] = "c"
table.insert(t, "x")
print(#t)  --> 1 in Lua 5.1, 3 in O++ with --lua51
```

The next `table.insert` then puts its value in the wrong place. Normal mode is right. The prototype fixes it, and it needs its own fix if the prototype is dropped.
