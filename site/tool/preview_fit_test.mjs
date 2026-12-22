// Checks that every component example fits its preview frame on the documentation pages: every look, every component
// page and every example, at rest and at 100 % text, in a browser 1440, 1280 and 1024 px wide and on a phone.
//
// The frames are the pages' own. Each component page is opened in a 1440 × 900 window, a 1280 × 800 one, a 1024 × 768
// one and a phone's 390 × 844, and the size of each example's frame is read from it, as site.css and site.js set it
// from the page's previewHeight and phonePreviewHeight (and a look's own, lookPreviewHeights). A look of its own
// heights is also switched to and from in the page's look list, and its frame must change with it. The example is then
// opened in the example app on its own, in a window as wide as its frame and much taller, so it takes its own height:
// the height of its specimen node in the semantics tree, plus the app's padding above and below it. An example that
// sizes itself fails when that is more than its frame's height: the foot of it would be cut, or scroll out of sight.
//
// A part that opens (a select's list, a menu, a tooltip: its manifest says "opens": "click" or "hover") must hold its
// opened state too. Its trigger (the node that says it can expand, else its text field, else its first button) is
// pressed or hovered (a text field that opens nothing then gets the manifest's openText typed into it) in a window as
// wide as its frame and much taller, its example at the top as a frame with a set
// height shows it, and what opens is measured: its nodes, and the pixels that change. It then opens again in a window
// of its frame's size, aligned as the page aligns it, and fails when a node that opened is missing or smaller there
// (cut, or scrolled out of sight) or out of the frame, or when what changed reaches the frame's foot.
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
//   node site/tool/preview_fit_test.mjs [--base URL] [--widths 1440,1280,1024,phone|one] [--looks a,b] [--pages p,q]
//                                       [--jobs 4] [--out report.json] [--browser path/to/chrome]
//
// --widths one checks each page at one width, its tightest: the shortest frame, and of those the narrowest (an example
// wraps more in a narrower one). CI runs that. Run every width by hand before a release of the site.
//
// It exits with 1 when an example does not fit, and prints each as look, page and example, and width, with the height
// it needs and its frame's (opened, for a part that opens).
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    widths: {type: 'string', default: '1440,1280,1024,phone'},
    looks: {type: 'string'},
    pages: {type: 'string'},
    jobs: {type: 'string', default: '4'},
    out: {type: 'string'},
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

// The windows the frames are read in: three desktops' and a phone's.
const WINDOWS = {
  1440: {width: 1440, height: 900},
  1280: {width: 1280, height: 800},
  1024: {width: 1024, height: 768},
  phone: {width: 390, height: 844},
};
// The example app's padding around an example (site/examples/lib/preview_app.dart).
const PADDING = 20;
// The window an example is measured in is this tall; one that comes out as tall fills whatever it gets.
const TALL = 2400;
// The window a filling example's nodes are compared against.
const ROOMY = 900;
const LOAD_MS = 60000;
// Room kept below an opened part, past what changed on screen.
const OPEN_MARGIN = 12;

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});

