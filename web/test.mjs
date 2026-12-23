// Runs programs in the built playground module: node web/test.mjs, after web/build.sh.
import assert from 'node:assert';
import { readFileSync } from 'node:fs';
const site = new URL('../website/public/', import.meta.url);
const module = new WebAssembly.Module(readFileSync(new URL('opp.wasm', site)));
let out, code;
globalThis.postMessage = m => { for (const [fd, s] of m.out ?? []) out[fd] += s; code = m.code ?? code; };
(0, eval)(readFileSync(new URL('playground.js', site), 'utf8').replace('onmessage =', 'globalThis.onmessage ='));
async function run(source) { out = { 1: '', 2: '' }; await onmessage({ data: { module, source } }); return [code, out[1], out[2]]; }

assert.deepEqual(await run('print("é", 7 // 2, 2 ^ 10)'), [0, 'é\t3\t1024.0\n', '']);
assert.match((await run('local x x.y = 1'))[2], /^playground:1: attempt to index a nil value/);
assert.equal((await run('os.exit(3)'))[0], 3);
assert.match((await run('while true do print(("x"):rep(99)) end'))[2], /too much output/);
assert.equal((await run('local function g() return (("x"):gsub("x", g)) end print(pcall(g))'))[1], 'false\tC stack overflow\n');
console.log('playground ok');
