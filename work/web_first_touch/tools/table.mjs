// table.mjs <measured.jsonl>: the median and the worst of each point, as a Markdown table.
import fs from 'node:fs';
const rows = fs.readFileSync(process.argv[2], 'utf8').trim().split('\n').map(JSON.parse).filter(r => r.T?.marks?.length), cases = [...new Set(rows.map(r => r.name[0]))].sort();
const say = v => { v = v.filter(x => x > -1).sort((a, b) => a - b); return v.length ? Math.round(v.length % 2 ? v[v.length >> 1] : (v[v.length / 2 - 1] + v[v.length / 2]) / 2) + ' / ' + v.at(-1) : '-'; };
const before = r => r.T.gaps.filter(([t, m]) => t + m > r.T.shown[0] && t < r.T.marks[0][1] && t < 10000);
const longest = r => before(r).reduce((a, g) => g[1] > a[1] ? g : a, [0, 0]);
// The first page is the picture that ends the longest standstill.
const page = r => { const [t, m] = longest(r); return r.T.shown.find(x => x >= t + m - 40) ?? -1; };
const touch = r => { const [, a] = r.T.marks[0], z = r.T.marks[1][1]; return Math.max(0, ...r.T.gaps.filter(([t, m]) => t + m > a && t < z).map(g => g[1])); };
const of = (k, step, wait) => rows.filter(r => { const [c, s, w] = r.name.split(' '); return c === k && s === step && (!wait || w === wait); });
// A touch after half a second falls into the page's own beginning: only visits left alone for longer tell of that.
const alone = k => rows.filter(r => r.name[0] === k && !/ 500 /.test(r.name));
const line = (what, f) => console.log('| ' + [what, ...cases.map(f)].join(' | ') + ' |');
line('ms, median / worst', k => k.toUpperCase()); line('---', () => '---');
line('visits', k => rows.filter(r => r.name[0] === k).length); line('first picture', k => say(alone(k).map(r => r.T.shown[0]))); line('first page', k => say(alone(k).map(page))); line('longest standstill before a touch', k => say(alone(k).map(r => longest(r)[1])));
for (const [step, what] of [['tasks', 'tab bar'], ['menu', 'menu']]) for (const w of ['500', '2500', '5000']) line(what + ', touched ' + w / 1000 + ' s after the first picture', k => say(of(k, step, w).map(touch)));
line('all programs there', k => say(of(k, 'rest').map(r => r.T.through ?? r.T.warm ?? -1))); line('graphics context lost', k => rows.filter(r => r.name[0] === k && r.T.lost).length);
