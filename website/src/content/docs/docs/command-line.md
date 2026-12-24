---
title: Command line
description: The options of the opp command.
---

`opp` takes the options of the standard `lua` command, and a few of its own.

```sh
opp [options] [script [args]]
```

| Option | What it does |
|---|---|
| `-e stat` | runs the text `stat` |
| `-i` | goes on interactively after the script |
| `-l mod` | loads library `mod` into global `mod` |
| `-l g=mod` | loads library `mod` into global `g` |
| `-v` | shows the version |
| `-E` | ignores environment variables |
| `-W` | turns warnings on |
| `--` | stops handling options |
| `-` | stops handling options and runs standard input |

Only in O++:

| Option | What it does |
|---|---|
| `-m size` | lets scripts use about `size` megabytes of memory |
| `--lua51` | runs [programs written for Lua 5.1](/docs/guides/lua-51/) |

## Limit memory

```sh
opp -m 64 script.lua
```

A script that needs more gets the error `not enough memory`. It can catch that with `pcall` and carry on. There is no limit unless you set one.

The limit counts what scripts hold, so the process as a whole takes somewhat more.
