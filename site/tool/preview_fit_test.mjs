// Checks that every component example fits its preview frame on the documentation pages: every look, every component
// page and every example, at rest and at 100 % text, at the desktop width and on a phone.
//
// The frames are the pages' own. Each component page is opened in a 1440 × 900 window (the desktop) and in a 390 × 844
// one (a phone), and the size of each example's frame is read from it, as site.css and site.js set it from the page's
// previewHeight and phonePreviewHeight. The example is then opened in the example app on its own, in a window as wide
// as its frame and much taller, so it takes its own height: the height of its specimen node in the semantics tree,
// plus the app's padding above and below it. An example that sizes itself fails when that is more than its frame's
// height: the foot of it would be cut, or scroll out of sight.
//
// An example that fills whatever height it is given (an app shell, a navigation drawer, a toast's stage) is opened
// again in a window of its frame's size, and fails when the frame cuts it: a node of its own that is outside any
// scroll view reaches below the frame's foot, or a node is gone that the example shows in a 900 px window (Flutter
// leaves out a node clipped away whole).
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/preview_fit_test.mjs [--base URL] [--widths desktop,phone|one] [--looks a,b] [--pages p,q]
//                                       [--jobs 4] [--out report.json] [--browser path/to/chrome]
//
// --widths one checks each page at one width, the one whose frame is the shorter (a phone's, unless the page's
// phonePreviewHeight makes it the taller): CI runs that. Run both widths by hand before a release of the site.
//
// It exits with 1 when an example does not fit, and prints each as look, page and example, and width, with the height
// it needs and its frame's.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    widths: {type: 'string', default: 'desktop,phone'},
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

// The windows the frames are read in: a desktop's and a phone's.
const WINDOWS = {desktop: {width: 1440, height: 900}, phone: {width: 390, height: 844}};
// The example app's padding around an example (site/examples/lib/preview_app.dart).
const PADDING = 20;
// The window an example is measured in is this tall; one that comes out as tall fills whatever it gets.
const TALL = 2400;
// The window a filling example's nodes are compared against.
const ROOMY = 900;
const LOAD_MS = 60000;

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// Each page's frames, by example, at each width: [width, height] as the page lays them out, on the page of [look] (one
// that has the component: the default look may not).
async function readFrames(page, width, look) {
  const tab = await browser.newPage({viewport: WINDOWS[width]});
  // The frames' sizes come from the page alone; the previews inside them are not loaded.
  await tab.route('**/examples/**', route => route.abort());
  try {
    await tab.goto(`${base}${page}/${look}/`);
    await tab.waitForFunction(() => document.querySelectorAll('.example .viewport').length > 0, null,
      {timeout: LOAD_MS});
    // site.js sizes the frames once it has read the page's settings.
    await tab.waitForTimeout(300);
    return await tab.evaluate(() => Object.fromEntries([...document.querySelectorAll('.example[data-example]')]
      .map(example => {
        const frame = example.querySelector('.viewport').getBoundingClientRect();
        return [example.dataset.example, [Math.round(frame.width), Math.round(frame.height)]];
      })));
  } finally {
    await tab.close();
  }
}

function exampleUrl(look, page, example, width) {
  // The app sizes itself to the window unless the address names one of the site's two widths.
  return `${base}examples/?a11y=1#/${look}/${page}/${example}?width=fit&preset=default&palette=preset&theme=day` +
    '&dir=ltr&scale=1';
}

// Opens the example and waits for its specimen node to keep one size; returns that size. A tab that has the app
// already moves to the example by its address's fragment, as the site's own frames do, unless [fresh].
async function show(tab, look, page, example, width, {fresh = false} = {}) {
  const url = exampleUrl(look, page, example, width);
  if (fresh || !tab.url().startsWith(`${base}examples/`)) {
    await tab.goto('about:blank');
    await tab.goto(url);
  } else {
    await tab.evaluate(fragment => {
      location.hash = fragment;
    }, url.split('#')[1]);
  }
  const specimen = `[flt-semantics-identifier="specimen-${look}-${page}/${example}"]`;
  await tab.waitForSelector(specimen, {state: 'attached', timeout: LOAD_MS});
  // The first frames lay the example out in the fallback font; settled is two equal reads 300 ms apart.
  await tab.waitForTimeout(600);
  let last;
  for (let i = 0; i < 20; i++) {
    const size = await tab.evaluate(s => {
      const box = document.querySelector(s)?.getBoundingClientRect();
      return box ? [box.width, box.height] : null;
    }, specimen);
    if (size && last && size[0] === last[0] && size[1] === last[1]) break;
    last = size;
    await tab.waitForTimeout(300);
  }
  if (!last) throw new Error('the example went away');
  return {specimen, height: last[1]};
}

