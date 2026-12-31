// What the browser checks of the docs share: their options, the browser, several pages at a time, and how they say what
// they found.
//
//   npm --prefix site/tool install                                               once
//   npx --prefix site/tool playwright-core install chromium-headless-shell       once
//   bash site/tool/build.sh
//   python3 site/tool/serve.py &
//   node site/tool/<check>.mjs [--base URL] [--looks a,b] [--share 1/4] [--pages p,q] [--jobs 4] [--browser path/to/chrome]
//
// --looks takes these design systems alone, --share the first of four parts of them. A check prints a line for each fault,
// FAIL <where>: <what>, and then exits with 1.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

export const PATIENCE_MS = 120000;
const site = new URL('../', import.meta.url);
const components = new URL('examples/lib/components/', site);
export const lookData = JSON.parse(fs.readFileSync(new URL('looks.json', site)));

// The components, each with what its component.json says.
export const manifests = Object.fromEntries(fs.readdirSync(components).sort()
  .map(page => [page, new URL(`${page}/component.json`, components)])
  .filter(([, file]) => fs.existsSync(file))
  .map(([page, file]) => [page, JSON.parse(fs.readFileSync(file))]));

// The examples of [page] that [look] has.
export const examplesOf = (page, look) => Object.keys(manifests[page].examples ?? {})
  .filter(example => fs.existsSync(new URL(`${page}/${look}/${example.replaceAll('-', '_')}.dart`, components)));

// The build that runs a look's examples: one that needs WebAssembly has its own.
export const buildOf = look => lookData[look].wasm ? 'examples-wasm/' : 'examples/';

// What a page and the apps in it log as an error, from now on. A release build's errors carry no message; the first frame of
// the stack says where one was thrown.
export function errorsOf(tab) {
  const logged = [];
  tab.on('pageerror', error => logged.push(['uncaught', `${error.name || 'error'}:`, error.message || '(no message)',
    (error.stack ?? '').split('\n').find(line => line.trim().startsWith('at '))?.trim()].filter(Boolean).join(' ')));
  tab.on('console', message => {
    if (message.type() === 'error') logged.push(`console error: ${message.text()} ${message.location().url}`.trim());
  });
  return logged;
}

// How many times as long as the others these looks take on GitHub's computers, which draw without a graphics card.
const TIMES = {frosted: 6, polariscope: 3, liquid_glass: 2, cupertino: 0.5, material: 0.5};

// The looks in the [part]th of [parts] that take about as long.
function share(part, parts) {
  const dealt = Array.from({length: parts}, () => ({looks: [], time: 0}));
  const timed = Object.keys(lookData).map(look => [look, TIMES[look] ?? 1]).sort(([, a], [, b]) => b - a);
  for (const [look, time] of timed) {
    const least = dealt.reduce((a, b) => b.time < a.time ? b : a);
    least.looks.push(look);
    least.time += time;
  }
  return Object.keys(lookData).filter(look => dealt[part - 1].looks.includes(look));
}

// Reads the options, a check's [own] among them, and starts the browser.
export async function start(own = {}) {
  const {values: args} = parseArgs({options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    share: {type: 'string', default: '1/1'},
    pages: {type: 'string'},
    jobs: {type: 'string', default: '4'},
    browser: {type: 'string'},
    ...own,
  }});
  const browser = await chromium.launch(args.browser ? {executablePath: args.browser} : {});
  // A computer with much else to do takes longer for a page than the half minute that Playwright waits.
  for (const make of ['newPage', 'newContext']) {
    const made = browser[make].bind(browser);
    browser[make] = async options => {
      const one = await made(options);
      one.setDefaultTimeout(PATIENCE_MS);
      return one;
    };
  }
  let faults = 0;
  return {
    args,
    base: args.base.endsWith('/') ? args.base : args.base + '/',
    browser,
    looks: args.looks ? Object.keys(lookData).filter(look => args.looks.split(',').includes(look)) : share(...args.share.split('/').map(Number)),
    // Whether --pages asks for [page], or for none by name.
    asked: page => !args.pages || args.pages.split(',').includes(page),

    fault(where, what) {
      faults++;
      console.log(`FAIL ${where}: ${what}`);
    },

    // Hands [items] out to --jobs workers. Each makes with [setUp] what it keeps from one item to the next.
    async each(items, act, setUp = () => {}) {
      const left = [...items];
      await Promise.all(Array.from({length: Math.min(Number(args.jobs), left.length)}, async () => {
        const own = await setUp();
        while (left.length) await act(left.shift(), own);
      }));
    },

    // Says what was checked and ends the check.
    async end(checked) {
      await browser.close();
      console.log(`${checked}, ${faults || 'no'} faults`);
      process.exitCode = faults ? 1 : 0;
    },
  };
}
