// record.mjs <url of a build> <out.json> [how many]: the programs a walk through Stint asks for, for the phone's page. The first ones, and all of the glass.
import fs from 'node:fs'; import {walk, SIZES} from './stint_walk.mjs'; import {launch, note} from './programs.mjs';
const [url, out, many = '40'] = process.argv.slice(2), b = await launch('webkit'), c = await b.newContext({...SIZES.phone, serviceWorkers: 'block'}), p = await c.newPage();
await p.addInitScript(() => { window.programsAhead = false; }); await p.addInitScript(note); await p.addInitScript(() => addEventListener('flutter-first-frame', () => { window.first = 1; }));
await p.goto(url); await p.waitForFunction(() => window.first, null, {timeout: 90000}); await p.waitForTimeout(3000);
await walk(p, {size: 'phone', places: JSON.parse(fs.readFileSync(import.meta.dirname + '/places_phone.json')), before: n => p.evaluate(n => { window.step = n; }, n)});
const all = [...new Map((await p.evaluate(() => window.linked)).map(l => [l.vertex + l.fragment, l])).values()], large = all.filter(l => l.fragment.length > 6000), rest = all.filter(l => l.fragment.length <= 6000);
const list = [...large, ...rest].slice(0, +many).map(l => ({v: l.vertex, f: l.fragment, n: l.names})); fs.writeFileSync(out, JSON.stringify(list)); console.log(list.length, 'programs,', large.length, 'of the glass'); await b.close();
