# O++ JIT optimization handoff

## Resume safely

Work paused after two OpenCode server restarts during an optional Python
rerun of `tests/fuzz/mixed.py` (300 seeds starting at 150827999, four
concurrent workers, extended timeouts). The cause is unknown. **Do not
restart that script or automatically resume interrupted jobs.** The full
suite had already passed. Start with read-only inspection. Ask the user
before resuming heavy tests or builds. Run one bounded check at a time.

## References

Consult `references/` whenever in doubt or when the user requests it. It
contains the upstream sources for comparison:

- `references/lua`: Lua, from https://github.com/lua/lua
  (commit `febad3d2559631411aaa9916597617ed5a76a185`).
- `references/luajit`: LuaJIT, from https://luajit.org/git/luajit.git,
  revision `b82d612fe6d4d9901e63cb9fb9d7ddd201b03180`. See
  `src/lj_opt_mem.c`, `lj_opt_narrow.c`, `lj_record.c`, `lj_trace.c`, and
  `vm_x64.dasc`.
- `references/blood`: anomalyco Blood, from
  https://github.com/anomalyco/blood (commit
  `37743b769c9addf5c6ed0357caede6d6e8979992`).

`references/` is gitignored and its checkouts are local reference copies;
do not edit them. If a reference checkout does not exist, ask the user
before cloning or pulling it; do not fetch any of them unprompted.

## Cross-mode optimizations

If an optimization can be applied to multiple modes without changing their
behavior, apply it to all of them. For example, an optimization taken
from LuaJIT's source that also works in the default Lua 5.5 mode without
diverging from Lua 5.5 semantics or introducing bugs should be implemented
there too. Verify every affected mode (default Lua 5.5, `--lua51`, and
`--luajit`) with focused tests and matching deterministic outputs.

## Why LuaJIT is faster: what is known

LuaJIT's side was read from `references/luajit` and small trace dumps of
LuaJIT (`ray 2 16`, `md5 2`, `scimark-sor 5`, `scimark-fft 2`,
`recursive-ack 9`, `coroutine-ring 200000`). O++'s side was checked on
2026-12-25 with `out/opt-dump --luajit` (`ray 2`, `md5 20`,
`recursive-ack 7`, `coroutine-ring 20000`, `scimark-fft 2`). The inputs are
tiny, so startup is overrepresented, and `opt-dump` is about an hour older
than commit `c66ef67`. Nothing has been profiled: where the cycles go is
still unknown.

LuaJIT has a more complete trace compiler: DCE, loop copy-substitution,
split, sink and assembly (`lj_trace.c:725`), folding, CSE and bounds-check
elimination (`lj_opt_fold.c`), alias analysis, forwarding and dead stores
(`lj_opt_mem.c`), invariant hoisting (`lj_opt_loop.c`), narrowing
(`lj_opt_narrow.c`) and trace-wide register allocation (`lj_asm.c`). O++ has
a smaller subset in `Trace.emit`, `Trace.lives`, `Out.one` and `places`.
That this explains the gaps is not shown.

By benchmark:

- **recursive-ack (0.64x):** O++ starts traces only at loops
  (`record_first`, `jit.blood` loop counters). Ackermann has none and no
  trace was printed, so it runs entirely in baseline `jit.blood` code.
  LuaJIT starts from hot calls and forms an up-recursion loop. Either make
  baseline calls and returns cheaper, or let hot functions start traces
  (much more work). Changes to side traces cannot help here.
- **ray (0.56x):** no recording stopped for "recursion", so `RECURSE=1` is
  not shown to matter. Stops seen: "a long loop inside", "never equal",
  "return". LuaJIT also stitches through `string.char`/`io.write`, which
  `rec_string` does not record.
- **md5 (0.59x):** nothing stopped as "too long", so the 2000-instruction cap
  is not shown to matter. One recording stopped with "no room", one at a
  built-in function. Weaker low-32 folding is a guess.
- **coroutine-ring (0.56x):** no trace was printed. LuaJIT stitches around
  `coroutine.resume`/`yield`; O++ does not record them. O++ already switches
  in generated code (`Asm.switch_code`), so the lack of tracing across the
  switch is the thing to examine.
- **scimark-fft (0.71x):** stops seen: "a variable's type changes", "no such
  element", "a long loop inside". Weaker bounds-check and alias passes are a
  guess.