// The example's own nodes: label, bottom, and whether a scroll view holds it (a node that moves into a scroll view
// in a smaller frame is still there to scroll to).
function nodesOf(tab, specimen) {
  return tab.evaluate(s => {
    const root = document.querySelector(s);
    const box = root.getBoundingClientRect();
    const nodes = [];
    for (const node of root.querySelectorAll('flt-semantics')) {
      const rect = node.getBoundingClientRect();
      if (!rect.width || !rect.height || rect.height >= box.height - 2) continue;
      let scrolls = false;
      for (let up = node.parentElement; up && up !== root; up = up.parentElement) {
        const overflow = getComputedStyle(up).overflowY;
        if (overflow === 'scroll' || overflow === 'auto') {
          scrolls = true;
          break;
        }
      }
      const label = (node.getAttribute('aria-label') || node.textContent || node.getAttribute('role') || '').trim();
      nodes.push({label: label.slice(0, 40), bottom: rect.bottom, scrolls});
    }
    return nodes;
  }, specimen);
}

// What a frame [frameHeight] tall cuts of a filling example: labels below its foot or gone.
async function cutAt(tab, item, width, frameWidth, frameHeight) {
  await tab.setViewportSize({width: frameWidth, height: ROOMY});
  const roomy = await show(tab, item.look, item.page, item.example, width, {fresh: true});
  const wanted = await nodesOf(tab, roomy.specimen);
  await tab.setViewportSize({width: frameWidth, height: frameHeight});
  const framed = await show(tab, item.look, item.page, item.example, width, {fresh: true});
  const shown = await nodesOf(tab, framed.specimen);
  const below = shown.filter(n => !n.scrolls && n.bottom > frameHeight - PADDING + 0.5).map(n => n.label);
  const left = new Map();
  for (const n of shown) left.set(n.label, (left.get(n.label) ?? 0) + 1);
  const gone = [];
  for (const n of wanted) {
    if (left.get(n.label)) left.set(n.label, left.get(n.label) - 1);
    else gone.push(n.label);
  }
  return [...below, ...gone];
}

async function check(tab, item) {
  const [frameWidth, frameHeight] = item.frame;
  await tab.setViewportSize({width: frameWidth, height: TALL});
  const {height} = await show(tab, item.look, item.page, item.example, item.width);
  const need = Math.ceil(height) + 2 * PADDING;
  if (height < TALL - 2 * PADDING - 1) {
    return {need, fits: need <= frameHeight};
  }
  const cut = await cutAt(tab, item, item.width, frameWidth, frameHeight);
  return {fills: true, cut, fits: cut.length === 0};
}

const frames = {};
for (const page of pages) {
  const component = JSON.parse(fs.readFileSync(new URL(`${page}/component.json`, components)));
  const has = l => Object.keys(component.examples ?? {})
    .some(example => fs.existsSync(new URL(`${page}/${l}/${example.replaceAll('-', '_')}.dart`, components)));
  const look = looks.find(has);
  if (!look) continue;
  frames[page] = {};
  for (const width of ['desktop', 'phone']) frames[page][width] = await readFrames(page, width, look);
}

const items = [];
for (const page of pages) {
  if (!frames[page]) continue;
  const component = JSON.parse(fs.readFileSync(new URL(`${page}/component.json`, components)));
  for (const example of Object.keys(component.examples ?? {})) {
    const desktop = frames[page].desktop[example];
    const phone = frames[page].phone[example];
    if (!desktop || !phone) throw new Error(`${page}: the page has no frame for ${example}`);
    let widths = args.widths.split(',');
    if (args.widths === 'one') widths = [phone[1] <= desktop[1] ? 'phone' : 'desktop'];
    for (const look of looks) {
      const file = new URL(`${page}/${look}/${example.replaceAll('-', '_')}.dart`, components);
      if (!fs.existsSync(file)) continue;
      for (const width of widths) {
        items.push({look, page, example, width, frame: width === 'phone' ? phone : desktop});
      }
    }
  }
}

// One look after another, so a tab loads each look's code once.
items.sort((a, b) => a.width.localeCompare(b.width) || looks.indexOf(a.look) - looks.indexOf(b.look));
const results = [];
const queue = [...items];
async function worker() {
  const tab = await browser.newPage({viewport: {width: 390, height: TALL}});
  while (queue.length) {
    const item = queue.shift();
    let result;
    try {
      result = await check(tab, item);
    } catch (error) {
      result = {fits: false, error: String(error.message ?? error).split('\n')[0]};
    }
    results.push({...item, ...result});
  }
  await tab.close();
}
await Promise.all(Array.from({length: Number(args.jobs)}, worker));
await browser.close();

const failed = results.filter(r => !r.fits)
  .sort((a, b) => a.page.localeCompare(b.page) || a.example.localeCompare(b.example) ||
    a.width.localeCompare(b.width) || a.look.localeCompare(b.look));
if (args.out) fs.writeFileSync(args.out, JSON.stringify(results, null, 1));
for (const r of failed) {
  const where = `${r.look} ${r.page}/${r.example} ${r.width}`;
  if (r.error) console.log(`${where}: ${r.error}`);
  else if (r.fills) console.log(`${where}: its ${r.frame[1]} px frame cuts ${r.cut.join(', ')}`);
  else console.log(`${where}: needs ${r.need} px, its frame is ${r.frame[1]} px`);
}
console.log(`${results.length} examples checked, ${failed.length} do not fit their frames.`);
process.exitCode = failed.length ? 1 : 0;
