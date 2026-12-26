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

Needs `blood` 0.0.23 and `clang`. `Containerfile` has everything but `blood` itself.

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

There are 45 benchmarks: 16 of this project, and 29 that LuaJIT's author collected for LuaJIT. O++ has been tuned on both sets, so other programs gain less: see below.

| Typical speed (median) | vs PUC Lua | vs LuaJIT |
|:--|--:|--:|
| O++'s own 16 | **8.0×** | **1.50×**: ahead in 14, level in 2, behind in 0 |
| LuaJIT's 29 | **4.8×** | **0.96×**: ahead in 9, level in 5, behind in 15 |

O++ is faster than PUC Lua in all 45. Large numbers often come from loops where work disappears: O++ and LuaJIT do once what stays the same in every round, and don't create objects that nothing needs. Six of our own used to be mostly that (`meta`, `inherit`, `oop`, `strops`, `gc` and `pcall`); now they keep what they make, as most programs do. Larger programs gain less.

[`bench/programs`](bench/programs) has 20 larger programs: 12 that work with well-known Lua libraries, and 8 ordinary ones. There O++ is typically 1.6× as fast as PUC Lua, and level with LuaJIT: ahead in 9, level in 3, behind in 8. But we've looked for what slowed many of them down. On 10 other libraries, timed on 25 December 2026 before we had looked at any of them, O++ was typically **0.76×** as fast as LuaJIT: from 1.7× (Markdown) down to 0.12× (LuLPeg) and 0.02× (SHA-2, now 0.35×: it took O++ for plain Lua because of a bug, and chose its slow way). Expect something like that from your own programs. [`bench/programs.sh`](bench/programs.sh) measures their elapsed time.

![Bar chart of O++ speed compared with PUC Lua on 45 benchmarks: from 44.7× for array3d down to 1.35× for meteor.](assets/speed-dark.svg)

![Bar chart of O++ speed compared with LuaJIT on the same benchmarks: from 3.53× for insert down to 0.76× for ray.](assets/speed-luajit-dark.svg)

The values are the CPU cycles used by PUC Lua 5.5.1 (`-O2`) or LuaJIT 2.1 divided by those used by O++, the median of 5 runs (3 for PUC Lua) on an Intel Core i7-13620H. This is the current source code, which is newer than release 0.3. Next to LuaJIT, O++ runs in LuaJIT mode. A few lines of three of our benchmarks are adapted there, and for Lua 5.5 a small file adds what LuaJIT's benchmarks need, such as the `bit` library.

[`bench/run.sh`](bench/run.sh) and [`bench/luajit.sh`](bench/luajit.sh) measure wall time. The second one downloads LuaJIT's benchmarks, because the licence of some of them is not clear. `bench/chart.py` draws the charts from this table.

<details>
<summary>Benchmark values</summary>

| Benchmark | From | vs PUC Lua | vs LuaJIT |
|:--|:--|--:|--:|
| loop | O++ | 17.4× | 1.84× |
| meta | O++ | 14.20× | 2.51× |
| mathy | O++ | 13.8× | 0.99× |
| inherit | O++ | 11.00× | 1.41× |
| matmul | O++ | 10.2× | 1.00× |
| pairs | O++ | 9.54× | 1.09× |
| oop | O++ | 9.48× | 2.17× |
| pcall | O++ | 9.13× | 1.69× |
| queens | O++ | 6.92× | 1.10× |
| insert | O++ | 5.29× | 3.53× |
| vararg | O++ | 4.77× | 1.60× |
| closures | O++ | 3.85× | 2.22× |
| gc | O++ | 3.52× | 1.41× |
| sort | O++ | 2.84× | 3.14× |
| strops | O++ | 2.50× | 1.28× |
| strings | O++ | 2.13× | 1.40× |
| array3d | LuaJIT | 44.7× | 1.38× |
| spectral-norm | LuaJIT | 30.3× | 0.95× |
| nbody | LuaJIT | 25.7× | 1.69× |
| scimark-fft | LuaJIT | 13.9× | 0.82× |
| recursive-fib | LuaJIT | 11.9× | 0.86× |
| scimark-lu | LuaJIT | 11.4× | 0.89× |
| scimark-sor | LuaJIT | 11.4× | 0.95× |
| ray | LuaJIT | 10.8× | 0.76× |
| mandelbrot | LuaJIT | 9.51× | 1.00× |
| nsieve-bit-fp | LuaJIT | 6.74× | 1.07× |
| recursive-ack | LuaJIT | 6.36× | 0.82× |
| partialsums | LuaJIT | 5.86× | 0.86× |
| euler14-bit | LuaJIT | 4.99× | 1.16× |
| fannkuch | LuaJIT | 4.86× | 1.06× |
| nsieve-bit | LuaJIT | 4.79× | 0.96× |
| chameneos | LuaJIT | 4.58× | 0.96× |
| scimark-sparse | LuaJIT | 4.53× | 1.09× |
| mandelbrot-bit | LuaJIT | 4.14× | 0.93× |
| coroutine-ring | LuaJIT | 4.01× | 1.16× |
| k-nucleotide | LuaJIT | 3.50× | 0.98× |
| sum-file | LuaJIT | 3.39× | 1.32× |
| md5 | LuaJIT | 3.24× | 0.87× |
| nsieve | LuaJIT | 3.11× | 0.92× |
| pidigits-nogmp | LuaJIT | 3.10× | 0.97× |
| binary-trees | LuaJIT | 2.76× | 0.97× |
| fasta | LuaJIT | 2.36× | 0.91× |
| series | LuaJIT | 2.01× | 0.91× |
| revcomp | LuaJIT | 1.44× | 1.00× |
| meteor | LuaJIT | 1.35× | 1.27× |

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
