---
title: Lua 5.1 and LuaJIT programs
description: What the Lua 5.1 and LuaJIT modes change, and what still differs.
sidebar: { order: 4 }
---

```sh
opp --lua51 script.lua
opp --luajit script.lua    # not in release 0.3
```

A mode also turns on by itself when a script's first line names `lua5.1` or `luajit`, or when `opp` is started through a link with such a name. In Blood they are `vm.use_lua51()` and `vm.use_luajit()`, and in C `opp_lua51(L)` and `opp_luajit(L)`.

A mode is for a whole interpreter: a program for Lua 5.1 can't load a module written for Lua 5.5 and have it follow the newer rules.

## What Lua 5.1 mode changes

- Functions that later versions dropped are back, such as `setfenv`, `module`, `unpack` and `loadstring`.
- Functions with `...` get `arg`.
- `print(10 / 2)` shows `5`, not `5.0`.
- Loops may assign to their own variable.
- LuaJIT's `bit` library is there.

Newer features stay available.

## What LuaJIT mode adds

All of the above, and:

- `string.buffer`, `table.new` and `table.clear`, through `require`.
- Numbers such as `0b101`.
- `%` on decimals calculates as LuaJIT does, which is faster but [not always exact](/docs/internals/decimals/).
- `jit`, so that programs can ask for the version, system and processor. `jit.on`, `jit.off`, `jit.flush` and `jit.opt.start` do nothing, as O++ decides itself what to compile.

## What still differs

- **Whole numbers** are 64-bit integers. They are exact beyond 2^53, where Lua 5.1 and LuaJIT round, but wrap around at 2^63. A random number generator that relies on that rounding gives other numbers.
- **Environments:** `setfenv(0, t)` is for the whole program, not for one coroutine, and coroutines have no environment of their own.
- **`goto`** can't be used as a name.
- **Error messages** are worded differently in some cases.
- **LuaJIT's `ffi`** is missing, and with it numbers such as `1LL`, `buffer:ref`, `buffer:reserve` and `buffer:commit`. Buffers don't take the options `dict` and `metatable` yet.
- **Modules written in C** have to be built for Lua 5.5, in this mode too.
