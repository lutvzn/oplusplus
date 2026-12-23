# O++

Code, commands and file names spell it `opp`, since Blood and C names cannot contain `+`.

A Lua 5.5 interpreter with a just-in-time compiler, written in [Blood](https://github.com/anomalyco/blood). Blood programs embed it as a package; every other language loads it as a C library.

## Build

Needs `blood` 0.0.19 and `clang`. `Containerfile` has everything but `blood` itself.

```sh
blood build cli -o out/opp      # the command, with the same options as `lua`
bench/pgo.sh                          # the same, faster (profile-guided)
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

## Use from Blood

Depend on `lua/` (package `opp`). `lua/api.blood` is the interface and `lua/api_tests.blood` a complete example with a Blood function called from Lua.

```blood
let vm = opp.Vm.new()
let r = vm.eval("return 6 * 7", "=example")?   // r[0].as_int() == 42
```

Provide `opp.Native.Off` to only interpret. For machine code, also depend on `native/` (package `opp.native`) and provide `opp.native.X64`; `native/package.blood` says what your program has to allow for that, and `cli/` does it.

## How it gets fast

A function or loop that has run 40 times becomes x86-64 machine code (`lua/jit.blood`), on Linux only; elsewhere everything is interpreted. What the machine code does not cover, it hands to the interpreter one instruction at a time. Code memory is never writable and executable at once.

## Use from C, Python and others

```c
uint64_t L = opp_open();
if (opp_eval(L, src, src_len, name, name_len) >= 0) x = opp_to_integer(L, -1);
opp_close(L);
```

`cabi/ffi.blood` documents each function. `tests/cabi.c` and `tests/cabi.py` are working examples, callbacks included.

## Test

```sh
git clone https://github.com/lua/lua ../lua && git -C ../lua checkout febad3d2
tests/run.sh ../lua
```

This runs Lua's own test suite (in its portable mode), a comparison of compiled with interpreted results, then the tests of both interfaces. `tests/deviations.sed` lists the checks that are taken out, and why.

## Speed

CPU cycles of PUC Lua 5.5.1 (`-O2`) divided by those of the profile-guided O++, i7-13620H. Above 1 is faster than PUC Lua. `bench/run.sh` measures wall time.

| pairs | pcall | insert | closures | mandel | oop | vararg | nbody | matmul | spectral | queens | strops |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 5.5 | 4.3 | 4.1 | 3.8 | 3.6 | 3.4 | 3.2 | 2.8 | 2.8 | 2.7 | 2.7 | 2.7 |

| fib | strings | inherit | loop | strbuild | gc | mathy | sieve | trees | sort | meta | coro |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2.3 | 2.2 | 2.2 | 2.1 | 2.1 | 2.0 | 1.6 | 1.6 | 1.5 | 1.5 | 1.2 | 1.0 |

## Known limits

- Modules written in C for PUC Lua cannot be loaded.
- Running out of memory ends the process; Lua cannot catch it.
- Ctrl-C ends the process instead of raising a Lua error.
- `io.popen` runs the command to its end before the script goes on.
- The collector stops the program for a full collection each time.
- `os.clock` is wall time, and `%Z` in `os.date` prints an offset.

## License

MIT, see `LICENSE`. O++ follows the design of [PUC Lua](https://www.lua.org), which has the same license, so its copyright notice is included.
