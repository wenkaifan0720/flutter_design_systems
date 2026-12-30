// ft.mjs: one first visit (every shader's text is made new, so that no cache of the browser's or the system's has it) and the longest gap between two
// frames in each step of the walk through Stint.
// env: URL, and further ENGINE=webkit|chromium, CHROME=<a full Chrome>, SIZE=phone|desktop, PLACES=<json>, OFF=1 (programsAhead = false), STEPS=a,b,..|none,
// WAIT=<ms before the first touch>|done, REST=<ms a step>, OUT=<json>, SHOTS=<dir>, SALT=0 for none, AT_ONCE=<programs at a time>, SLOW=1 (which calls keep the page).
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path';
import {walk, SIZES} from './stint_walk.mjs'; import {launch} from './programs.mjs';
const e = process.env, size = e.SIZE ?? 'phone', here = import.meta.dirname;
const b = await launch(e.ENGINE ?? 'webkit', e.CHROME);
const c = await b.newContext({...SIZES[size], serviceWorkers: 'block'}); const p = await c.newPage(); const errors = [];
p.on('pageerror', x => errors.push(String(x).slice(0, 300))); p.on('console', m => m.type() === 'error' && !/404|Failed to load/.test(m.text()) && errors.push(m.text().slice(0, 300)));
await p.addInitScript(({salt, off, slow}) => {
  if (off) window.programsAhead = false;
  const T = window.T = {links: [], gaps: [], marks: [], shown: [], many: [], count: 0, first: 0, lost: 0, slow: []};
  addEventListener('flutter-first-frame', () => { T.first = performance.now(); });
  const G = WebGL2RenderingContext.prototype;
  if (salt) { const ss = G.shaderSource; G.shaderSource = function (sh, s) {
    const k = s.lastIndexOf('}');
    if (/gl_Position/.test(s)) s = s.slice(0, k) + 'if(gl_Position.x<-' + salt + '.5e6){gl_Position.x=0.;}}';
    else { const n = (s.match(/out\s+(?:\w+\s+)?vec4\s+(\w+)/) ?? [])[1]; if (n) s = s.slice(0, k) + 'if(gl_FragCoord.x<-' + salt + '.5){' + n + '=vec4(0.5);}}'; }
    return ss.call(this, sh, s); }; }
  if (slow) for (const n of Object.getOwnPropertyNames(G)) { const d = Object.getOwnPropertyDescriptor(G, n); if (typeof d.value !== 'function' || n === 'constructor') continue; const f = d.value; G[n] = function (...a) { const t = performance.now(), x = f.apply(this, a), ms = performance.now() - t; if (ms >= 4) T.slow.push([n, Math.round(t), Math.round(ms)]); return x; }; }
  const lp = G.linkProgram; G.linkProgram = function (x) { T.links.push(Math.round(performance.now())); return lp.call(this, x); };
  for (const n of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements']) { const f = G[n]; G[n] = function (...a) { T.count++; return f.apply(this, a); }; }
  for (const C of [HTMLCanvasElement, OffscreenCanvas]) { const get = C.prototype.getContext; C.prototype.getContext = function (...a) { const c = get.apply(this, a); if (/webgl/.test(a[0]) && !this.heard) { this.heard = true; this.addEventListener('webglcontextlost', () => { T.lost++; }); } return c; }; }
  // Every picture the page is given, and how many draws it is made of: the first of more than 40 is the first page.
  const show = ImageBitmapRenderingContext.prototype.transferFromImageBitmap; ImageBitmapRenderingContext.prototype.transferFromImageBitmap = function (m) { T.shown.push(Math.round(performance.now())); T.many.push(T.count); T.count = 0; return show.call(this, m); };
  let last = performance.now(); const tick = () => { const t = performance.now(); if (t - last > 25) T.gaps.push([Math.round(last), Math.round(t - last)]); if (!T.through && window.programsAhead?.through) T.through = Math.round(t); last = t; requestAnimationFrame(tick); }; requestAnimationFrame(tick);
  window.mark = n => T.marks.push([n, Math.round(performance.now())]);
}, {salt: e.SALT === '0' ? 0 : 1000 + Math.floor(Math.random() * 8e6), off: !!e.OFF, slow: !!e.SLOW});
if (e.AT_ONCE) await p.addInitScript(n => { let v; Object.defineProperty(window, 'programsAhead', {configurable: true, get: () => v, set(x) { v = x; if (x && typeof x === 'object') Object.defineProperty(x, 'atOnce', {get: () => n, set() {}}); }}); }, +e.AT_ONCE);
await p.goto(e.URL); await p.waitForFunction(() => window.T.first && window.T.shown.length, null, {timeout: 90000});
// Until all programs are there. Without the layer nothing says so: then until none has come for five seconds.
if (e.WAIT === 'done') { await p.waitForFunction(() => window.programsAhead?.through || !window.programsAhead?.on && performance.now() - window.T.links.at(-1) > 5000, null, {timeout: 120000, polling: 100}); await p.waitForTimeout(1500); } else await p.waitForTimeout(+(e.WAIT ?? 2500));
const places = JSON.parse(fs.readFileSync(e.PLACES ?? path.join(here, 'places_' + size + '.json'))); if (e.SHOTS) fs.mkdirSync(e.SHOTS, {recursive: true}); let i = 0;
if (e.STEPS !== 'none') await walk(p, {places, size, rest: +(e.REST ?? 1400), only: e.STEPS?.split(','), before: n => p.evaluate(n => mark(n), n), after: async n => { if (e.SHOTS) await p.screenshot({path: path.join(e.SHOTS, String(i++).padStart(2, '0') + '_' + n.replace(/ /g, '_') + '.png')}); }});
await p.evaluate(() => mark('end')); const T = await p.evaluate(() => ({...window.T, layer: window.programsAhead && {...window.programsAhead}}));
const gapsIn = (a, z) => T.gaps.filter(([t, m]) => t + m > a && t < z).map(([, m]) => m);
const still = (a, z) => { const s = [a, ...T.shown.filter(t => t > a && t < Math.min(z, a + 700))]; return Math.max(0, ...s.slice(1).map((t, i) => t - s[i])); };
const steps = T.marks.slice(0, -1).map(([n, a], k) => { const z = T.marks[k + 1][1]; return [n, Math.max(0, ...gapsIn(a, z)), T.links.filter(t => t >= a && t < z).length, still(a, z)]; });
if (e.OUT) fs.writeFileSync(e.OUT, JSON.stringify(T));
console.log([e.NAME ?? '', e.ENGINE ?? 'webkit', size, T.layer?.on ? 'LAYER' : 'no layer', 'load', os.loadavg()[0].toFixed(0)].join(' '), '| first page', T.shown[T.many.findIndex(n => n > 40)] ?? -1, 'ms | longest standstill before a touch', Math.max(0, ...gapsIn(T.shown[0], T.marks[0][1])), '| programs', T.links.length, T.through ? '| all there at ' + T.through : '', T.lost ? '| CONTEXTS LOST ' + T.lost : '', T.layer?.aside ? '| STEPPED ASIDE: ' + T.layer.aside : '', errors.length ? '| ERRORS ' + errors.slice(0, 3).join(' // ') : '');
if (steps.length) console.log('  gap/longest without a picture(programs that came): ' + steps.map(([n, g, l, s]) => n + ' ' + g + '/' + s + (l ? '(' + l + ')' : '')).join(', '));
await b.close();
