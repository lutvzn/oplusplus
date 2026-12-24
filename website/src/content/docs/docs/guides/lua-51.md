---
title: Run Lua 5.1 programs
description: What Lua 5.1 mode changes, and what still differs.
sidebar: { order: 4 }
---

```sh
opp --lua51 script.lua
```

The mode also turns on by itself when a script's first line names `lua5.1` or `luajit`, or when `opp` is started through a link with such a name. In Blood it is `vm.use_lua51()`, and in C `opp_lua51(L)`.

## What it changes

- Functions that later versions dropped are back, such as `setfenv`, `module`, `unpack` and `loadstring`.
- Functions with `...` get `arg`.
- `print(10 / 2)` shows `5`, not `5.0`.
- Loops may assign to their own variable.
- LuaJIT's `bit` library is there.

Newer features stay available.

## What still differs from Lua 5.1

- **Whole numbers** are 64-bit integers. They are exact beyond 2^53, but wrap around at 2^63. In lists, those from 2^46 on become floats.
- **Environments:** `setfenv(0, t)` is for the whole program, not for one coroutine, and coroutines have no environment of their own.
- **`goto`** can't be used as a name.
- **Error messages** are worded differently in some cases.
- **LuaJIT's `ffi`** is missing.
- **Modules written in C** have to be built for Lua 5.5, in this mode too.
