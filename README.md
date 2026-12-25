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

Lua 5.1 mode brings back what later versions dropped, such as `setfenv`, `module`, `unpack`, `loadstring` and `arg`, prints `10 / 2` as `5`, and lets loops assign to their variable. LuaJIT mode has LuaJIT's syntax, `ffi`, `string.buffer`, `jit` with its profiler, and the options `-j`, `-O` and `-b`. Either also turns on when a script's first line names `lua5.1` or `luajit`, or when `opp` is called through a link with such a name. In Blood they are `vm.use_lua51()` and `vm.use_luajit()`, in C `opp_lua51(L)` and `opp_luajit(L)`.

What differs from Lua 5.1 and LuaJIT:

- `setfenv(0, t)` is for the whole program, not for one coroutine, and coroutines have no environment of their own.
- Some error messages are worded differently.
- LuaJIT's bytecode, `-jv`, `-jdump` and trace events are missing, as O++ has its own compiler.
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
- **Lua 5.1 and LuaJIT modes**: `tests/lua51.lua` has to print what Lua 5.1.5 printed, and `luajit.lua`, `bit.lua`, `ffi.lua`, `callbacks.lua`, `buffer.lua`, `syntax.lua` and `rules.lua` in `tests` what LuaJIT did.
- **C modules**: `tests/cmod.c`, a module that uses most of Lua's C API, has to give the same results.

Each part runs on the normal build and on one that compiles everything the first time it runs, which finds mistakes in the machine code sooner. GitHub runs all of it on every push, and weekly.

[`notes`](notes) has what is good to know before changing something.

## Speed

There are 53 benchmarks: 24 of this project, and 29 that LuaJIT's author collected for LuaJIT. O++ was tuned on the first 24 only, so the others say more about code it has not seen.

| Typical speed (median) | vs PUC Lua | vs LuaJIT |
|:--|--:|--:|
| O++'s own 24 | **11.6×** | **1.29×**: ahead in 14, level in 5, behind in 5 |
| LuaJIT's 29 | **4.5×** | **0.88×**: ahead in 5, level in 2, behind in 22 |

O++ is faster than PUC Lua in 52 of the 53. The largest numbers come from loops whose work mostly disappears: O++ and LuaJIT do once what stays the same in every round, and don't create objects that nothing needs. Larger programs gain less.

![Bar chart of O++ speed compared with PUC Lua on 53 benchmarks: from 268× for meta down to 0.89× for revcomp.](assets/speed-dark.svg)

![Bar chart of O++ speed compared with LuaJIT on the same benchmarks: from 47.5× for meta down to 0.49× for sum-file.](assets/speed-luajit-dark.svg)

The values are the CPU cycles used by PUC Lua 5.5.1 (`-O2`) or LuaJIT 2.1 divided by those used by O++, the median of 3 runs on an Intel Core i7-13620H. This is the current source code, which is newer than release 0.3. Next to LuaJIT, O++ runs in LuaJIT mode. A few lines of three of our benchmarks are adapted there, and for Lua 5.5 a small file adds what LuaJIT's benchmarks need, such as the `bit` library.

[`bench/run.sh`](bench/run.sh) and [`bench/luajit.sh`](bench/luajit.sh) measure wall time. The second one downloads LuaJIT's benchmarks, because the licence of some of them is not clear. `bench/chart.py` draws the charts from this table.

<details>
<summary>Benchmark values</summary>

| Benchmark | From | vs PUC Lua | vs LuaJIT |
|:--|:--|--:|--:|
| meta | O++ | 268× | 47.5× |
| inherit | O++ | 237× | 1.50× |
| oop | O++ | 79.0× | 1.26× |
| strops | O++ | 75.0× | 0.81× |
| pcall | O++ | 30.8× | 2.09× |
| pairs | O++ | 27.1× | 1.97× |
| nbody | O++ | 25.8× | 1.76× |
| spectral | O++ | 24.7× | 0.88× |
| gc | O++ | 18.9× | 0.83× |
| loop | O++ | 17.4× | 1.84× |
| mathy | O++ | 13.7× | 0.99× |
| mandel | O++ | 12.4× | 0.90× |
| matmul | O++ | 10.9× | 1.01× |
| fib | O++ | 9.92× | 1.00× |
| vararg | O++ | 5.09× | 1.59× |
| insert | O++ | 5.02× | 3.54× |
| coro | O++ | 4.84× | 1.00× |
| queens | O++ | 4.13× | 0.84× |
| closures | O++ | 3.82× | 2.22× |
| sort | O++ | 2.89× | 3.16× |
| sieve | O++ | 2.87× | 1.01× |
| trees | O++ | 2.43× | 1.05× |
| strings | O++ | 2.18× | 1.43× |
| strbuild | O++ | 2.14× | 1.33× |
| array3d | LuaJIT | 31.1× | 0.76× |
| spectral-norm | LuaJIT | 30.3× | 0.96× |
| nbody | LuaJIT | 25.7× | 1.66× |
| scimark-fft | LuaJIT | 11.4× | 0.67× |
| scimark-lu | LuaJIT | 11.4× | 0.91× |
| recursive-fib | LuaJIT | 9.74× | 0.68× |
| mandelbrot | LuaJIT | 9.52× | 1.00× |
| ray | LuaJIT | 8.08× | 0.53× |
| scimark-sor | LuaJIT | 7.42× | 0.62× |
| nsieve-bit-fp | LuaJIT | 6.71× | 1.05× |
| partialsums | LuaJIT | 5.82× | 0.85× |
| fannkuch | LuaJIT | 4.84× | 1.03× |
| euler14-bit | LuaJIT | 4.64× | 1.20× |
| scimark-sparse | LuaJIT | 4.54× | 1.04× |
| chameneos | LuaJIT | 4.48× | 0.93× |
| nsieve-bit | LuaJIT | 4.42× | 0.90× |
| recursive-ack | LuaJIT | 4.15× | 0.55× |
| mandelbrot-bit | LuaJIT | 4.11× | 0.92× |
| md5 | LuaJIT | 3.23× | 0.55× |
| nsieve | LuaJIT | 2.76× | 0.83× |
| k-nucleotide | LuaJIT | 2.66× | 0.72× |
| binary-trees | LuaJIT | 2.64× | 0.93× |
| pidigits-nogmp | LuaJIT | 2.28× | 0.68× |
| fasta | LuaJIT | 2.20× | 0.88× |
| series | LuaJIT | 2.00× | 0.90× |
| coroutine-ring | LuaJIT | 1.99× | 0.56× |
| sum-file | LuaJIT | 1.35× | 0.49× |
| meteor | LuaJIT | 1.35× | 1.26× |
| revcomp | LuaJIT | 0.89× | 0.54× |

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
