// cmp.mjs: the walk through Stint in two builds, side by side and frame for frame, as the page's clock is ours. Pictures into OUT/a and OUT/b; then diff.py OUT.
// env: URL URL_B (the same as URL if none) OFF=a|b|ab (programsAhead = false there) ENGINE CHROME SIZE PLACES OUT FRAMES (pictures a step) EACH (ms between them) STEPS=a,b
// CASE=walk|resize|lost FAIL=<n> (the nth program of the page can't be linked) LATE=<n> (a program is said to be done only when asked so often; what a dry
// pass left out is painted pink on side b).
import fs from 'node:fs'; import * as W from './stint_walk.mjs'; import {launch} from './programs.mjs'; const {SIZES} = W, here = import.meta.dirname;
const e = process.env, size = e.SIZE ?? 'phone', frames = +(e.FRAMES ?? 8);
const b = await launch(e.ENGINE ?? 'webkit', e.CHROME);
const errs = {a: [], b: []};
const open = async (id) => {
  const c = await b.newContext({...SIZES[size], serviceWorkers: 'block'}); const p = await c.newPage();
  p.on('pageerror', x => errs[id].push(String(x).slice(0, 200))); p.on('console', m => m.type() === 'error' && !/404|Failed to load/.test(m.text()) && errs[id].push(m.text().slice(0, 200)));
  await p.clock.install({time: new Date('2026-11-20T10:00:00')}); await p.clock.pauseAt(new Date('2026-11-20T10:00:01'));
  await p.addInitScript(({off, fail}) => { if (off) window.programsAhead = false;
    if (fail) { const G = WebGL2RenderingContext.prototype, ss = G.shaderSource; let n = 0, bad; G.shaderSource = function (s, t) { if (!bad && !/gl_Position/.test(t) && /vTransformedCoords|outputCoverage/.test(t) && ++n === fail) bad = t; if (t === bad) t = t.replace('void main() {', 'void main() { this is no shader;'); return ss.call(this, s, t); }; }
    const g = HTMLCanvasElement.prototype.getContext, o = OffscreenCanvas.prototype.getContext; const keep = function (f) { return function (...a) { const c = f.apply(this, a); if (/webgl/.test(a[0])) window.GLS = [...(window.GLS ?? []), c]; return c; }; }; HTMLCanvasElement.prototype.getContext = keep(g); OffscreenCanvas.prototype.getContext = keep(o);
    Object.defineProperty(Event.prototype, 'timeStamp', {get() { return performance.now(); }});
    addEventListener('flutter-first-frame', () => { window.first = 1; window.firstAt = performance.now(); }); }, {off: !!e.OFF?.includes(id), fail: +(e.FAIL ?? 0)});
  if (id === 'b' && e.LATE) { await p.addInitScript(n => { window.LATE = n; }, +e.LATE); await p.addInitScript({path: here + '/leftout.js'}); }
  // SHIFT=0,15: the second page is loaded that many ms later by its own clock.
  const late = +(e.SHIFT ?? '0,0').split(',')['ab'.indexOf(id)]; if (late) await p.clock.runFor(late);
  await p.goto(id === 'b' && e.URL_B || e.URL); return p;
};
const both = await Promise.all([open('a'), open('b')]); let k = 0;
// Both loaded at the same moment of their own clocks, or what the app does by the clock is a tick apart later on.
const born = () => Promise.all(both.map(p => p.evaluate(() => [Math.round(performance.now()), Date.now()].join())));
if (!e.SHIFT) for (let i = 0; i < 20; i++) { const [x, y] = await born(); if (Math.abs(parseInt(x) - parseInt(y)) <= 4) break; if (i === 19) console.log('NOT IN STEP', x, y); await Promise.all(both.map(p => p.goto('about:blank'))); await Promise.all(both.map((p, i) => p.goto(i && e.URL_B || e.URL))); }
// All that loads does so while the clock stands; from there on both get the same ticks, so that what the page does by the clock is the same in both.
for (let i = 0; i < 600; i++) { const there = await Promise.all(both.map(p => p.evaluate(() => window.first))); if (there.every(x => x)) break; await new Promise(r => setTimeout(r, i % 10 ? 100 : 1500)); await Promise.all(both.map(p => p.clock.runFor(20))); }
for (const id of ['a', 'b']) fs.mkdirSync(e.OUT + '/' + id, {recursive: true});
const run = async (ms) => { await Promise.all(both.map(async p => { await p.clock.runFor(ms); await p.evaluate(() => new Promise(r => queueMicrotask(() => r()))); })); };
const shoot = async (name) => { const f = String(k++).padStart(3, '0') + '_' + name.replace(/ /g, '_') + '.png'; await Promise.all(both.map((p, i) => p.screenshot({path: e.OUT + '/' + 'ab'[i] + '/' + f, animations: 'allow', caret: 'initial'}))); };
const settle = async (ms) => { for (let t = 0; t < ms; t += 100) await run(100); };
const real = ms => new Promise(r => setTimeout(r, ms));
const places = JSON.parse(fs.readFileSync(e.PLACES ?? here + '/places_' + size + '.json')); const only = e.STEPS?.split(',');
// Both at one time from here on, and the app's own clock, which counts seconds, stopped.
await settle(3000); await real(1500); await Promise.all(both.map(p => p.clock.pauseAt(new Date('2026-11-20T10:02:00')))); await settle(1000);
if (e.STOP !== '0') { const s = places['timer stopped']; await Promise.all(both.map(p => size === 'phone' ? p.touchscreen.tap(s.x, s.y) : p.mouse.click(s.x, s.y))); await settle(3000); }
await Promise.all(both.map(p => p.clock.pauseAt(new Date('2026-11-20T10:03:00')))); await settle(1000);
// Both on the same part of a frame's 16 ms from here on (PHASE=5,10 for two that aren't: then each picture after an odd number of steps is a frame apart).
const want = (e.PHASE ?? '4,4').split(',').map(Number), nows = await Promise.all(both.map(p => p.evaluate(() => Math.round(performance.now())))), top = Math.ceil(Math.max(...nows) / 16) * 16; await Promise.all(both.map((p, i) => p.clock.runFor(top + want[i] - nows[i] || 16)));
if (e.EXTRA) { const x = e.EXTRA.split(',').map(Number); await Promise.all(both.map((p, i) => x[i] ? p.clock.runFor(x[i]) : 0)); }
const phase = await Promise.all(both.map(p => p.evaluate(() => new Promise(r => { const t = performance.now(), d = Date.now() % 100000; r([t, d, window.firstAt, t % 16]); })))); await shoot('start');
const step = async (n) => { const at = places[n]; if (!at?.x) return; await Promise.all(both.map(p => size === 'phone' ? p.touchscreen.tap(at.x, at.y) : p.mouse.click(at.x, at.y))); for (let i = 0; i < frames; i++) { await run(+(e.EACH ?? 40)); await shoot(n + '_' + i); } await settle(1200); await shoot(n + '_rest'); };
const list = Object.keys(places).filter(n => places[n].x && (!only || only.includes(n)) && !/^timer/.test(n));
if (e.CASE === 'resize') { await step(list[0]); for (const [w, h] of [[500, 780], [780, 402], [402, 780]]) { await Promise.all(both.map(p => p.setViewportSize({width: w, height: h}))); await settle(600); await shoot('size_' + w); } await step(list[1]); }
else if (e.CASE === 'lost') { await step(list[0]); await Promise.all(both.map(p => p.evaluate(() => { for (const g of window.GLS) g.getExtension('WEBGL_lose_context')?.loseContext(); }))); await real(500); await settle(3000); await real(500); await settle(1000); await shoot('after_loss'); await step(list[1]); await step(list[2]); }
else for (const n of list) await step(n);
console.log('phase ' + JSON.stringify(phase), 'at the end ' + JSON.stringify(await Promise.all(both.map(p => p.evaluate(() => [performance.now(), Date.now() % 100000])))));
console.log('pictures', k, 'errors today', errs.a.length, errs.a.slice(0, 3), 'layer', errs.b.length, errs.b.slice(0, 3)); console.log(JSON.stringify(await both[1].evaluate(() => window.programsAhead && {...window.programsAhead, leftOut: window.LEFT, leftOnPage: window.FAULTS?.length})));
await b.close();
