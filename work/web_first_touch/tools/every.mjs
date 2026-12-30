// every.mjs <base a> <base b> <out dir> [jobs]: every example of Liquid Glass's component pages in two builds, side by side on one clock of ours: opened, pressed.
// Needs case d built by build_case.sh: the list of the examples is made with it.
// env: OFF=a|b|ab (programsAhead = false there) LATE=<n> (see leftout.js) FROM TO (part of the list) DARK=1. The pictures that differ stay in <out dir>.
import fs from 'node:fs'; import {launch} from './programs.mjs'; const here = import.meta.dirname;
const [base, baseB, out, jobs = '2'] = process.argv.slice(2), e = process.env; fs.mkdirSync(out, {recursive: true});
const list = [...fs.readFileSync(here + '/work/d/site/examples/lib/generated/liquid_glass.dart', 'utf8').matchAll(/^ {4}'([\w-]+\/[\w-]+)':/gm)].map(m => m[1]).slice(+(e.FROM ?? 0), +(e.TO ?? 999));
const b = await launch('webkit'); let next = 0; const all = [], real = ms => new Promise(r => setTimeout(r, ms));
const find = () => [...document.querySelectorAll('flt-semantics, input, textarea')].filter(n => n.matches('input,textarea') || n.hasAttribute('flt-tappable') || /^(button|tab|checkbox|switch|menuitem|radio|option|link|combobox|slider)$/.test(n.getAttribute('role') ?? '')).map(n => { const r = n.getBoundingClientRect(); return {x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2), w: r.width, h: r.height, said: (n.getAttribute('role') ?? n.localName) + ':' + (n.getAttribute('aria-label') || n.textContent || '').slice(0, 24)}; }).filter(o => o.w > 3 && o.h > 3 && o.x > 0 && o.y > 0 && o.x < innerWidth && o.y < innerHeight);
const one = async (id, dark) => {
  const errs = [], open = async (layer) => { const c = await b.newContext({viewport: {width: 402, height: 640}, deviceScaleFactor: 2, isMobile: true, hasTouch: true, serviceWorkers: 'block'}), p = await c.newPage(); p.on('console', m => layer && m.type() === 'error' && !/404|Failed to load/.test(m.text()) && errs.push(m.text().slice(0, 160)));
    await p.clock.install({time: new Date('2026-11-20T10:00:00')}); await p.clock.pauseAt(new Date('2026-11-20T10:00:01'));
    await p.addInitScript(({off, late, layer}) => { if (off) window.programsAhead = false; if (layer && late) window.LATE = late; Object.defineProperty(Event.prototype, 'timeStamp', {get() { return performance.now(); }}); addEventListener('flutter-first-frame', () => { window.first = 1; }); }, {off: !!e.OFF?.includes(layer ? 'b' : 'a'), late: +(e.LATE ?? 0), layer});
    if (layer && e.LATE) await p.addInitScript({path: here + '/leftout.js'});
    await p.goto((layer ? baseB : base) + '?a11y=1#/liquid_glass/' + id + '?theme=' + (dark ? 'night' : 'day') + '&device=phone'); return p; };
  const row = {id, dark, pictures: 0, differ: []}; let both = [];
  try {
    both = await Promise.all([open(false), open(true)]); const run = ms => Promise.all(both.map(p => p.clock.runFor(ms))), settle = async ms => { for (let t = 0; t < ms; t += 100) await run(100); };
    for (let i = 0; i < 300; i++) { if ((await Promise.all(both.map(p => p.evaluate(() => window.first)))).every(x => x)) break; await real(i % 10 ? 60 : 700); await run(20); }
    // The warm-up, to its end in both.
    for (let i = 0; i < 400; i++) { if ((await Promise.all(both.map(p => p.evaluate(() => !window.programsAhead?.on || window.programsAhead.through)))).every(x => x)) break; await run(100); if (i % 5 === 0) await real(20); }
    row.warm = await both[1].evaluate(() => !!window.programsAhead?.through); await Promise.all(both.map(p => p.clock.pauseAt(new Date('2026-11-20T10:05:00')))); await Promise.all(both.map(async p => { const d = Math.round(await p.evaluate(() => performance.now() % 16)); if (d !== 4) await p.clock.runFor((4 - d + 32) % 16); })); await settle(600);
    const shoot = async n => { const [x, y] = await Promise.all(both.map(p => p.screenshot({animations: 'allow', caret: 'initial'}))); row.pictures++; if (!x.equals(y)) { const f = id.replace('/', '_') + (dark ? '_dark' : '') + '_' + n; row.differ.push(n); fs.writeFileSync(out + '/' + f + '_a.png', x); fs.writeFileSync(out + '/' + f + '_b.png', y); } };
    await shoot('rest'); const seen = new Set();
    for (let i = 0; i < 6; i++) { const o = (await both[0].evaluate(find)).find(o => !seen.has(o.said)); if (!o) break; seen.add(o.said); await Promise.all(both.map(p => p.evaluate(s => { window.step = s; }, o.said))); await Promise.all(both.map(p => p.touchscreen.tap(o.x, o.y))); await run(40); await shoot(i + '_a'); await run(80); await shoot(i + '_b'); await settle(1000); await shoot(i + '_c'); if (i === 4) await Promise.all(both.map(p => p.keyboard.press('Escape'))); }
    Object.assign(row, await both[1].evaluate(() => ({faults: window.FAULTS, left: window.LEFT, layer: {...window.programsAhead}})));
  } catch (x) { row.error = String(x).slice(0, 200); } finally { row.errs = errs.slice(0, 3); all.push(row); await Promise.all(both.map(p => p.context().close().catch(() => {}))); }
};
const work = list.map((id, i) => [id, e.DARK ? true : false]);
await Promise.all(Array.from({length: +jobs}, async () => { while (next < work.length) await one(...work[next++]); }));
fs.writeFileSync(out + '/result.json', JSON.stringify(all)); const sum = f => all.reduce((a, x) => a + (f(x) || 0), 0);
console.log(all.length, 'pages,', sum(x => x.pictures), 'pictures,', sum(x => x.differ.length), 'differ in', all.filter(x => x.differ.length).length, 'pages; left out', sum(x => x.left), 'faults', sum(x => x.faults?.length), 'stepped aside', all.filter(x => x.layer?.aside).length, 'errors', all.filter(x => x.error || x.errs.length).length, 'warm-up not through', all.filter(x => x.layer?.on && !x.warm).length);
for (const x of all.filter(x => x.differ.length || x.faults?.length || x.error || x.errs.length).slice(0, 25)) console.log(x.id, x.differ.join(' '), 'faults', JSON.stringify(x.faults?.slice(0, 3)), x.error ?? '', x.errs.join(' | ')); await b.close();