// Each page's frames, by example, at each width: [width, height] as the page lays them out, on the page of [look] (one
// that has the component: the default look may not), or after a switch there from [from]'s page in the page's own
// look list.
async function readFrames(page, width, look, from = look) {
  const tab = await browser.newPage({viewport: WINDOWS[width]});
  // The frames' sizes come from the page alone; the previews inside them are not loaded.
  await tab.route(/\/examples(-wasm)?\//, route => route.abort());
  try {
    await tab.goto(`${base}${page}/${from}/`);
    await tab.waitForFunction(() => document.querySelectorAll('.example .viewport').length > 0, null,
      {timeout: LOAD_MS});
    // site.js sizes the frames once it has read the page's settings.
    await tab.waitForTimeout(300);
    if (from !== look) {
      await tab.selectOption('#look', look);
      await tab.waitForFunction(() => document.querySelector('#specimens').getAttribute('aria-busy') !== 'true', null,
        {timeout: LOAD_MS});
      await tab.waitForTimeout(300);
    }
    return await tab.evaluate(() => Object.fromEntries([...document.querySelectorAll('.example[data-example]')]
      .map(example => {
        const viewport = example.querySelector('.viewport');
        const frame = viewport.getBoundingClientRect();
        // A frame of a set height shows its example at the top (site.js).
        return [example.dataset.example, [Math.round(frame.width), Math.round(frame.height), viewport.style.height !== '']];
      })));
  } finally {
    await tab.close();
  }
}

// The build that runs a look's examples: a look that needs WebAssembly has its own.
const appUrl = look => `${base}${lookData[look].wasm ? 'examples-wasm' : 'examples'}/`;

function exampleUrl(look, page, example, width, {top = false} = {}) {
  // The app sizes itself to the window unless the address names one of the site's two widths.
  return `${appUrl(look)}?a11y=1#/${look}/${page}/${example}?width=fit&preset=default&palette=preset&theme=day` +
    `&dir=ltr&scale=1${top ? '&align=top' : ''}`;
}

// Opens the example and waits for its specimen node to keep one size; returns that size. A tab that has the app
// already moves to the example by its address's fragment, as the site's own frames do, unless [fresh].
async function show(tab, look, page, example, width, {fresh = false, top = false} = {}) {
  const url = exampleUrl(look, page, example, width, {top});
  if (fresh || !tab.url().startsWith(appUrl(look))) {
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

// The semantics tree's nodes: flt-semantics elements, and the a elements of links.
const NODES = '[id^="flt-semantic-node-"]';

// Every node on screen that is not a window-sized layer: a key (role and label) and its box.
function screenNodes(tab) {
  return tab.evaluate(selector => [...document.querySelectorAll(selector)].flatMap(node => {
    const r = node.getBoundingClientRect();
    if (!r.width || !r.height || (r.width >= innerWidth - 1 && r.height >= innerHeight - 1)) return [];
    const label = (node.getAttribute('aria-label') || node.textContent || '').trim().slice(0, 40);
    return [{key: `${node.getAttribute('role') ?? ''}:${label}`, width: r.width, height: r.height, top: r.top, bottom: r.bottom}];
  }), NODES);
}

// The nodes in [after] that [before] does not have.
function added(before, after) {
  const left = new Map();
  for (const n of before) {
    const key = `${n.key}|${Math.round(n.width)}|${Math.round(n.height)}|${Math.round(n.top)}`;
    left.set(key, (left.get(key) ?? 0) + 1);
  }
  return after.filter(n => {
    const key = `${n.key}|${Math.round(n.width)}|${Math.round(n.height)}|${Math.round(n.top)}`;
    if (!left.get(key)) return true;
    left.set(key, left.get(key) - 1);
    return false;
  });
}

// The box round the pixels that differ between two screenshots, or null; [decoder] is a blank tab.
function changed(decoder, a, b) {
  return decoder.evaluate(async ([a, b]) => {
    const read = async png => {
      const bitmap = await createImageBitmap(await (await fetch(`data:image/png;base64,${png}`)).blob());
      const canvas = new OffscreenCanvas(bitmap.width, bitmap.height);
      const context = canvas.getContext('2d');
      context.drawImage(bitmap, 0, 0);
      return context.getImageData(0, 0, bitmap.width, bitmap.height);
    };
    const [p, q] = [await read(a), await read(b)];
    let [left, top, right, bottom] = [Infinity, Infinity, -1, -1];
    for (let y = 0; y < p.height; y++) {
      for (let x = 0; x < p.width; x++) {
        const i = (y * p.width + x) * 4;
        if (Math.max(Math.abs(p.data[i] - q.data[i]), Math.abs(p.data[i + 1] - q.data[i + 1]),
          Math.abs(p.data[i + 2] - q.data[i + 2])) <= 8) continue;
        left = Math.min(left, x);
        top = Math.min(top, y);
        right = Math.max(right, x + 1);
        bottom = Math.max(bottom, y + 1);
      }
    }
    return right < 0 ? null : {left, top, right, bottom, whole: right - left >= p.width - 2 && bottom - top >= p.height - 2};
  }, [a.toString('base64'), b.toString('base64')]);
}

// Opens [item]'s part in a [width] × [height] window, its example at the top when [top]: the nodes that opened and
// the box of what changed on screen (null when only a dimming layer over everything changed).
async function open(tab, decoder, item, width, height, top) {
  await tab.setViewportSize({width, height});
  const {specimen} = await show(tab, item.look, item.page, item.example, item.width, {fresh: true, top});
  // With its semantics on, the app focuses its first control as it starts, as a screen reader moves into a page: a
  // field that suggests on focus then stands open. Closed first, as a reader finds it.
  await tab.evaluate(() => document.activeElement?.blur());
  await tab.waitForTimeout(500);
  const trigger = await tab.evaluate(([s, selector]) => {
    const nodes = [...document.querySelector(s).querySelectorAll(selector)]
      .filter(n => n.getBoundingClientRect().width && n.getBoundingClientRect().height);
    const field = n => n.querySelector(':scope > input, :scope > textarea');
    const node = nodes.find(n => n.getAttribute('aria-expanded') === 'false') ??
      nodes.find(n => field(n) || n.getAttribute('role') === 'combobox') ??
      nodes.find(n => n.hasAttribute('flt-tappable') || ['button', 'link'].includes(n.getAttribute('role')));
    if (!node) return null;
    const r = node.getBoundingClientRect();
    return {x: r.left + r.width / 2, y: r.top + r.height / 2, field: !!field(node)};
  }, [specimen, NODES]);
  if (!trigger) throw new Error('found nothing to open');
  const before = await screenNodes(tab);
  const still = await tab.screenshot();
  if (item.opens === 'hover') await tab.mouse.move(trigger.x, trigger.y);
  else await tab.mouse.click(trigger.x, trigger.y);
  // A hover card or tooltip opens after a delay (ui_core's is 700 ms); then wait for the screen to settle.
  await tab.waitForTimeout(1200);
  // A text field that opens nothing on a click gets the manifest's openText typed into it, or a down arrow.
  if (trigger.field && !added(before, await screenNodes(tab)).length) {
    if (item.openText) await tab.keyboard.type(item.openText);
    else await tab.keyboard.press('ArrowDown');
    await tab.waitForTimeout(800);
  }
  let shot = await tab.screenshot();
  for (let i = 0; i < 8; i++) {
    await tab.waitForTimeout(300);
    const next = await tab.screenshot();
    if (next.equals(shot)) break;
    shot = next;
  }
  const opened = added(before, await screenNodes(tab));
  const box = await changed(decoder, still, shot);
  await tab.mouse.move(0, 0);
  await tab.goto('about:blank');
  return {opened, box: box && !box.whole ? box : null, field: trigger.field};
}

// What a frame cuts of [item]'s opened part, and the height its frame needs to show it with the example at the top.
async function openedCut(tab, decoder, item) {
  const [frameWidth, frameHeight, top] = item.frame;
  const roomy = await open(tab, decoder, item, frameWidth, TALL, true);
  // A layer as tall as half the window is a barrier that closes the part when tapped, not the part.
  roomy.opened = roomy.opened.filter(n => n.height < TALL / 2);
  // A field's focus alone changes pixels; what opens from a field has nodes.
  if (!roomy.opened.length && (!roomy.box || roomy.field)) throw new Error('nothing opened');
  const reach = Math.max(roomy.box?.bottom ?? 0, ...roomy.opened.map(n => n.bottom));
  // A sheet that rises from the window's foot opens there in any frame: it needs a frame as tall as itself.
  const sheet = reach >= TALL - 2;
  const openNeed = sheet
    ? Math.ceil(TALL - (roomy.opened.length ? Math.min(...roomy.opened.map(n => n.top)) : roomy.box.top))
    : Math.ceil(reach) + OPEN_MARGIN;
  const framed = await open(tab, decoder, item, frameWidth, frameHeight, top);
  const cut = [];
  const shown = [...framed.opened];
  for (const n of roomy.opened) {
    const i = shown.findIndex(m => m.key === n.key && m.width >= n.width - 1 && m.height >= n.height - 1 &&
      m.top >= -0.5 && m.bottom <= frameHeight + 0.5);
    if (i < 0) cut.push(n.key.replace(/^[^:]*:/, '') || n.key);
    else shown.splice(i, 1);
  }
  if (!sheet && framed.box && framed.box.bottom >= frameHeight - 1) cut.push('its foot');
  return {openNeed, openCut: cut, openNodes: roomy.opened.length, ...(sheet ? {openSheet: true} : {})};
}

async function check(tab, decoder, item) {
  const [frameWidth, frameHeight] = item.frame;
  await tab.setViewportSize({width: frameWidth, height: TALL});
  const {height} = await show(tab, item.look, item.page, item.example, item.width);
  const need = Math.ceil(height) + 2 * PADDING;
  let result;
  if (height < TALL - 2 * PADDING - 1) {
    result = {need, fits: need <= frameHeight};
  } else {
    const cut = await cutAt(tab, item, item.width, frameWidth, frameHeight);
    result = {fills: true, cut, fits: cut.length === 0};
  }
  if (!item.opens) return result;
  const opened = await openedCut(tab, decoder, item);
  return {...result, ...opened, fits: result.fits && opened.openCut.length === 0};
}

// Each page's frames by look (a look of its own heights has its own; '' is every other look's), width and example. A
// page that has both keeps each look's frame when a reader switches between them, as it does when the look's page is
// opened.
const frames = {};
const switched = [];
for (const page of pages) {
  const component = JSON.parse(fs.readFileSync(new URL(`${page}/component.json`, components)));
  const has = l => Object.keys(component.examples ?? {})
    .some(example => fs.existsSync(new URL(`${page}/${l}/${example.replaceAll('-', '_')}.dart`, components)));
  const own = Object.keys(component.lookPreviewHeights ?? {}).filter(l => looks.includes(l) && has(l));
  const shared = looks.find(l => has(l) && !own.includes(l));
  frames[page] = {};
  for (const [key, look] of [...(shared ? [['', shared]] : []), ...own.map(l => [l, l])]) {
    frames[page][key] = {};
    for (const width of Object.keys(WINDOWS)) frames[page][key][width] = await readFrames(page, width, look);
  }
  if (shared && own.length) {
    for (const [look, from] of [...own.map(l => [l, shared]), [shared, own[0]]]) {
      for (const width of Object.keys(WINDOWS)) {
        const opened = frames[page][own.includes(look) ? look : ''][width];
        for (const [example, frame] of Object.entries(await readFrames(page, width, look, from))) {
          if (frame[1] !== opened[example]?.[1]) {
            switched.push(`${look} ${page}/${example} ${width}: switched to from ${from}, its frame is ${frame[1]} px, ` +
              `not ${opened[example]?.[1]}`);
          }
        }
      }
    }
  }
}

const items = [];
for (const page of pages) {
  const component = JSON.parse(fs.readFileSync(new URL(`${page}/component.json`, components)));
  for (const example of Object.keys(component.examples ?? {})) {
    for (const look of looks) {
      const file = new URL(`${page}/${look}/${example.replaceAll('-', '_')}.dart`, components);
      if (!fs.existsSync(file)) continue;
      const byWidth = (frames[page][look] ?? frames[page]['']);
      const frameAt = width => {
        const frame = byWidth[width][example];
        if (!frame) throw new Error(`${page}: the ${look} page has no frame for ${example}`);
        return frame;
      };
      let widths = args.widths.split(',');
      if (args.widths === 'one') {
        widths = [Object.keys(WINDOWS).sort((a, b) => frameAt(a)[1] - frameAt(b)[1] || frameAt(a)[0] - frameAt(b)[0])[0]];
      }
      for (const width of widths) {
        items.push({look, page, example, width, frame: frameAt(width), opens: component.opens,
          openText: component.openText});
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
  // A look with a WebAssembly build is measured in the JavaScript one that Flutter falls back to: the sizes are the
  // same, and its shaders take minutes a page without a graphics card.
  await tab.addInitScript(() => {
    WebAssembly.validate = () => false;
  });
  const decoder = await browser.newPage();
  while (queue.length) {
    const item = queue.shift();
    let result;
    try {
      result = await check(tab, decoder, item);
    } catch (error) {
      result = {fits: false, error: String(error.message ?? error).split('\n')[0]};
    }
    results.push({...item, ...result});
  }
  await tab.close();
  await decoder.close();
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
  else if (r.fills && r.cut.length) console.log(`${where}: its ${r.frame[1]} px frame cuts ${r.cut.join(', ')}`);
  else if (!r.fills && r.need > r.frame[1]) console.log(`${where}: needs ${r.need} px, its frame is ${r.frame[1]} px`);
  if (r.openCut?.length) {
    console.log(`${where}: opened, its ${r.frame[1]} px frame cuts ${r.openCut.join(', ')}` +
      (r.openSheet ? `; a sheet from the foot ${r.openNeed} px tall` : `; it needs ${r.openNeed} px with the example at the top`));
  }
}
for (const line of switched) console.log(line);
console.log(`${results.length} examples checked, ${failed.length} do not fit their frames.`);
process.exitCode = failed.length || switched.length ? 1 : 0;
