# Lessons

Rules for changing the loop compiler are in the documentation: [The loop compiler](../website/src/content/docs/docs/dev/loop-compiler.md). This is the rest.

## Traps

- **Whole numbers in the old modes** are exact up to 2^53 and become decimals beyond. The interpreter, `jit.blood` and `trace.blood` must switch at exactly the same point, and give the same *type* there. `tests/fuzz/big.py` looks for differences.
- **Storing into an object** has to be reported to the collector (`Tabs.wrote`, `Tabs.changed`, `Vm.shade`, in machine code `Gen.wrote`), or objects get lost. Add new kinds of stores to `tests/gc.lua`.
- **Lists** are read and written through `at`, `put` and `slots` only. A value takes 8 or 16 bytes, and that can change while a program runs.
- **Machine code finds fields of `Vm` by fixed offsets.** Don't add fields to `Tabs`.
- **Ways out of machine code** all go through `exit` or `done`, as coroutine switches rely on it.
- **Newer processor instructions** need a second path for processors without them (`Jit.newer`).
- **`#` of a list with gaps** may be one of several numbers. Random programs must not ask for it.
- **LuaJIT's bit operations** are undefined beyond 2^51. Tests must stay below.
- **A full disk or `/tmp`** shows up as linker errors and odd test failures. Check that first.
- To find when a bug came in, build the old version with the eager build too, or it can look fine.

## Tried without gain

| Idea | What happened |
|---|---|
| Compiling earlier or later (`JIT_HEAT`, `HOT_EXIT`) | within 1%; some benchmarks got much worse |
| Large memory pages, prefetching for `sieve` | 5% or less, and long pauses came back |
| Table addresses instead of numbers | no gain in a model of `matmul` |
| Guessing which coroutine runs next | no change |
| Weighting short programs in the tuning run, full link-time optimization | no change |
| Real calls that stay inside a compiled loop | would save about 5 of 15 ns, so left out |
| Collecting garbage earlier | less memory, but up to 3% slower |

Short benchmarks such as `queens` and `strops` are behind LuaJIT because of start-up and compile time. That time is spread over many small functions, so there is no single fix.

## Bugs in Blood 0.0.22

Neither is reported yet.

- Its code for Intel Macs doesn't compile in pieces. Joining it into one module first works.
- On Intel Macs it calls outdated versions of `fstat`, `lstat` and `fstatat`. `native/sys.c` works around that.
