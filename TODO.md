# To do

In this order. Background is in [`notes/status.md`](notes/status.md).

- [ ] **Find out why `gc` got 15% slower** (and `trees` 4%). It came with the change that lets a compiled loop go on inside a function's machine code (`framed` in `lua/tcode.blood`). Check first whether it is the change itself or only how the tuned build turned out.
- [ ] **Release 0.4**
  - [ ] Rebuild the downloads for Linux, Windows and Intel Macs. The ones built before 25 December have the `nan` bug and must not be published.
  - [ ] Test them, and add the `nan` fix and the new benchmark numbers to the release notes.
  - [ ] Look at them together before publishing.
  - [ ] Publish, then update the README, install page, website and article.
- [ ] **Compile loops that read files line by line** (`io.lines()`, `gmatch`). The slowest benchmark against LuaJIT, `sum-file` (0.49x), needs this.
- [ ] **Other benchmarks far behind LuaJIT:** `ray` 0.53x, `revcomp` 0.54x, `md5` 0.55x, `recursive-ack` 0.55x, `coroutine-ring` 0.56x, `scimark-sor` 0.62x.
