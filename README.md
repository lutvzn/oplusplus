# O++

Code, commands and file names spell it `opp`, since Blood and C names cannot contain `+`.

A Lua 5.5 interpreter written in [Blood](https://github.com/anomalyco/blood). Blood programs embed it as a package; every other language loads it as a C library.

## Build

Needs `blood` 0.0.19 and `clang`. `Containerfile` has everything but `blood` itself.

```sh
blood build cli -o out/opp      # the command, with the same options as `lua`
bench/pgo.sh                          # the same, 5-9% faster (profile-guided)
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

## Use from Blood

Depend on `lua/` (package `opp`). `lua/api.blood` is the interface and `lua/api_tests.blood` a complete example with a Blood function called from Lua.

```blood
let vm = opp.Vm.new()
let r = vm.eval("return 6 * 7", "=example")?   // r[0].as_int() == 42
```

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

This runs Lua's own test suite (in its portable mode), then the tests of both interfaces. `tests/deviations.sed` lists the checks that are taken out, and why.

## Speed

CPU cycles of PUC Lua 5.5.1 (`-O2`) divided by those of the profile-guided O++, i7-13620H. Above 1 is faster than PUC Lua. `bench/run.sh` measures wall time.

| strings | trees | closures | sort | sieve | nbody | oop | fib | loop |
|---|---|---|---|---|---|---|---|---|
| 2.25 | 1.22 | 1.18 | 1.15 | 0.89 | 0.88 | 0.84 | 0.83 | 0.82 |

## Known limits

- Modules written in C for PUC Lua cannot be loaded.
- Running out of memory ends the process; Lua cannot catch it.
- Ctrl-C ends the process instead of raising a Lua error.
- `io.popen` runs the command to its end before the script goes on.
- The collector stops the program for a full collection each time.
- `os.clock` is wall time, and `%Z` in `os.date` prints an offset.

## License

MIT, see `LICENSE`. O++ follows the design of [PUC Lua](https://www.lua.org), which has the same license, so its copyright notice is included.
