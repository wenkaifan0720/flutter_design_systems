// harness.mjs <url> <out.json> [size] [numbers]: which programs, blends and targets each drawing of the small app takes.
import fs from 'node:fs'; import {launch} from './programs.mjs'; import {SIZES} from './stint_walk.mjs';
const [url, out, size = 'phone', only] = process.argv.slice(2); const b = await launch('webkit'); const c = await b.newContext({...SIZES[size], serviceWorkers: 'block'}); const p = await c.newPage(); p.on('pageerror', e => console.log('ERROR', String(e).slice(0, 300)));
await p.addInitScript(() => { const G = WebGL2RenderingContext.prototype, r = {}; for (const n of Object.getOwnPropertyNames(G)) { const d = Object.getOwnPropertyDescriptor(G, n); if (typeof d.value === 'function' && n !== 'constructor') r[n] = d.value; }
  const text = new WeakMap(), of = new WeakMap(), key = new WeakMap(), texts = window.texts = [], by = window.by = {}; let cur = -1;
  G.shaderSource = function (s, t) { text.set(s, t); return r.shaderSource.call(this, s, t); };
  G.attachShader = function (pr, s) { const a = of.get(pr) ?? ['', '']; a[r.getShaderParameter.call(this, s, this.SHADER_TYPE) === this.VERTEX_SHADER ? 0 : 1] = text.get(s); of.set(pr, a); return r.attachShader.call(this, pr, s); };
  G.linkProgram = function (pr) { const k = of.get(pr).join('//'); let i = texts.indexOf(k); if (i < 0) i = texts.push(k) - 1; key.set(pr, i); return r.linkProgram.call(this, pr); };
  G.useProgram = function (pr) { cur = pr ? key.get(pr) : -1; return r.useProgram.call(this, pr); };
  for (const n of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements']) G[n] = function (...a) { const g = this, q = w => r.getParameter.call(g, g[w]); const st = [cur, q('BLEND') ? [q('BLEND_SRC_RGB'), q('BLEND_DST_RGB'), q('BLEND_EQUATION_RGB')].join('/') : 'none', [q('RED_BITS'), q('ALPHA_BITS'), q('STENCIL_BITS'), q('SAMPLES')].join('/')].join('#'); (by[window._warming ?? -1] ??= new Set()).add(st); return r[n].apply(this, a); };
});
if (only) await p.addInitScript(o => { window._only = o; }, only); await p.goto(url); await p.waitForFunction(() => window._done, null, {timeout: 500000, polling: 300});
const r = await p.evaluate(() => ({texts: window.texts, names: window._names, by: Object.fromEntries(Object.entries(window.by).map(([k, v]) => [k, [...v]]))})); fs.writeFileSync(out, JSON.stringify(r)); console.log(r.names.length, 'drawings', r.texts.length, 'programs'); await b.close();
