// Checks that scrolling Stint has the engine draw next to no pictures of its own: every look that runs without
// WebAssembly, on a phone and in a desktop's window.
//
// Without WebAssembly the engine works a plain round box out on the graphics card. Any other outline it clips to, fills
// or blurs (a cut or an eased corner, an outline with a hole) it first draws on the processor and hands over as a
// picture, again for every place a scroll takes it to: a slow scroll, and memory that fills. This counts the pictures
// handed over for each step of a wheel through Today, once it has been scrolled through a first time. Every step is
// drawn before the next is turned, and frames aren't counted. The graphics card's own work is left out: a machine
// without one takes seconds for a frame, and what moves by itself on the page would be counted into each step.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/scroll_pictures_test.mjs [--base URL] [--looks a,b] [--browser path/to/chrome] [--jobs 3]
//
// It exits with 1 when a look goes past its limit, and prints every look's count.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    browser: {type: 'string'},
    // How many windows are counted at a time.
    jobs: {type: 'string', default: '3'},
  },
});
const base = args.base.endsWith('/') ? args.base : args.base + '/';
const lookData = JSON.parse(fs.readFileSync(new URL('../looks.json', import.meta.url)));
const looks = Object.keys(lookData)
  .filter(look => !lookData[look].wasm && (!args.looks || args.looks.split(',').includes(look)));

const WINDOWS = {
  phone: {viewport: {width: 390, height: 844}, deviceScaleFactor: 3},
  desktop: {viewport: {width: 1440, height: 900}, deviceScaleFactor: 2},
};
// The most pictures for a step of the wheel, by look: [phone, desktop]. One is room for a word drawn at a new size. The looks named
// here draw outlines that are no round box (a hand-drawn line, a key's side walls): lower a limit once one draws fewer.
const MOST = {
  appliance: [7, 8],
  cupertino: [12, 18],
  // On the desktop it drew nearly as many before its shades were changed: 19 only guards against more.
  keycap: [9, 19],
  lacquer: [18, 13],
  ledger: [2, 1],
  neumorphism: [5, 1],
  pixel_art: [7, 11],
  sketch: [40, 140],
  studio: [16, 13],
  terminal: [5, 11],
};
const LOAD_MS = 90000;
// How long a step of the wheel may take to be drawn. None is, at the page's end.
const STEP_MS = 3000;

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// The pictures handed to the graphics card for each step of a scroll down Today and back.
async function count(look, size) {
  const tab = await browser.newPage(WINDOWS[size]);
  try {
    await tab.addInitScript(() => {
      const seen = window.scrollPictures = {pictures: 0, frames: new Set()};
      let frame = 0;
      const tick = () => {
        frame++;
        requestAnimationFrame(tick);
      };
      requestAnimationFrame(tick);
      const gl = WebGL2RenderingContext.prototype;
      for (const name of ['texImage2D', 'texSubImage2D']) {
        const upload = gl[name];
        gl[name] = function (...values) {
          // Room made for a picture to come hands none over: its last value is null.
          if (values.length > 6 && values.at(-1)) seen.pictures++;
          return upload.apply(this, values);
        };
      }
      // Noted, and not drawn: the pictures are handed over all the same.
      for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced',
        'drawRangeElements']) {
        gl[name] = () => {
          seen.frames.add(frame);
        };
      }
    });
    await tab.goto(`${base}examples/?stint=${look}&page=today&theme=day`);
    await tab.waitForFunction(() => window.scrollPictures.frames.size > 3, null, {timeout: LOAD_MS});
    await tab.waitForTimeout(3000);
    const {width, height} = WINDOWS[size].viewport;
    await tab.mouse.move(width * 0.6, height * 0.6);
    const step = async by => {
      const drawn = await tab.evaluate(() => window.scrollPictures.frames.size);
      await tab.mouse.wheel(0, by);
      return tab.waitForFunction(n => window.scrollPictures.frames.size > n, drawn, {timeout: STEP_MS})
        .then(() => true, () => false);
    };
    const scroll = async (steps, by) => {
      let down = 0;
      while (down < steps && await step(by)) down++;
      let up = 0;
      while (up < down && await step(-by)) up++;
      return down + up;
    };
    await scroll(12, 23.4);
    await tab.evaluate(() => {
      window.scrollPictures.pictures = 0;
    });
    const steps = await scroll(16, 17.3);
    if (steps < 10) throw new Error(`only ${steps} steps of the wheel were drawn: Today didn't scroll`);
    return await tab.evaluate(() => window.scrollPictures.pictures) / steps;
  } finally {
    await tab.close();
  }
}

let failed = 0;
const todo = looks.flatMap(look => Object.keys(WINDOWS).map((size, i) => ({look, size, most: MOST[look]?.[i] ?? 1})));
await Promise.all(Array.from({length: Number(args.jobs)}, async () => {
  for (let next = todo.shift(); next; next = todo.shift()) {
    const {look, size, most} = next;
    let line;
    try {
      const found = await count(look, size);
      if (found > most) failed++;
      line = `${found > most ? 'FAIL' : 'ok  '} ${look} ${size}: ${found.toFixed(1)} pictures a step, at most ${most}`;
    } catch (error) {
      failed++;
      line = `FAIL ${look} ${size}: ${error.message.split('\n')[0]}`;
    }
    console.log(line);
  }
}));
await browser.close();
console.log(failed ? `${failed} counts are past their limit` : 'every look scrolls within its limit');
process.exitCode = failed ? 1 : 0;
