---
title: Memory
description: How O++ stores values and cleans up what a program no longer needs.
sidebar: { order: 3 }
---

## Values in lists

A Lua value is its content plus its type. Outside lists, O++ uses 16 bytes for each value: 8 for the content, and 8 for the type and the space around it.

In a list, a value takes only 8 bytes. As in LuaJIT, the type hides in number patterns that no decimal uses. Lua 5.5 also has whole numbers of 64 bits, which leave no room for a type. The first time one beyond 2^46 goes into a list, O++ gives all lists 16 bytes for each value and carries on. [More about 8-byte lists](/docs/dev/8-byte-lists/).

Up to release 0.3, only [Lua 5.1 mode](/docs/guides/lua-51/) had 8-byte lists, and such large numbers in lists could become floats there.

## Cleaning up

O++ finds unused objects by following everything the program can still reach. It does this in small steps between the program's own work, so that the program doesn't stop for long.

The longest pause, with this many objects in use:

| Objects | O++ | Standard Lua | LuaJIT |
|---|---|---|---|
| 100,000 | 0.2 ms | 5.5 ms | 0.8 ms |
| 1 million | 0.3 ms | 36 ms | 9.3 ms |
| 3 million | 0.5 ms | 87 ms | 28 ms |

These were measured with release 0.1.1 on an Intel Core i7-13620H. Weak tables, finalizers and long texts are still handled in one go, and can take longer.

The price is memory: while a round of cleaning up is going on, the program keeps making new objects. Over the 24 benchmarks that the project had then, O++ needs about 1.5 times as much memory at its peak as standard Lua.

## Limiting it

You can set a limit on the [command line](/docs/command-line/#limit-memory), from [Blood](/docs/guides/blood/#useful-settings) or from [C](/docs/guides/c-and-python/#functions).
