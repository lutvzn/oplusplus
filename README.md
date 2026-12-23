<h1 align="center">
  <img src="assets/opp-logo.svg" alt="O++" width="128" height="128">
</h1>

<p align="center">
  <strong>A Lua 5.5 interpreter and JIT compiler written in <a href="https://github.com/anomalyco/blood">Blood</a>.</strong>
</p>

<p align="center">
  <a href="#build">Build</a> · <a href="#use-from-blood">Use from Blood</a> · <a href="#use-from-c-python-and-others">Use from C &amp; Python</a> · <a href="#speed">Speed</a> · <a href="#test">Test</a>
</p>

Embed O++ as a Blood package or load it as a C library from other languages. Code, commands, and file names spell it `opp`, since Blood and C names cannot contain `+`.

## Build

Needs `blood` 0.0.19 and `clang`. `Containerfile` has everything but `blood` itself.

```sh
blood build cli -o out/opp     # CLI with the same options as lua
bench/pgo.sh                   # profile-guided build of the CLI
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

A function or loop that has run 40 times becomes x86-64 machine code (`lua/jit.blood`), on Linux only; elsewhere everything is interpreted. The busiest numbers of each innermost loop stay in CPU registers. The code of short functions that change nothing goes straight into the loops that call them. What the machine code does not cover, it hands to the interpreter one instruction at a time. Code memory is never writable and executable at once.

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

This compares O++ with that Lua in four ways, then tests both interfaces:

- **Lua's own test suite**, in its portable mode. `tests/deviations.sed` lists the checks that are taken out, and why.
- **Real projects** (`tests/real.sh`): the test suites of 16 pure Lua projects, such as Penlight, luacheck, Fennel and Teal. Every test has to end the same way.
- **Random programs** (`tests/fuzz.sh`): new ones on every run. One that differs stays in `out/fuzz`; `SEED` and `COUNT` repeat or extend a run.
- **The benchmarks**, whose output has to match.

Each part runs on the normal build and on one that compiles everything the first time it runs, which finds mistakes in the machine code sooner. GitHub runs all of it on every push, and weekly.

## Speed

O++ is faster than PUC Lua in all 24 benchmarks, from **1.7×** to **13.6×**.

Speedup is the CPU cycles used by PUC Lua 5.5.1 (`-O2`) divided by those used by profile-guided O++, the median of 3 runs on an Intel Core i7-13620H. The dashed **1×** line marks parity. [`bench/run.sh`](bench/run.sh) measures wall time.

![Bar chart of O++ speedup over PUC Lua on 24 benchmarks: from 13.6× for loop down to 1.7× for sieve.](assets/speed-dark.svg)

<details>
<summary>Benchmark values</summary>

| Benchmark | Speedup | Benchmark | Speedup |
|:--|--:|:--|--:|
| loop | 13.6× | oop | 3.5× |
| spectral | 11.2× | sort | 3.3× |
| mathy | 10.6× | coro | 3.3× |
| mandel | 9.1× | strops | 2.8× |
| pairs | 6.8× | queens | 2.8× |
| insert | 6.0× | fib | 2.3× |
| vararg | 5.1× | strbuild | 2.3× |
| nbody | 4.5× | inherit | 2.2× |
| pcall | 4.1× | strings | 2.2× |
| meta | 3.7× | gc | 2.2× |
| closures | 3.6× | trees | 1.9× |
| matmul | 3.6× | sieve | 1.7× |

</details>

## Known limits

- Modules written in C for PUC Lua cannot be loaded.
- Running out of memory ends the process; Lua cannot catch it.
- Ctrl-C ends the process instead of raising a Lua error.
- `io.popen` runs the command to its end before the script goes on.
- The collector stops the program for a full collection each time.
- `os.clock` is wall time, and `%Z` in `os.date` prints an offset.

## License

MIT, see `LICENSE`. O++ follows the design of [PUC Lua](https://www.lua.org), which has the same license, so its copyright notice is included.
