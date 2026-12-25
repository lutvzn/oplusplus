# Where things stand

Last updated on 25 December 2026. Replace this page when it's out of date, instead of adding to it.

## Now

- **Newest release: 0.3.** It has [known mistakes](https://oplusplus.org/docs/limits/#mistakes-in-release-03) that the source code doesn't have any more, so 0.4 should come soon.
- **0.4 is written but not published.** `cli/main.blood` already says 0.4. It will have LuaJIT mode and the first programs for Windows and Intel Macs.
- **Speed against LuaJIT**, typical (median): 1.29 times as fast on our 24 benchmarks, 0.88 times on LuaJIT's 29, where O++ is behind in 22.

## Next

See [`TODO.md`](../TODO.md).

## Smaller things that are known

- Building LuaJIT's `string.buffer` contents piece by piece is much slower than in LuaJIT.
- Arithmetic on `ffi` pointers isn't compiled, which makes one test of LPegLJ about 20 times slower than in LuaJIT.
- `--lua51` passes extra arguments of `xpcall` on, as LuaJIT does. Real Lua 5.1 doesn't.
- After a stack overflow, O++ stops one call deeper than standard Lua.

## Not tested

Windows 10 and 11 themselves (GitHub has Windows Server 2025), a real processor without AVX2 (only emulated), and the playground in Firefox, Safari and on phones.

## Put off

ARM processors, since there is no hardware to test on. More plans are in the [documentation](../website/src/content/docs/docs/dev/plans.md).