- **scimark-sor (0.94x):** not rechecked. Cross-iteration forwarding closed
  most of the gap.

Next, if continuing: measure before adding passes. Split each benchmark's
cycles between traces, baseline code, and runtime/GC with `perf`, then count
which stops recur at full input size. Start with recursive-ack, where the
cause is clearest. Keep LuaJIT-specific number/bit rules guarded by mode.

## Goal and working tree

Improve the weakest O++ results on https://oplusplus.org/#benchmarks
while preserving Lua semantics and benchmark output. Use the live rankings;
the `sum-file` and `revcomp` priorities in `TODO.md` were stale.

The changes below are uncommitted. Review `git diff -- lua tests` before
editing. Leave the existing `notes/status.md` and `TODO.md` alone. No
published results have been updated.

- `lua/trace.blood`: compare array offsets across loop iterations so a load
  can reuse a preceding load or store. An intervening store that might
  alias the read must still block forwarding. Allow one extra recursive
  level on side traces and link to compiled loops in callees.
- `lua/tcode.blood`: propagate low-32-bit demand through unchecked integer
  arithmetic and bit operations. Preserve full values for guards, snapshots
  and other consumers. Rebuild caller frames at nested trace links after
  checking stack and frame capacity.
- `lua/jit.blood`: reuse fixed recursive upvalues, specialize constant
  packed-list reads, compact call-frame setup, and reduce coroutine state
  copying. Machine-code exits restore deferred stack and frame metadata.
  Only apply inlined-prototype checks when `s.pasted_at(i) != 0`; removing
  this guard previously caused a bounds failure in `Gen.check_code`.
- `tests/calls.lua` and `tests/loops51.lua`: regression cases for recursive
  calls, packed lists, aliased array updates, signed bit results, nested
  methods, and coroutine transfers across garbage collections.

## Measurements and verification

Local profile-guided builds, pinned to CPU 4, median user CPU cycles.
Speedups compare the second round with the first optimized build.

| Benchmark | Second-round speedup | Final O++ speed relative to LuaJIT |
| --- | ---: | ---: |
| `scimark-sor` | 1.53× | 0.94× |
| `ray` | 1.06× | 0.56× |
| `scimark-fft` | 1.05× | 0.71× |
| `recursive-ack` | 1.00× | 0.64× |
| `md5` | 1.00× | 0.59× |
| `coroutine-ring` | 1.01× | 0.56× |

The first round improved `recursive-ack` by 18.9% and `md5` by 6.1%.
The second round produced no clear additional gain on either or on
`coroutine-ring`. Broader recursive inlining slowed `recursive-ack` and
was discarded. The retained recursive change targets side traces.

`out/stage-suite.log` ends in `all passed`: 66 Lua test passes, eager JIT,
real projects, Blood and C API checks. Of 4,200 fuzz cases, 4,198 matched
and two `mixed` cases timed out in the reference run. The optional rerun
was interrupted. Deterministic outputs matched the prior build across
both benchmark sets; `series` reports timing and was excluded from exact
comparison.

## Open issue and local artifacts

`euler14-bit` took about 3.5% more cycles (229.26M → 237.43M). The next
step, once approved, is a small isolated comparison using the existing
`out/opt-s5`, `out/opt-wide`, `out/opt-orig`, and `out/opt-flat` binaries.
These respectively represent the current changes, forced wide arithmetic,
the previous `jit.blood`, and the previous recursive recording limit.
Their comparison was interrupted. Verify artifact availability first.

- PGO binaries: `out/opt-base-src/out/opp` (original),
  `out/opt-new-src/out/opp` (first round), `out/opt-final-src/out/opp`
  (second round). These are snapshots; later edits require a fresh build.
- Local harness: `out/opt-cycles.py`. Benchmark arguments: `bench/luajit.sh`.
- LuaJIT reference: `references/luajit`, revision
  `b82d612fe6d4d9901e63cb9fb9d7ddd201b03180`. See `src/lj_opt_mem.c`,
  `lj_opt_narrow.c`, `lj_record.c`, `lj_trace.c`, and `vm_x64.dasc`.
- Use `~/.blood/toolchains/v0.0.22/blood`; the default pointed to v0.0.19.
  PGO builds used `localhost/opp-release` with Clang 22 and `bench/pgo.sh`.
