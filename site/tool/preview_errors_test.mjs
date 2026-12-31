// Checks that no documentation page, and no preview in it, logs an uncaught error or an error on the console: Stint in
// every look, and every look and every component page, as a reader opens it, with each of its previews started in its
// frame.
//
// Each page is opened in a 1440 × 900 window. Its previews load lazily, so each one is scrolled into view and waited
// for until its app has started (its flutter-view is in the frame), then given a while to settle: the errors this
// looks for come as an app starts, takes the focus and builds its first frames. Errors from the page and from every
// frame in it count. A page fails with any uncaught error (an exception no code caught) or any console error.
//
// It also fails when a preview has the browser build more than MOST_PROGRAMS shader programs as it starts: a first visit
// waits for each, with the page held, up to a tenth of a second at a time. And it fails when a page needs more than
// MOST_FILES files from the site, its previews' included: GitHub Pages turns a reader away who asks for too many.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/preview_errors_test.mjs [--base URL] [--looks a,b] [--pages p,q] [--jobs 4] [--out report.json]
//                                          [--presets] [--browser path/to/chrome]
//
// The page called stint is Stint; --presets opens it in every preset, too. It exits with 1 when a page logs an error,
// needs too many files or has a preview that builds too many programs, and prints each as look and page, with what was
// logged.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    pages: {type: 'string'},
    jobs: {type: 'string'},
    out: {type: 'string'},
    presets: {type: 'boolean'},
    browser: {type: 'string'},
  },
});

const base = args.base.endsWith('/') ? args.base : args.base + '/';
const site = new URL('../', import.meta.url);
const lookData = JSON.parse(fs.readFileSync(new URL('looks.json', site)));
const looks = Object.keys(lookData)
  .filter(look => !args.looks || args.looks.split(',').includes(look));
const components = new URL('examples/lib/components/', site);
const pages = fs.readdirSync(components)
  .filter(page => fs.existsSync(new URL(`${page}/component.json`, components)))
  .filter(page => !args.pages || args.pages.split(',').includes(page))
  .sort();

const LOAD_MS = 60000;
// How long a started preview is watched: its first frames, and the focus it asks for as it starts.
const SETTLE_MS = 2500;
const MOST_PROGRAMS = 60;
const MOST_FILES = 60;
const STINT = 'stint';

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// A look's page for [page], when the look has one with a preview: its directory holds an example, not only a gap.
function hasPage(look, page) {
  const dir = new URL(`${page}/${look}/`, components);
  if (!fs.existsSync(dir)) return false;
  const api = new URL('api.json', dir);
  return !(fs.existsSync(api) && 'gap' in JSON.parse(fs.readFileSync(api)));
}

