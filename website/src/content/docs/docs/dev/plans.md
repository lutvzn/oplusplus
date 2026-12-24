---
title: Plans
description: What may come next in O++, what is only an idea so far, and what was left out on purpose.
sidebar: { order: 1 }
---

This section is for people who work on O++, or want to know why it is the way it is. It holds plans, experiments and measurements. Nothing here is a promise, and there are no dates.

## Next

- **[Windows and Intel Macs](/docs/dev/platforms/):** the code is there. It still needs tests on real machines, and downloads.
- **[8-byte lists](/docs/dev/8-byte-lists/)** in normal Lua 5.5 mode. A prototype works and is waiting for a decision.
- **Random tests for speed.** They run the same random program under different compiler settings and report those that are unexpectedly slow. The idea is from the paper on [Jittery](https://arxiv.org/html/2603.06551v1).
- **Leaving compiled code at random points**, to test the way back to the interpreter more often than normal programs do.

## Stretch goals

- **[Java and the JVM](/docs/dev/jvm/):** run O++ inside Java programs.

## Ideas

- A shorter way for `x % 1.5` and other divisors that are written in the program.
- Reading source files in pieces, so that loading a large file needs less memory for a moment.
- Machine code for ARM processors.

## Left out on purpose

- **Faster `math.atan` and `math.random(100)`:** the faster versions could give other results than standard Lua.
- **8-byte values everywhere**, as in LuaJIT: Lua 5.5's whole numbers have 64 bits, so there is no room for a type. It would also mean rewriting most of O++.

## Adding a page

Put a Markdown file with a `title` in `website/src/content/docs/docs/dev/`. The menu picks it up by itself. How to build and test O++ is in the [README](https://github.com/lutvzn/oplusplus#test).
