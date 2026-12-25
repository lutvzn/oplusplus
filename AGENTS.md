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

## Hypothesis: why LuaJIT is faster

Verified from `references/luajit` and small bounded trace dumps (`ray 2 16`,
`md5 2`, `scimark-sor 5`, `scimark-fft 2`, `recursive-ack 9`,
`coroutine-ring 200000`; no O++ build or edits). LuaJIT's lead is not FFI or
skipped work; it comes from a more complete trace compiler.

LuaJIT runs recording through DCE, loop copy-substitution, split, sink and
assembly (`lj_trace.c:725`). `lj_opt_fold.c` supplies constant folding,
algebraic rules, reassociation, conversion folding, CSE and array-bounds
check elimination; `lj_opt_mem.c` does table/array alias analysis, load/store
forwarding and dead-store elimination; `lj_opt_loop.c` hoists loop invariants
and forwards across iterations; `lj_opt_narrow.c` narrows and back-propagates
32-bit demand; `lj_asm.c` does trace-wide register allocation and operand
fusion. O++ has a smaller ad-hoc subset in `Trace.emit`, `Trace.lives`,
`Out.one` and `places`.

Working hypotheses for the weakest results:

- **Ray (0.56x):** recursive BVH method/table traversal. LuaJIT produces many
  specialized traces and side traces with inlined field/method/array
  operations, allows deeper recursive call unrolling, and records/stitches the
  outer pixel loop through `string.char` and `io.write`. O++ caps recursion
  (`RECURSE=1`, `trace.blood:139,2084`), lacks LuaJIT's down/up recursion
  trace-loop links, has weaker table alias/disambiguation, caps side-trace
  depth at 8, and does not record `string.char`/`io.write` (`rec_string` only
  covers len/lower/upper/reverse/rep/byte/sub).
- **recursive-ack (0.64x):** LuaJIT trace 2 is an `up-recursion` loop
  (`check_call_unroll`, `recunroll=2`, `IR_RETF`, `TAILREC`/`UPREC`/`DOWNREC`
  links). O++ records nested call levels instead of forming recursion-loop
  traces, so per-call return work remains.
- **md5 (0.59x):** LuaJIT side trace 8 records all 64 transform rounds as one
  961-IR trace with 32-bit bit operations, narrowing and folding (limit 4000
  IR instructions). O++ has only partial low-32 demand/folding rules and a
  2000-instruction cap, leaving extra conversions, guards or spills, or
  aborting the long trace.
- **coroutine-ring (0.56x):** LuaJIT stitches `coroutine.create`/`resume`/
  `yield` calls and implements resume/yield in VM assembly (`recff_stitch`,
  `vm_x64.dasc`). `Trace.rec_call` in O++ does not record resume/yield, so
  those loops run in baseline `jit.blood` code while `Asm.switch_code` builds
  frames and synchronizes VM/thread state per switch.
- **scimark-fft (0.71x):** LuaJIT's 17 compact traces use bounds-check
  elimination, invariant hoisting, load/store forwarding and fused array
  addressing. O++ has less complete alias/fold/ABC elimination and simpler
  codegen, causing extra guards, address work or spills.
- **scimark-sor (0.94x):** nearly closed by O++'s cross-iteration forwarding;
  remaining gap is likely guards, folding and register/codegen quality rather
  than a missing algorithm.

Priorities if continuing: strengthen mode-neutral trace optimizer passes
(folding, alias analysis, ABC/overflow elimination, memory forwarding,
register/codegen fusion), then recursion trace-loop links, then trace
coverage/stitching for built-ins and coroutine calls. Keep LuaJIT-specific
number/bit rules guarded by mode.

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
