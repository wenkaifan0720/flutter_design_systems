// check.js: in every page, first of all. Is the browser's script compiler on? The same sums by script and by WebAssembly as in phone2/speed.js: about 160 and 33 ms with it. Without it a tenth of the sum is taken, times ten.
window.CHECK = (() => { const now = () => performance.now(), done = [];
  const sum = n => { let x = 0; for (let k = 0; k < n; k++) x = (x * 31 + k) | 0; return x; };
  const bytes = new Uint8Array([0,97,115,109,1,0,0,0,1,6,1,96,1,127,1,127,3,2,1,0,7,5,1,1,115,0,0,10,33,1,31,1,2,127,3,64,32,1,65,31,108,32,2,106,33,1,32,2,65,1,106,34,2,32,0,73,13,0,11,32,1,11]);
  const time = f => { for (let k = 0; k < 40; k++) f(2000); let s = now(); f(3e6); const t = now() - s; if (t > 120) return Math.round(t * 10); s = now(); f(3e7); return Math.round(now() - s); };
  return {done, run(when) { const at = now(); let w = null; try { w = new WebAssembly.Instance(new WebAssembly.Module(bytes)).exports.s; } catch {} const r = {when, at: Math.round(at), jsMs: time(sum), wasmMs: w ? time(w) : null}; r.took = Math.round(now() - at); r.on = r.jsMs < 800 && r.wasmMs != null && r.wasmMs < 300; done.push(r); return r; }}; })();
CHECK.run('start');
