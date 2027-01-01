// What the browser checks of the docs share: their options, the browser, several pages at a time, and how they say what
// they found.
//
//   npm --prefix site/tool install                                               once
//   npx --prefix site/tool playwright-core install chromium-headless-shell       once
//   bash site/tool/build.sh
//   python3 site/tool/serve.py &
//   node site/tool/<check>.mjs [--base URL] [--looks a,b] [--share 1/4] [--pages p,q] [--jobs 4] [--browser path/to/chrome]
//
// --looks takes these design systems alone, --share the first of four parts of them, or of all. One that takes longer than a
// part is split by its components, for the checks that ask for it (takes). A check prints a line for each fault,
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

// Gives the apps in [tab] restFinger(): a finger comes down beside the window and stays, and the one before it is taken away. While one
// is down RawDrawAhead (ui_core) draws none of the effects that a reader's first touch would wait for: some hundred frames for each app
// of glass, which take a computer without a graphics card longer than all else. An app hears of a finger there and has nothing under it, so
// nothing is pressed, and no page that opens lets go of it. liftFinger() takes it away.
export const giveFinger = tab => tab.addInitScript(() => {
  let finger = 100;
  const send = (type, pointerId) => document.querySelector('flutter-view')?.dispatchEvent(new PointerEvent(type, {
    bubbles: true, cancelable: true, composed: true, clientX: -9, clientY: -9, pointerId, pointerType: 'touch', isPrimary: true,
    button: type === 'pointerdown' ? 0 : -1, buttons: type === 'pointerdown' ? 1 : 0,
  }));
  window.restFinger = () => {
    send('pointerdown', ++finger);
    send('pointercancel', finger - 1);
  };
  window.liftFinger = () => send('pointercancel', finger);
});

// Counts in flutterFrames the frames that each app in [tab] has drawn, and those it has asked for and that are still to come: Flutter asks
// for one as long as anything moves. checkFrame is the browser's own, for a check that waits for one, and isn't counted.
export const countFrames = tab => tab.addInitScript(() => {
  window.flutterFrames = {waiting: 0, drawn: 0};
  window.checkFrame = window.requestAnimationFrame.bind(window);
  window.requestAnimationFrame = draw => {
    flutterFrames.waiting++;
    return checkFrame(now => {
      flutterFrames.waiting--;
      flutterFrames.drawn++;
      draw(now);
    });
  };
});

// How many times as long as the others these looks take on GitHub's computers, which draw without a graphics card.
const TIMES = {polariscope: 2.5, frosted: 1.5, liquid_glass: 1.5, cupertino: 0.5, material: 0.5};

// The [part]th of [parts] of [looks] that take about as long: looks, each with the piece of it that is here, the first of one
// or more. A look that takes longer than a part is in several pieces.
function share(looks, part, parts) {
  const timed = looks.map(look => [look, TIMES[look] ?? 1]);
  const most = timed.reduce((sum, [, time]) => sum + time, 0) / parts;
  const pieces = timed.flatMap(([look, time]) => {
    const all = Math.ceil(time / most);
    return Array.from({length: all}, (_, i) => ({look, piece: i + 1, all, time: time / all}));
  });
  const dealt = Array.from({length: parts}, () => ({pieces: [], time: 0}));
  for (const one of pieces.sort((a, b) => b.time - a.time)) {
    const least = dealt.reduce((a, b) => b.time < a.time ? b : a);
    least.pieces.push(one);
    least.time += one.time;
  }
  return dealt[part - 1].pieces;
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
  const wanted = Object.keys(lookData).filter(look => !args.looks || args.looks.split(',').includes(look));
  const dealt = share(wanted, ...args.share.split('/').map(Number));
  let faults = 0;
  return {
    args,
    base: args.base.endsWith('/') ? args.base : args.base + '/',
    browser,
    // The looks that --looks asks for, or all.
    wanted,
    // Those of them to check here. One in several pieces is where its first is.
    looks: Object.keys(lookData).filter(look => dealt.some(one => one.look === look && one.piece === 1)),
    // Whether [look] is to be checked on [page] here, for a check that takes a look in pieces: each has every so many of its pages.
    takes(look, page) {
      const at = Object.keys(manifests).filter(page => examplesOf(page, look).length).indexOf(page);
      return at >= 0 && dealt.some(one => one.look === look && at % one.all === one.piece - 1);
    },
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