// What the page at [look]/[page] logs as it opens, in [preset] when there is one, and its previews start: a list of
// strings, empty when it is clean.
async function check(look, page, preset) {
  const tab = await browser.newPage({viewport: {width: 1440, height: 900}});
  tab.setDefaultTimeout(LOAD_MS);
  const logged = [];
  const files = new Set();
  tab.on('request', request => {
    const {origin, pathname} = new URL(request.url());
    if (origin === new URL(base).origin) files.add(pathname);
  });
  // From its first frame on a finger stirs in the app's corner, and while one does RawDrawAhead builds none of the
  // programs a reader's first touch would wait for. It does so one at a time while nothing moves, and how many it has
  // got to by the end depends on the machine.
  await tab.addInitScript(() => {
    window.programsBuilt = 0;
    const link = WebGL2RenderingContext.prototype.linkProgram;
    WebGL2RenderingContext.prototype.linkProgram = function (program) {
      window.programsBuilt++;
      return link.call(this, program);
    };
    addEventListener('flutter-first-frame', () => {
      let y = 1;
      const touch = type => (document.elementFromPoint(1, y) ?? document.body).dispatchEvent(new PointerEvent(type, {
        bubbles: true, cancelable: true, composed: true, clientX: 1, clientY: y,
        pointerId: 7, pointerType: 'touch', isPrimary: true, button: type === 'pointerdown' ? 0 : -1, buttons: 1,
      }));
      touch('pointerdown');
      // Every twentieth frame: it waits for forty after the last touch.
      let frames = 0;
      const next = () => {
        if (++frames % 20 === 0) {
          y = 3 - y;
          touch('pointermove');
        }
        requestAnimationFrame(next);
      };
      next();
    });
  });
  // A release build's errors carry no message; the first frame of the stack says where it was thrown.
  tab.on('pageerror', error => logged.push(
    `uncaught ${error.name || 'error'}: ${error.message || '(no message)'} ${(error.stack ?? '').split('\n').find(l => l.trim().startsWith('at ')) ?.trim() ?? ''}`.trim()));
  tab.on('console', message => {
    if (message.type() === 'error') logged.push(`console error: ${message.text()}`);
  });
  try {
    const [address, apps] = page === STINT
      ? [`stint/?look=${look}${preset ? `&preset=${preset}` : ''}`, '#study iframe']
      : [`${page}/${look}/`, '.example iframe'];
    await tab.goto(base + address);
    await tab.waitForSelector(apps, {state: 'attached', timeout: LOAD_MS});
    const count = await tab.locator(apps).count();
    for (let i = 0; i < count; i++) {
      const frame = tab.locator(apps).nth(i);
      // By script: the browser's own call waits until the frame stands still, which on a machine without a graphics card
      // it may not do for half a minute.
      await frame.evaluate(element => element.scrollIntoView({block: 'center'}));
      await frame.contentFrame().locator('flutter-view').waitFor({state: 'attached', timeout: LOAD_MS});
    }
    await tab.waitForTimeout(SETTLE_MS);
    for (let i = 0; i < count; i++) {
      const built = await tab.locator(apps).nth(i).contentFrame().locator('html')
        .evaluate(() => window.programsBuilt);
      if (built > MOST_PROGRAMS) logged.push(`preview ${i + 1} built ${built} shader programs as it started`);
    }
    if (files.size > MOST_FILES) logged.push(`needs ${files.size} files, at most ${MOST_FILES}`);
    most = Math.max(most, files.size);
  } catch (error) {
    logged.push(`did not start: ${error.message.split('\n')[0]}`);
  } finally {
    await tab.close();
  }
  return logged;
}

const stint = !args.pages || args.pages.split(',').includes(STINT) ? [STINT] : [];
const work = looks.flatMap(look => [...pages.filter(page => hasPage(look, page)), ...stint].map(page => ({look, page})));
// One preset of every look after the other, and two pages at a time: more of those made of glass side by side leave a
// machine without a graphics card no time to start any.
if (args.presets && stint.length) {
  const presets = looks.map(look => Object.keys(lookData[look].styles ?? {}).filter(preset => preset !== 'default')
    .map(preset => ({look, page: STINT, preset})));
  for (let i = 0; presets.some(some => some.length > i); i++) work.push(...presets.flatMap(some => some[i] ?? []));
}
const failures = [];
// The most files a page needed.
let most = 0;
let next = 0;
let done = 0;
await Promise.all(Array.from({length: Math.max(1, Number(args.jobs ?? (args.presets ? 2 : 4)))}, async () => {
  while (next < work.length) {
    const item = work[next++];
    const logged = await check(item.look, item.page, item.preset);
    done++;
    if (logged.length) {
      failures.push({...item, logged});
      console.log(`FAIL ${item.look} ${item.page}${item.preset ? ` ${item.preset}` : ''}\n     ${logged.join('\n     ')}`);
    }
    if (done % 100 === 0) console.log(`${done} of ${work.length} pages`);
  }
}));
await browser.close();

if (args.out) fs.writeFileSync(args.out, JSON.stringify({pages: work.length, failures}, null, 2));
console.log(failures.length
  ? `${failures.length} of ${work.length} pages logged an error`
  : `${work.length} pages, no errors, ${most} files at most`);
process.exitCode = failures.length ? 1 : 0;
