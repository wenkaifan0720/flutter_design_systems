// leftout.js: an init script that goes in before the layer. Where the layer leaves out a draw it paints that whole picture loud pink, so that anything the page
// ever takes from it is to be seen; and a draw left out while the canvas has any size but the warm-up's is noted in window.FAULTS.
// window.LATE: a program is said to be done only after it was asked that many times.
(() => {
  const P = WebGL2RenderingContext.prototype, r = {}; for (const n of Object.getOwnPropertyNames(P)) { const d = Object.getOwnPropertyDescriptor(P, n); if (typeof d.value === 'function' && n !== 'constructor') r[n] = d.value; }
  const F = window.FAULTS = [], asked = new WeakMap(), size = new WeakMap(); window.LEFT = 0;
  P.shaderSource = function (s, t) { size.set(s, t.length); return r.shaderSource.call(this, s, t); }; P.attachShader = function (p, s) { size.set(p, size.get(s)); return r.attachShader.call(this, p, s); };
  const told = (g, said) => { window.LEFT++; if (g.canvas.width !== 1 || g.canvas.height !== 3) F.push(['A DRAW OF THE PAGE LEFT OUT', size.get(said), g.canvas.width + 'x' + g.canvas.height, performance.now()]);
    const color = r.getParameter.call(g, g.COLOR_CLEAR_VALUE), mask = r.getParameter.call(g, g.COLOR_WRITEMASK), cut = r.isEnabled.call(g, g.SCISSOR_TEST);
    if (cut) r.disable.call(g, g.SCISSOR_TEST); r.colorMask.call(g, true, true, true, true); r.clearColor.call(g, 1, 0, 1, 1); r.clear.call(g, g.COLOR_BUFFER_BIT); r.clearColor.call(g, ...color); r.colorMask.call(g, ...mask); if (cut) r.enable.call(g, g.SCISSOR_TEST); };
  let ahead; Object.defineProperty(window, 'programsAhead', {configurable: true, get: () => ahead, set(v) { ahead = v; if (v && typeof v === 'object') v.onLeftOut = told; }});
  P.getProgramParameter = function (p, n) { const v = r.getProgramParameter.call(this, p, n); if (n !== 0x91B1 || !window.LATE) return v; const k = (asked.get(p) ?? 0) + 1; asked.set(p, k); return v && k > window.LATE; };
})();
