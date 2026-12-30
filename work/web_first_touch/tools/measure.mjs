// measure.mjs <out.jsonl> [rounds] [until HH:MM]: the four cases by turns, each a first visit, one at a time: 28 visits a round, about two and a half minutes.
// env: BASE (http://127.0.0.1:9011), CASES (abcd). It needs a machine that does nothing else: the load is written beside every number.
import fs from 'node:fs'; import {spawnSync} from 'node:child_process';
const [out, rounds = '5', until] = process.argv.slice(2), here = import.meta.dirname, base = process.env.BASE ?? 'http://127.0.0.1:9011';
const url = k => base + '/' + k + '/?stint=liquid_glass&theme=day';
const all = {a: {URL: url('a')}, b: {URL: url('b')}, c: {URL: url('d'), OFF: '1'}, d: {URL: url('d')}}, cases = [...(process.env.CASES ?? 'abcd')];
const end = until ? (() => { const d = new Date(), [h, m] = until.split(':').map(Number); d.setHours(h, m, 0, 0); return d; })() : Infinity;
const one = (name, env) => { if (Date.now() > end) return; const f = out + '.run.json'; fs.rmSync(f, {force: true});
  const r = spawnSync('node', [here + '/ft.mjs'], {env: {...process.env, NAME: name, OUT: f, ...env}, encoding: 'utf8', timeout: 150000}); let T = null; try { T = JSON.parse(fs.readFileSync(f)); } catch {}
  fs.appendFileSync(out, JSON.stringify({name, at: new Date().toTimeString().slice(0, 8), text: r.stdout.slice(0, 700), err: r.stderr.slice(-300), T: T && {...T, slow: undefined, layer: undefined}}) + '\n'); console.log(r.stdout.trim() || r.stderr.slice(-300)); };
for (let i = 0; i < +rounds; i++) {
  const turn = i % 2 ? [...cases].reverse() : cases;
  for (const [wait, step] of [[500, 'tasks'], [2500, 'tasks'], [5000, 'tasks'], [500, 'menu'], [2500, 'menu'], [5000, 'menu']]) for (const k of turn) one([k, step, wait, i].join(' '), {...all[k], STEPS: step, WAIT: String(wait), REST: '900'});
  for (const k of cases) one([k, 'rest', 'all', i].join(' '), {...all[k], STEPS: 'none', WAIT: k === 'b' || k === 'd' ? 'done' : '10000'});
}
