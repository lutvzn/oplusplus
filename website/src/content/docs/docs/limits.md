---
title: Known limits
description: What O++ does not do, or does differently from standard Lua.
---

- **Modules written in C** can't be loaded through `libopp` or in the playground. See also [what they can't do yet](/docs/guides/c-modules/#not-supported-yet).
- **Memory:** when the system itself runs out, the process ends. Lua can only catch a limit that you set.
- **Pauses:** the garbage collector works in small steps, but weak tables, finalizers and long texts are still handled in one go. With hundreds of thousands of those, a program can pause for tens of milliseconds.
- **Address space:** each interpreter reserves about 240 MB of addresses, which is not memory in use. It does not start under a lower `ulimit -v`, unless you [change that](/docs/command-line/#reserve-addresses).
- **`os.date`:** `%Z` prints an offset instead of a name.

Found something else? [Open an issue](https://github.com/lutvzn/oplusplus/issues).
