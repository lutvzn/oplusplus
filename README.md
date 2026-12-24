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

[Releases](https://github.com/lutvzn/oplusplus/releases) have the `opp` command and the C library for Linux on x86-64. They need glibc 2.34 (Ubuntu 22.04, Debian 12 or newer) and, up to release 0.3, a CPU with AVX2 and FMA. Later ones only need SSE4.2 and POPCNT, which nearly all since 2011 have.

```sh
tar xf opp-0.3-linux-x86_64.tar.gz
opp-0.3-linux-x86_64/opp script.lua
```

## Build

Needs `blood` 0.0.22 and `clang`. `Containerfile` has everything but `blood` itself.

```sh
blood build cli --export-rt -o out/opp     # CLI with the options of lua, and -m to limit memory
bench/pgo.sh                   # profile-guided build of the CLI, for all processors since about 2011
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

`blood` itself builds for processors with AVX2. Set `BLOOD_CPU=x86-64-v2` for older ones. Decimal `%` uses FMA only where the processor has it, in either build.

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

## Run Lua 5.1 and LuaJIT programs

```sh
opp --lua51 script.lua
opp --luajit script.lua
```

Lua 5.1 mode brings back what later versions dropped, such as `setfenv`, `module`, `unpack`, `loadstring` and `arg`, prints `10 / 2` as `5`, and lets loops assign to their variable. LuaJIT mode adds `string.buffer`, `table.new`, `table.clear`, `jit` and numbers like `0b101`, but not `ffi`. Either also turns on when a script's first line names `lua5.1` or `luajit`, or when `opp` is called through a link with such a name. In Blood they are `vm.use_lua51()` and `vm.use_luajit()`, in C `opp_lua51(L)` and `opp_luajit(L)`.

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

A function or loop that has run 40 times becomes x86-64 machine code (`lua/jit.blood`), on Linux, Windows and Intel Macs; on other processors everything is interpreted. The busiest numbers of each innermost loop stay in CPU registers. The code of short functions and methods goes straight into the code that calls them, and a loop looks up the methods it uses only once. Hot loops are then recorded, through the calls they make, and compiled as a whole (`lua/trace.blood`): what stays the same is done once, before the loop. What the machine code does not cover, it hands to the interpreter one instruction at a time. Code memory is never writable and executable at once.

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
- **Lua 5.1 and LuaJIT modes**: `tests/lua51.lua` has to print what Lua 5.1.5 printed, and `tests/luajit.lua` and `tests/bit.lua` what LuaJIT did.
- **C modules**: `tests/cmod.c`, a module that uses most of Lua's C API, has to give the same results.

Each part runs on the normal build and on one that compiles everything the first time it runs, which finds mistakes in the machine code sooner. GitHub runs all of it on every push, and weekly.

## Speed

O++ is faster than PUC Lua in all 24 benchmarks, from **1.99×** to **270×**, with a median of about **12×**. Compared with LuaJIT it is ahead in 15, level in 6 (within 3%) and behind in 3.

The largest numbers come from loops whose work mostly disappears: O++ and LuaJIT do once what stays the same in every round, and don't create objects that nothing needs. Larger programs gain less.

![Bar chart of O++ speed compared with PUC Lua on 24 benchmarks: from 270× for meta down to 1.99× for trees.](assets/speed-dark.svg)

![Bar chart of O++ speed compared with LuaJIT on the same benchmarks: from 56.2× for meta down to 0.80× for sieve.](assets/speed-luajit-dark.svg)

The values are the CPU cycles used by PUC Lua 5.5.1 (`-O2`) or LuaJIT 2.1 divided by those used by O++ 0.3, the median of 3 runs on an Intel Core i7-13620H. The build was tuned on the same benchmarks. For LuaJIT, a few lines are adapted where it lacks an operator or handles large numbers differently. [`bench/run.sh`](bench/run.sh) measures wall time, and `bench/chart.py` draws the charts from this table.

<details>
<summary>Benchmark values</summary>

| Benchmark | vs PUC Lua | vs LuaJIT |
|:--|--:|--:|
| meta | 270× | 56.2× |
| inherit | 239× | 1.63× |
| oop | 74.8× | 1.19× |
| strops | 74.2× | 1.02× |
| pcall | 31.3× | 2.51× |
| nbody | 27.1× | 1.76× |
| pairs | 25.7× | 2.06× |
| spectral | 24.7× | 0.98× |
| gc | 23.7× | 1.03× |
| loop | 17.3× | 1.99× |
| mathy | 13.2× | 0.98× |
| mandel | 12.5× | 0.91× |
| matmul | 10.6× | 0.98× |
| fib | 10.0× | 1.09× |
| vararg | 5.32× | 1.69× |
| insert | 5.12× | 3.68× |
| coro | 5.03× | 1.08× |
| queens | 4.24× | 0.92× |
| closures | 3.80× | 2.23× |
| sort | 3.02× | 3.32× |
| strbuild | 2.63× | 1.42× |
| strings | 2.34× | 1.58× |
| sieve | 2.11× | 0.80× |
| trees | 1.99× | 0.98× |

</details>

## Known limits

- Modules written in C cannot be loaded through `libopp`, or in the playground.
- When the system itself runs out of memory, the process ends. Lua can only catch a limit that you set (`-m`, `Vm.limit_memory`, `opp_limit_memory`). It counts what scripts hold, so the process takes somewhat more.
- The collector works in small steps, but some parts still happen in one go: weak tables, finalizers and long texts. With
  hundreds of thousands of those, a program can pause for tens of milliseconds.
- Each interpreter reserves about 240 MB of address space, not memory, so it does not start under a lower `ulimit -v`. `--no-res` reserves none, except 32 MB once there is machine code, and `--res size` another amount in megabytes; in Blood that is `Vm.with_reserve(bytes)`.
- Windows and Intel Macs are new and not in a release yet. [What differs there](https://oplusplus.org/docs/dev/platforms/).
- `%Z` in `os.date` prints an offset.

## License

MIT, see `LICENSE`. O++ follows the design of [PUC Lua](https://www.lua.org), which has the same license, so its copyright notice is included. Decimal numbers are printed with [Russ Cox's method](https://research.swtch.com/fp), under the license in `LICENSE-fpfmt`.
