# For other projects

Problems found in software that O++ builds on or is compared with, kept so that they can be reported, or fixed, later. Nobody has written to these projects about them yet, unless an entry says so.

An entry needs: the version, what happens and what should, the shortest program that shows it, numbers, what is known of the cause and what is a guess, and a fix or a way around it. Search the project's issues first, closed ones too, and add to one that is there instead of opening another. Try it again with the newest version before reporting. Someone reads the text before it is sent.

| Project | Problem | State |
|---|---|---|
| LuaJIT | [Tables filled from several results get a chain of traces](#luajit-tables-filled-from-several-results-get-a-chain-of-traces) | probably [#606](https://github.com/LuaJIT/LuaJIT/issues/606), open; a comment could add to it |
| Blood | [A list that grows past 32 MB is copied](#blood-a-list-that-grows-past-32-mb-is-copied) | not reported; [#6020](https://github.com/anomalyco/blood/issues/6020), open, is about the same setting |
| Blood | [Code for Intel Macs doesn't compile in pieces](#blood-code-for-intel-macs-doesnt-compile-in-pieces) | not reported; no short program yet |

## LuaJIT: tables filled from several results get a chain of traces

Version: `b82d612f` (28 November 2026, the newest on 25 December), x86-64 Linux.

**What happens.** The lexer of [Penlight](https://github.com/lunarmodules/Penlight) (`edd8e20`) has `local findres = {strfind(s,pat,idx)}` in a loop. LuaJIT compiles that line again and again, each trace from exit 0 of the one before. `bench/programs/lib_penlight.lua`, one run each:

| | Time |
|---|---:|
| as it is | 563 ms |
| `-joff` | 61 ms |
| `-Omaxside=0` | 72 ms |
| `-Ominstitch=1000` | 64 ms |

With the collector stopped, three passes of the lexer over one file allocate 227 MB, and 8 MB with `-joff`. The profiler has 72% of the time in the collector.

**Short program.** It shows the chain and twice the memory (111 MB, 61 with `-joff`), but only 1.35 times the time. The one in #606, with `{...}`, still makes about 100 traces.

```lua
local find = string.find
local pats = { "^(%d)(%d)", "^(b)(c)(d)", "^(a)(b)(c)" }
local function scan()
  for _, p in ipairs(pats) do
    local t = { find("abcdefgh", p) }
    if t[1] then return t end
  end
end
collectgarbage("stop")
local mem, c, n = collectgarbage("count"), os.clock(), 0
for i = 1, 200000 do n = n + #scan() end
print(n, os.clock() - c, collectgarbage("count") - mem)
```

**Cause.** From the comments in #606: `rec_tsetm` in `src/lj_record.c` stores the results one by one, but looks at the same unchanged table for each. For those past its first size it records a check of the length that always fails, and each failure starts another trace. That this is what happens to Penlight is a guess: the pattern is the same, and each trace makes a table before it leaves, which would explain the memory.

**Fix.** Not tried. Either `rec_tsetm` lets the table grow while it records, or the table is made with room for all results, whose number is known by then. The optimization that does the second (`LUAJIT_ENABLE_TABLE_BUMP`) is off because it is broken; #606 has a proposal for one of its bugs.

**New for #606:** a real program that gets 9 times as slow, that `string.find` does it too, and the way around it.

## Blood: a list that grows past 32 MB is copied

Version: measured with 0.0.22. 0.0.23 still changes the setting, according to #6020. Linux with glibc.

**What happens.** With the first large block the runtime sets glibc's `M_MMAP_THRESHOLD` to 32 MB. Blocks up to that size are then in the heap, so a list that grows from 32 to 64 MB is copied, with both there at once. With glibc's own threshold, which adapts, `realloc` moves the pages. For LuaJIT's `array3d` benchmark: 54.4 ms and 98 MB as it is, 42.7 ms and 66 MB with glibc's.

**Way around it.** The runtime leaves the setting alone if `GLIBC_TUNABLES` is there: `opp_s_keep_malloc` in `native/sys.c`.

**Fix.** Leave glibc's threshold alone, or let a program say so. Fixed ones were worse here: with 1 MB, lists that come and go took 1.9 times as long. With glibc's, making and dropping lists of a million elements took 8 to 15% longer, so there is a price.

**Missing:** a short program in Blood. #6020 is about a program's own setting that is overwritten; the same change could solve both.

## Blood: code for Intel Macs doesn't compile in pieces

Version: 0.0.23.

**What happens.** What Blood makes for Intel Macs has references between its pieces that clang refuses.

**Way around it.** Join the pieces into one module first: `tests/cross.sh`.

**Missing:** a short program, clang's message, and the cause.
