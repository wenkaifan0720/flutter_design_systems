// Checks that no documentation page, and no preview in it, logs an uncaught error or an error on the console: every
// look and every component page, as a reader opens it, with each of its previews started in its frame.
//
// Each page is opened in a 1440 × 900 window. Its previews load lazily, so each one is scrolled into view and waited
// for until its app has started (its flutter-view is in the frame), then given a while to settle: the errors this
// looks for come as an app starts, takes the focus and builds its first frames. Errors from the page and from every
// frame in it count. A page fails with any uncaught error (an exception no code caught) or any console error.
//
// It also fails when a preview has the browser build more than MOST_PROGRAMS shader programs as it starts: a first visit
// waits for each, with the page held, up to a tenth of a second at a time.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/preview_errors_test.mjs [--base URL] [--looks a,b] [--pages p,q] [--jobs 4] [--out report.json]
//                                          [--browser path/to/chrome]
//
// It exits with 1 when a page logs an error or a preview builds too many programs, and prints each as look and page,
// with what was logged.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    pages: {type: 'string'},
    jobs: {type: 'string', default: '4'},
    out: {type: 'string'},
    browser: {type: 'string'},
  },
});

const base = args.base.endsWith('/') ? args.base : args.base + '/';
const site = new URL('../', import.meta.url);
const looks = Object.keys(JSON.parse(fs.readFileSync(new URL('looks.json', site))))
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

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// A look's page for [page], when the look has one with a preview: its directory holds an example, not only a gap.
function hasPage(look, page) {
  const dir = new URL(`${page}/${look}/`, components);
  if (!fs.existsSync(dir)) return false;
  const api = new URL('api.json', dir);
  return !(fs.existsSync(api) && 'gap' in JSON.parse(fs.readFileSync(api)));
}

// What the page at [look]/[page] logs as it opens and its previews start: a list of strings, empty when it is clean.
async function check(look, page) {
  const tab = await browser.newPage({viewport: {width: 1440, height: 900}});
  const logged = [];
  await tab.addInitScript(() => {
    window.programsBuilt = 0;
    const link = WebGL2RenderingContext.prototype.linkProgram;
    WebGL2RenderingContext.prototype.linkProgram = function (program) {
      window.programsBuilt++;
      return link.call(this, program);
    };
  });
  // A release build's errors carry no message; the first frame of the stack says where it was thrown.
  tab.on('pageerror', error => logged.push(
    `uncaught ${error.name || 'error'}: ${error.message || '(no message)'} ${(error.stack ?? '').split('\n').find(l => l.trim().startsWith('at ')) ?.trim() ?? ''}`.trim()));
  tab.on('console', message => {
    if (message.type() === 'error') logged.push(`console error: ${message.text()}`);
  });
  try {
    await tab.goto(`${base}${page}/${look}/`);
    await tab.waitForSelector('.example iframe', {state: 'attached', timeout: LOAD_MS});
    const count = await tab.locator('.example iframe').count();
    for (let i = 0; i < count; i++) {
      const frame = tab.locator('.example iframe').nth(i);
      await frame.scrollIntoViewIfNeeded();
      await frame.contentFrame().locator('flutter-view').waitFor({state: 'attached', timeout: LOAD_MS});
    }
    await tab.waitForTimeout(SETTLE_MS);
    for (let i = 0; i < count; i++) {
      const built = await tab.locator('.example iframe').nth(i).contentFrame().locator('html')
        .evaluate(() => window.programsBuilt);
      if (built > MOST_PROGRAMS) logged.push(`preview ${i + 1} built ${built} shader programs as it started`);
    }
  } catch (error) {
    logged.push(`did not start: ${error.message.split('\n')[0]}`);
  } finally {
    await tab.close();
  }
  return logged;
}

const work = looks.flatMap(look => pages.filter(page => hasPage(look, page)).map(page => ({look, page})));
const failures = [];
let next = 0;
let done = 0;
await Promise.all(Array.from({length: Math.max(1, Number(args.jobs))}, async () => {
  while (next < work.length) {
    const item = work[next++];
    const logged = await check(item.look, item.page);
    done++;
    if (logged.length) {
      failures.push({...item, logged});
      console.log(`FAIL ${item.look} ${item.page}\n     ${logged.join('\n     ')}`);
    }
    if (done % 100 === 0) console.log(`${done} of ${work.length} pages`);
  }
}));
await browser.close();

if (args.out) fs.writeFileSync(args.out, JSON.stringify({pages: work.length, failures}, null, 2));
console.log(failures.length
  ? `${failures.length} of ${work.length} pages logged an error`
  : `${work.length} pages, no errors`);
process.exitCode = failures.length ? 1 : 0;
