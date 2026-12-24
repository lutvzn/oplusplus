<h1 align="center">
  <img src="assets/opp-logo.svg" alt="O++" width="128" height="128">
</h1>

<p align="center">
  <strong>A Lua 5.5 interpreter and JIT compiler written in <a href="https://github.com/anomalyco/blood">Blood</a>.</strong>
</p>

<p align="center">
  <a href="#download">Download</a> · <a href="#build">Build</a> · <a href="#use-from-blood">Use from Blood</a> · <a href="#use-from-c-python-and-others">Use from C &amp; Python</a> · <a href="#speed">Speed</a> · <a href="#test">Test</a>
</p>

Embed O++ as a Blood package or load it as a C library from other languages. Code, commands, and file names spell it `opp`, since Blood and C names cannot contain `+`.

## Download

[Releases](https://github.com/lutvzn/opp/releases) have the `opp` command and the C library for Linux on x86-64. They need glibc 2.34 (Ubuntu 22.04, Debian 12 or newer) and a CPU with AVX2 and FMA.

```sh
tar xf opp-0.3-linux-x86_64.tar.gz
opp-0.3-linux-x86_64/opp script.lua
```

## Build

Needs `blood` 0.0.22 and `clang`. `Containerfile` has everything but `blood` itself.

```sh
blood build cli --export-rt -o out/opp     # CLI with the options of lua, and -m to limit memory
bench/pgo.sh                   # profile-guided build of the CLI
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

## Use modules written in C

`require` loads modules written for Lua's C API, such as LPeg, LuaSocket, lua-cjson and LuaFileSystem. Compile them for Lua 5.5, with the headers in `native/lua` (`include` in the download) or your own, and put them where `package.cpath` looks:

```sh
clang -O2 -shared -fPIC -Inative/lua lfs.c -o lfs.so
LUA_CPATH="./?.so" opp script.lua
```

Not supported yet:

- Yielding across C calls (`lua_callk`, `lua_pcallk` and `lua_yieldk` with a continuation). Creating and resuming coroutines from C works.
- `io` files as C's `FILE*`, which `lfs.lock` and `lfs.setmode` want.
- Hooks set from C.

Modules that do much in each call run as fast as in PUC Lua. Each access to a Lua value costs more, so JSON encoding, for example, takes two to three times as long. A mistake in a C module can crash the process, as in any Lua.

A Blood program that depends on `native/` can load them too, if it is built with `--export-rt`.

## Run Lua 5.1 programs

```sh
opp --lua51 script.lua
```

The mode brings back what later versions dropped, such as `setfenv`, `module`, `unpack`, `loadstring` and `arg`, prints `10 / 2` as `5`, and lets loops assign to their variable. It also turns on when a script's first line names `lua5.1` or `luajit`, or when `opp` is called through a link with such a name. In Blood it is `vm.use_lua51()`, in C `opp_lua51(L)`.

Newer features stay available. What differs from Lua 5.1:

- Whole numbers are 64-bit integers. They are exact beyond 2^53, but wrap around at 2^63. In lists, those from 2^46 on become floats.
- `setfenv(0, t)` is for the whole program, not for one coroutine, and coroutines have no environment of their own.
- `goto` can't be used as a name, and some error messages are worded differently.
- LuaJIT's `bit` library is there, its `ffi` is not.
- Modules written in C have to be built for Lua 5.5, also in this mode.

## Use from Blood

Depend on `lua/` (package `opp`). `lua/api.blood` is the interface and `lua/api_tests.blood` a complete example with a Blood function called from Lua.

```blood
let vm = opp.Vm.new()
let r = vm.eval("return 6 * 7", "=example")?   // r[0].as_int() == 42
```

Provide `opp.Native.Off` to only interpret. For machine code, also depend on `native/` (package `opp.native`) and provide `opp.native.X64`; `native/package.blood` says what your program has to allow for that, and `cli/` does it.

## How it gets fast

A function or loop that has run 40 times becomes x86-64 machine code (`lua/jit.blood`), on Linux only; elsewhere everything is interpreted. The busiest numbers of each innermost loop stay in CPU registers. The code of short functions and methods goes straight into the code that calls them, and a loop looks up the methods it uses only once. What the machine code does not cover, it hands to the interpreter one instruction at a time. Code memory is never writable and executable at once.

## Use from C, Python and others

```c
uint64_t L = opp_open();
if (opp_eval(L, src, src_len, name, name_len) >= 0) x = opp_to_integer(L, -1);
opp_close(L);
```

`opp_limit_memory(L, bytes)` keeps a script from using too much: it gets the error `not enough memory`, which it can catch.

`cabi/ffi.blood` documents each function. `tests/cabi.c` and `tests/cabi.py` are working examples, callbacks included.

## Test

```sh
git clone https://github.com/lua/lua ../lua && git -C ../lua checkout febad3d2
tests/run.sh ../lua
```

This compares O++ with that Lua in five ways, checks Lua 5.1 mode, then tests both interfaces:

- **Lua's own test suite**, in its portable mode. `tests/deviations.sed` lists the checks that are taken out, and why.
- **Real projects** (`tests/real.sh`): the test suites of 16 pure Lua projects, such as Penlight, luacheck, Fennel and Teal. Every test has to end the same way.
- **Random programs** (`tests/fuzz.sh`): new ones on every run. One that differs stays in `out/fuzz`; `SEED` and `COUNT` repeat or extend a run.
- **The benchmarks**, whose output has to match.
- **Lua 5.1 mode**: `tests/lua51.lua` has to print what Lua 5.1.5 printed, and `tests/bit.lua` what LuaJIT did.
- **C modules**: `tests/cmod.c`, a module that uses most of Lua's C API, has to give the same results.

Each part runs on the normal build and on one that compiles everything the first time it runs, which finds mistakes in the machine code sooner. GitHub runs all of it on every push, and weekly.

## Speed

O++ is faster than PUC Lua in all 24 benchmarks, from **1.6×** to **17.1×**.

Speedup is the CPU cycles used by PUC Lua 5.5.1 (`-O2`) divided by those used by profile-guided O++, the median of 3 runs on an Intel Core i7-13620H. The dashed **1×** line marks parity. [`bench/run.sh`](bench/run.sh) measures wall time.

![Bar chart of O++ speedup over PUC Lua on 24 benchmarks: from 17.1× for inherit down to 1.6× for sieve.](assets/speed-dark.svg)

<details>
<summary>Benchmark values</summary>

| Benchmark | Speedup | Benchmark | Speedup |
|:--|--:|:--|--:|
| inherit | 17.1× | meta | 3.6× |
| loop | 12.5× | matmul | 3.5× |
| spectral | 11.1× | coro | 3.2× |
| mathy | 10.5× | sort | 3.1× |
| mandel | 9.0× | queens | 2.7× |
| pairs | 6.8× | strops | 2.7× |
| insert | 5.8× | fib | 2.4× |
| vararg | 5.0× | strbuild | 2.2× |
| nbody | 4.5× | gc | 2.2× |
| oop | 4.5× | strings | 2.2× |
| pcall | 4.2× | trees | 1.7× |
| closures | 3.8× | sieve | 1.6× |

</details>

## Known limits

- Modules written in C cannot be loaded through `libopp`, or in the playground.
- When the system itself runs out of memory, the process ends. Lua can only catch a limit that you set (`-m`, `Vm.limit_memory`, `opp_limit_memory`). It counts what scripts hold, so the process takes somewhat more.
- The collector works in small steps, but some parts still happen in one go: weak tables, finalizers and long texts. With
  hundreds of thousands of those, a program can pause for tens of milliseconds.
- Each interpreter reserves about 240 MB of address space, not memory. It does not start under a lower `ulimit -v`.
- `%Z` in `os.date` prints an offset.

## License

MIT, see `LICENSE`. O++ follows the design of [PUC Lua](https://www.lua.org), which has the same license, so its copyright notice is included. Decimal numbers are printed with [Russ Cox's method](https://research.swtch.com/fp), under the license in `LICENSE-fpfmt`.
