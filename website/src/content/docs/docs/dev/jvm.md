---
title: Java and the JVM
description: A stretch goal, running O++ inside Java programs, and a comparison with Kahlua.
sidebar: { order: 3 }
---

:::note[Stretch goal]
Nothing of this is built yet.
:::

The idea is a Java library that runs Lua with O++, through the same [C library](/docs/guides/c-and-python/) that C and Python use. Compiling Lua to Java bytecode is not planned.

## What exists

`libopp` can run Lua code, exchange numbers, text and tables, and let Lua call outside functions. Since version 22, Java can call C libraries directly with its [Foreign Function and Memory API](https://openjdk.org/jeps/454).

## What is missing

- **Java objects in Lua:** a value that stands for an object, with methods, that tells Java when Lua no longer needs it.
- **Keeping Lua values:** a way for Java to hold on to a function or table without a global variable.
- **Errors:** a Java exception has to become a Lua error, and the other way round.

Also unknown: whether O++ and Java get along in one process, as both generate machine code, and what a call from one to the other costs.

## First step

A small Java program that runs a script, lets it call a Java method, and times calls in both directions.

## Compared with Kahlua

[Kahlua](https://github.com/krka/kahlua2) is a Lua 5.1 interpreter written in Java. Milliseconds for each benchmark, lower is better:

| Benchmark | O++ 0.3 | LuaJIT | Lua 5.1.5 | Kahlua |
|---|---|---|---|---|
| `strings` | 561 | 913 | 2,092 | 2,399 |
| `sieve` | 364 | 239 | 891 | 7,341 |
| `sort` | 124 | 389 | 395 | 3,706 |
| `fib` | 47 | 51 | 654 | 2,625 |
| `nbody` | 61 | 107 | 1,970 | 9,606 |
| `inherit` | 3.5 | 4.4 | 426 | 1,129 |

Over the 24 benchmarks of that time, O++ is 4 to 322 times as fast, and 53 times in the typical case (the median). The largest differences come from small loops whose work O++ can mostly leave out.

**How it was measured:** on an Intel Core i7-13620H in December 2026. Kahlua was the public version from 2013 (commit `64ff71a`) on Java 21 with a small launcher. Its times are the better of the second and third round in one process, so that Java could warm up. The others are the best of three separate runs. `loop`, `mathy` and `pairs` were adapted for all, because Kahlua has no `next` and Lua 5.1 no `&`.

**What the numbers don't show:** Kahlua gives scripts direct access to Java objects, which O++ can't do. Programs that use it may also have their own changed version.
