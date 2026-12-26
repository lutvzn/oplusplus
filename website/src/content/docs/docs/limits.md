---
title: Known limits
description: What O++ does not do, or does differently from standard Lua.
---

- **Modules written in C** can't be loaded through `libopp` or in the playground. See also [what they can't do yet](/docs/guides/c-modules/#not-supported-yet).
- **Memory:** when the system itself runs out, the process ends. Lua can only catch a limit that you set.
- **Pauses:** the garbage collector works in small steps, but weak tables, finalizers and long texts are still handled in one go. With hundreds of thousands of those, a program can pause for tens of milliseconds.
- **Address space:** each interpreter reserves about 240 MB of addresses, which is not memory in use. It does not start under a lower `ulimit -v`, unless you [change that](/docs/command-line/#reserve-addresses).
- **`os.date`:** `%Z` prints an offset instead of a name.

## Scripts you don't trust

O++ is not a sandbox. Run scripts from strangers in a separate process that the system restricts.

- **Bytecode:** `load` also takes bytecode, unless its third argument is `"t"`. O++ checks it and refuses damaged files, but someone could still build a file that gets past the checks. Release 0.3 doesn't check the instructions at all.
- **`ffi` and C modules** can read and write any memory, as in LuaJIT.
- **Machine code:** a mistake in the compilers could let a script do harm. `-joff` turns them off.

## Mistakes in release 0.3

These are fixed in the source code, and will be in the next release:

- **`nan` in loops:** in some compiled loops, `x ~= x` doesn't notice that `x` has become `nan`.
- **`pairs`:** in rare cases, a loop over a table with whole-number keys skips entries.
- **Endless compiling:** O++ can hang on a function that ends with nested calls to itself, such as `return f(f(x - 1))`.
- **Lists in Lua 5.1 mode:** [two mistakes](/docs/dev/8-byte-lists/#mistakes-it-uncovered) with pointers and with `#`.

Found something else? [Open an issue](https://github.com/lutvzn/oplusplus/issues).
