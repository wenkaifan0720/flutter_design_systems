// Checks that every component example fits its preview frame on the documentation pages, and logs no error: every design
// system, every component and every example, at rest and, for a part that opens, opened.
//
// The frames are the pages' own, read from each component's page in the windows below. A design system with heights of its
// own (lookPreviewHeights, examplePreviewHeights) is also switched to and from in the page's list, and its frame must
// change with it. The example then runs in the example app by itself, in a window as wide as its frame:
//
// - One that sizes itself is measured in a much taller window; with the app's padding it must not be taller than its frame.
// - One that fills whatever height it is given (an app shell, a toast's stage) is compared with itself in a 900 px window:
//   nothing of it may be below the frame's foot or gone, unless it scrolls.
// - One that opens (a list, a dialog, a tooltip: "opens" in component.json, "opensIn" and "opensNotIn" where only some do) is
//   pressed or hovered in a much taller window and in one of its frame's size. What opened in the first must be whole in
//   the second, but for a long list that scrolls ("scrollsIn"). "opener" names the control where it is not the first. In
//   "opensHeld" are the examples whose control does something else on a tap, and opens its menu as it is held.
// - A design system that needs WebAssembly runs in that build, as in every browser that has it, and a handful of its
//   components (ALSO_JS) in the JavaScript one as well, which the others get.
// - Nothing it does logs an error, and none has the browser build more than MOST_PROGRAMS shader programs: a first visit waits
//   for each. An error that comes late is told of the example after.
// - The first example of each design system also draws all that it draws ahead of time (RawDrawAhead in ui_core), without an error.
//   The others are held from it (giveFinger): every app draws the same, for some hundred frames.
//
// How to run it is in browser_check.mjs. It has two options more:
//
//   --widths 1440,1280,1024,phone   the windows; by default "one", each example in its tightest: the shortest frame, and of
//                                   those the narrowest. Run all four by hand before a release of the site.
//   --out report.json               every example with what was measured and how long it took
//   --slow 6                        a computer six times slower (Chrome's own throttling), to find a wait that is too short
import fs from 'node:fs';
import {buildOf, countFrames, errorsOf, examplesOf, giveFinger, lookData, manifests, PATIENCE_MS, start} from './browser_check.mjs';

const {args, asked, base, browser, each, end, fault, takes} = await start({
  widths: {type: 'string', default: 'one'},
  out: {type: 'string'},
  slow: {type: 'string'},
});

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
const TALL = 1400;
// The window a filling example's nodes are compared against.
const ROOMY = 900;
// An example has settled when no file is on its way and it has kept its size this long.
const STILL_MS = 250;
// A part that shows nothing after this time is tried another way, if there is one: a hover card or a tooltip waits 700 ms.
const OPEN_MS = 1500;
// What a resting finger opens takes longer.
const HOLD_MS = 4000;
// What still moves after so many frames and so long turns without an end. Frosted alone draws ahead for 150 frames, and one frame can
// take a slow computer seconds.
const TURNS_FRAMES = 240;
const TURNS_MS = 3000;
// Room kept below an opened part, past what changed on screen.
const OPEN_MARGIN = 12;
const MOST_PROGRAMS = 60;
const ALSO_JS = ['button', 'menu', 'select', 'slider', 'text-field'];

const pages = Object.keys(manifests).filter(asked);
for (const page of pages) {
  const {opensIn = [], opensNotIn = [], opensHeld = [], scrollsIn = []} = manifests[page];
  for (const name of [...opensIn, ...opensNotIn, ...opensHeld, ...scrollsIn]) {
    const [look, example] = name.split('/');
    if (!examplesOf(page, look).some(one => !example || one === example)) throw new Error(`${page}/component.json names ${name}, which it hasn't got`);
  }
}

// The frames on [tab]'s page, by example: [width, height, whether the example stands at the top].
const framesOn = tab => tab.evaluate(async () => {
  await new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)));
  return Object.fromEntries([...document.querySelectorAll('.example[data-example]')].map(example => {
    const viewport = example.querySelector('.viewport');
    const {width, height} = viewport.getBoundingClientRect();
    // A frame of a set height shows its example at the top, unless the page asks for the middle (site.js).
    return [example.dataset.example, [Math.round(width), Math.round(height), viewport.style.height !== '' && viewport.dataset.align !== 'center']];
  }));
});

// [page]'s frames in each of WINDOWS, as it is opened in [look], and then as each of [others] is chosen in its list.
async function readFrames(page, look, others = []) {
  const read = [look, ...others].map(() => ({}));
  // A page asks for a phone's previews by the window it is opened in.
  for (const windows of [['1440', '1280', '1024'], ['phone']]) {
    const tab = await browser.newPage({viewport: WINDOWS[windows[0]]});
    // The frames' sizes come from the page alone.
    await tab.route(/\/examples(-wasm)?\//, route => route.abort());
    await tab.goto(`${base}${page}/${look}/`);
    for (const [i, chosen] of [look, ...others].entries()) {
      if (i) await tab.selectOption('#look', chosen);
      await tab.waitForFunction(look => document.querySelector('#specimens').getAttribute('aria-busy') !== 'true' &&
        document.querySelector('.example iframe')?.src.includes(`#/${look}/`), chosen);
      for (const name of windows) {
        await tab.setViewportSize(WINDOWS[name]);
        read[i][name] = await framesOn(tab);
      }
    }
    await tab.close();
  }
  return read;
}

// Each page's frames by look: a look with heights or examples of its own has its own, '' is every other look's.
const frames = {};
await each(pages, async page => {
  const {lookPreviewHeights = {}, examplePreviewHeights = {}, examplesIn = {}} = manifests[page];
  const named = [...Object.keys(lookPreviewHeights), ...Object.keys(examplePreviewHeights).filter(name => name.includes('/')).map(name => name.split('/')[0]),
    ...Object.values(examplesIn).flat()];
  const here = Object.keys(lookData).filter(look => takes(look, page));
  const own = here.filter(look => named.includes(look));
  const shared = here.find(look => !own.includes(look));
  frames[page] = {};
  for (const look of own) [frames[page][look]] = await readFrames(page, look);
  if (!shared) return;
  const switches = own.length ? [...own, shared] : [];
  const [opened, ...switched] = await readFrames(page, shared, switches);
  frames[page][''] = opened;
  for (const [i, look] of switches.entries()) {
    const right = frames[page][own.includes(look) ? look : ''];
    for (const [width, found] of Object.entries(switched[i])) {
      for (const [example, [, height]] of Object.entries(found)) {
        const there = right[width][example]?.[1];
        if (height !== there) fault(`${look} ${page}/${example} ${width}`, `chosen in the list its frame is ${height} px, not ${there}`);
      }
    }
  }
});

function exampleUrl({look, page, example, width, js}, top) {
  // The app sizes itself to the window unless the address names one of the site's two widths. The device is the one that
  // the page's own button would ask for: a phone's window starts at Phone (site.js).
  const device = width === 'phone' ? 'phone' : 'desktop';
  return `${base}${buildOf(look)}?a11y=1${js ? '&js=1' : ''}#/${look}/${page}/${example}?width=fit&device=${device}&preset=default` +
    `&palette=preset&theme=day&dir=ltr&scale=1${top ? '&align=top' : ''}`;
}

// Opens [item]'s example in a window of [width] × [height] and waits until it has settled; returns its node and its height. A
// tab that runs the app moves to it there, from another look too, as the page's frames do. [anew] starts one again that has
// been scrolled, and so does one that has been opened.
async function show(at, item, width, height, {anew = false, top = false} = {}) {
  const {tab} = at;
  const {look, page, example} = item;
  const url = exampleUrl(item, top), build = url.split('#')[0];
  const move = to => tab.evaluate(hash => { location.hash = hash; }, to);
  const specimen = `[flt-semantics-identifier="specimen-${look}-${page}/${example}"]`;
  at.turns = false;
  // A toast is the app's, not its example's, and would stand over the next one.
  if (at.opened === 'toast') at.build = null;
  if (at.build !== build) {
    await tab.goto('about:blank');
    await tab.setViewportSize({width, height});
    await tab.goto(url);
    at.build = build;
    at.opened = null;
  } else {
    // The field is left first: Flutter's cursor may blink once more in one that goes while it has the focus, and throw.
    await tab.evaluate(() => new Promise(done => {
      document.activeElement?.blur();
      checkFrame(() => checkFrame(done));
    }));
    if (anew || at.opened) {
      at.opened = null;
      await move(`/${look}/none`);
      // An open dialog hides its example, too: gone it is once the empty page is there.
      await tab.waitForFunction(() => document.querySelector('flutter-view').textContent.includes('Example not found') ||
        document.querySelector('flutter-view [aria-label*="Example not found"]'));
    }
    // Only now, as a menu that stands open closes when its window changes.
    await tab.setViewportSize({width, height});
    await move(url.split('#')[1]);
  }
  await tab.waitForSelector(specimen, {state: 'attached'});
  await tab.evaluate(() => restFinger());
  let size;
  for (const until = Date.now() + 6000; Date.now() < until;) {
    size = await tab.evaluate(([s, still]) => new Promise(done => {
      let last, since;
      const look = now => {
        const box = document.querySelector(s)?.getBoundingClientRect();
        const size = box && box.width + ' ' + box.height;
        if (size !== last) [last, since] = [size, now];
        if (now - since >= still || now - since < 0) done(box ? [box.width, box.height] : null);
        else checkFrame(look);
      };
      checkFrame(look);
    }), [specimen, STILL_MS]);
    if (!at.loading.size) break;
  }
  if (!size) throw new Error('the example went away');
  return {specimen, height: size[1]};
}

// The example's own nodes: label, bottom, and whether a scroll view holds it (a node that moves into a scroll view
// in a smaller frame is still there to scroll to). Flutter gives a scroll view an element of its content's size; its
// overflow would not tell, as Flutter hides it for half a second after each touch (restFinger).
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
        if (up.querySelector(':scope > flt-semantics-scroll-overflow')) {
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

// What a frame [height] tall cuts of a filling example: labels below its foot or gone.
async function cutAt(at, item, width, height) {
  const wanted = await nodesOf(at.tab, (await show(at, item, width, ROOMY, {anew: true})).specimen);
  const shown = await nodesOf(at.tab, (await show(at, item, width, height, {anew: true})).specimen);
  const below = shown.filter(n => !n.scrolls && n.bottom > height - PADDING + 0.5).map(n => n.label);
  // "12 more below" is another number in another height.
  const key = n => n.label.replace(/\d+/g, '0');
  const left = new Map();
  for (const n of shown) left.set(key(n), (left.get(key(n)) ?? 0) + 1);
  const gone = [];
  for (const n of wanted) {
    if (left.get(key(n))) left.set(key(n), left.get(key(n)) - 1);
    // A list that scrolls builds only the rows that are in sight, so a shorter frame has fewer of them.
    else if (!n.scrolls) gone.push(n.label);
  }
  return [...below, ...gone];
}

// The semantics tree's nodes: flt-semantics elements, and the a elements of links.
const NODES = '[id^="flt-semantic-node-"]';

// What can be read or pressed on screen: every node with none inside it, as a key (role and label) and its box.
function screenNodes(tab) {
  return tab.evaluate(selector => [...document.querySelectorAll(selector)].flatMap(node => {
    const r = node.getBoundingClientRect();
    if (!r.width || !r.height || (r.width >= innerWidth - 1 && r.height >= innerHeight - 1) || node.querySelector(selector)) return [];
    const label = (node.getAttribute('aria-label') || node.textContent || '').trim().slice(0, 40);
    return [{key: `${node.getAttribute('role') ?? ''}:${label}`, width: r.width, height: r.height, left: r.left, right: r.right, top: r.top, bottom: r.bottom}];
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

// Waits until the app has drawn its last frame, and calls [seen] after each one on the way. No pause would do: one frame can take
// a slow computer seconds, as what opens needs its shaders, and it would be measured on its way. What turns without an end is not
// waited for again.
async function atRest(at, seen = () => {}) {
  for (let from, began = Date.now(); !at.turns;) {
    const [rests, drawn] = await at.tab.evaluate(() => new Promise(done => {
      const {drawn} = flutterFrames;
      checkFrame(() => checkFrame(() => done([!flutterFrames.waiting && flutterFrames.drawn === drawn, flutterFrames.drawn])));
    }));
    await seen();
    if (rests) return;
    from ??= drawn;
    const waited = Date.now() - began;
    at.turns = drawn - from > TURNS_FRAMES && waited > TURNS_MS || waited > PATIENCE_MS;
  }
}

// A picture of the screen while nothing moves, once two in a row are the same.
async function stillShot(at) {
  const {tab} = at;
  await atRest(at);
  let shot = await tab.screenshot();
  for (let i = 0; i < 20; i++) {
    await tab.waitForTimeout(150);
    await atRest(at);
    const next = await tab.screenshot();
    if (next.equals(shot)) break;
    shot = next;
  }
  return shot;
}

// Opens [item]'s part in a [width] × [height] window, its example at the top when [top]: the nodes that opened and
// the box of what changed on screen (null when only a dimming layer over everything changed).
async function open(at, item, width, height, top) {
  const {tab, decoder} = at;
  const {specimen} = await show(at, item, width, height, {anew: true, top});
  // With its semantics on, the app focuses its first control as it starts, as a screen reader moves into a page: a
  // field that suggests on focus then stands open. Closed first, as a reader finds it.
  await tab.evaluate(() => document.activeElement?.blur());
  const still = await stillShot(at);
  const trigger = await tab.evaluate(([s, selector, opener]) => {
    const nodes = [...document.querySelector(s).querySelectorAll(selector)]
      .filter(n => n.getBoundingClientRect().width && n.getBoundingClientRect().height);
    const field = n => n.querySelector(':scope > input, :scope > textarea');
    const named = n => new RegExp(opener, 'i').test(n.getAttribute('aria-label') || n.textContent);
    const node = (opener && nodes.find(n => n.hasAttribute('flt-tappable') && named(n))) ||
      nodes.find(n => n.getAttribute('aria-expanded') === 'false') ||
      nodes.find(n => field(n) || n.getAttribute('role') === 'combobox') ||
      nodes.find(n => n.hasAttribute('flt-tappable') || ['button', 'link'].includes(n.getAttribute('role')));
    if (!node) return null;
    const r = node.getBoundingClientRect();
    // In an example that fills its window, what opens lies over it.
    const whole = document.querySelector(s).getBoundingClientRect();
    const {left, top, right, bottom} = whole.height < innerHeight - 60 ? whole : r;
    return {x: r.left + r.width / 2, y: r.top + r.height / 2, field: !!field(node), around: {left, top, right, bottom}};
  }, [specimen, NODES, item.opener]);
  if (!trigger) throw new Error('found nothing to open');
  // What opens reaches past its example. A control alone changes as it is pressed, too.
  const beyond = one => one.top < trigger.around.top - 2 || one.left < trigger.around.left - 2 ||
    one.bottom > trigger.around.bottom + 2 || one.right > trigger.around.right + 2;
  const before = await screenNodes(tab);
  const news = async () => added(before, await screenNodes(tab));
  // What opened, once it stands, and as it was last seen past its example.
  let held = [];
  const settle = async now => {
    held = now;
    await atRest(at, async () => {
      const next = await news();
      if (next.some(beyond)) held = next;
    });
  };
  // Whether something opens within [ms], and within forty frames: a slow computer takes seconds to draw them.
  const opens = async (ms = OPEN_MS) => {
    let drawn = false;
    tab.evaluate(() => new Promise(done => {
      let left = 40;
      const next = () => left-- ? checkFrame(next) : done();
      next();
    })).catch(() => {}).then(() => { drawn = true; });
    for (const until = Date.now() + ms; Date.now() < until || !drawn; await tab.waitForTimeout(80)) {
      const now = await news();
      if (!now.some(beyond)) continue;
      await settle(now);
      return true;
    }
    return false;
  };
  at.opened = item.page;
  // What has turned without an end until now is none of what opens.
  at.turns = false;
  if (item.opens === 'hover' || item.held) await tab.mouse.move(trigger.x, trigger.y);
  else await tab.mouse.click(trigger.x, trigger.y);
  // Let go at the end, when what opened has been measured.
  if (item.held) await tab.mouse.down();
  // What changed on screen, unless a dimming layer changed all of it. A tooltip has no node: it is seen only here.
  let box, past;
  const look = async () => {
    const seen = await changed(decoder, still, await stillShot(at));
    box = seen && !seen.whole ? seen : null;
    past = !!box && beyond(box);
  };
  let there = await opens(item.held ? HOLD_MS : OPEN_MS);
  await look();
  // On a phone some looks open it as a finger rests on it, not under a pointer.
  if (!there && !past && item.opens === 'hover' && item.width === 'phone') {
    await tab.mouse.down();
    there = await opens(HOLD_MS);
    await look();
  }
  // A text field that opens nothing on a click gets the manifest's openText typed into it, or a down arrow.
  if (!there && trigger.field) {
    if (item.openText) await tab.keyboard.type(item.openText);
    else await tab.keyboard.press('ArrowDown');
    there = await opens();
    await look();
  }
  // In its tightest window it has to open, however long that takes.
  for (const until = Date.now() + PATIENCE_MS; item.tightest && !there && !past && Date.now() < until;) {
    there = await opens();
    await look();
  }
  await atRest(at);
  const late = await news();
  // A toast can have gone again on a slow computer, and counts as it was last seen. A sheet that now stands within its example
  // has not gone: it was last seen past it on its way in.
  const gone = !late.some(n => held.some(m => m.key === n.key && !m.key.endsWith(':') && beyond(m)));
  const opened = held.length && gone && !late.some(beyond) ? held : late;
  await tab.mouse.up();
  await tab.mouse.move(0, 0);
  return {opened, box, any: there || past || opened.some(beyond)};
}

// What a frame cuts of [item]'s opened part, and the height its frame needs to show it with the example at the top.
async function openedCut(at, item) {
  const [width, height, top] = item.frame;
  const roomy = await open(at, item, width, TALL, true);
  // A layer as tall as half the window is a barrier that closes the part when tapped, not the part.
  roomy.opened = roomy.opened.filter(n => n.height < TALL / 2);
  // In a wider window it may be drawn in place, as Liquid Glass's date is typed on a desktop.
  if (!roomy.any && !item.tightest) return {openCut: []};
  if (!roomy.any) throw new Error('nothing opened');
  const reach = Math.max(roomy.box?.bottom ?? 0, ...roomy.opened.map(n => n.bottom));
  // A sheet that rises from the window's foot opens there in any frame: it needs a frame as tall as itself.
  const sheet = reach >= TALL - 2;
  const openNeed = sheet
    ? Math.ceil(TALL - (roomy.opened.length ? Math.min(...roomy.opened.map(n => n.top)) : roomy.box.top))
    : Math.ceil(reach) + OPEN_MARGIN;
  const framed = await open(at, item, width, height, top);
  // A sheet may draw all of its rows lower in a low window, and be narrower. One row that is lower than the others are is cut.
  const ratios = roomy.opened.map(n => framed.opened.find(m => m.key === n.key)?.height / n.height).filter(ratio => ratio <= 1).sort((a, b) => a - b);
  const lower = ratios[Math.floor(ratios.length / 2)] ?? 1;
  const cut = [];
  const shown = [...framed.opened];
  for (const n of item.scrolls ? [] : roomy.opened) {
    const i = shown.findIndex(m => m.key === n.key && m.width >= n.width * .8 && m.height >= n.height * lower - 1 &&
      m.top >= -0.5 && m.bottom <= height + 0.5);
    if (i < 0) cut.push(n.key.replace(/^[^:]*:/, '') || n.key);
    else shown.splice(i, 1);
  }
  if (!sheet && framed.box && framed.box.bottom >= height - 1) cut.push('its foot');
  return {openNeed, openCut: cut, openNodes: roomy.opened.length, ...(sheet ? {openSheet: true} : {})};
}

// The shader programs built since this was asked last.
const built = tab => tab.evaluate(() => {
  const built = window.programsBuilt;
  window.programsBuilt = 0;
  return built;
}).catch(() => 0);

// What is measured of [item], with a sentence for each thing that is cut.
async function check(at, item) {
  const [width, height] = item.frame;
  const wrong = [];
  await built(at.tab);
  const {height: own} = await show(at, item, width, TALL);
  const programs = await built(at.tab);
  if (programs > MOST_PROGRAMS) wrong.push(`it has the browser build ${programs} shader programs`);
  const need = Math.ceil(own) + 2 * PADDING;
  const found = {need, programs};
  if (item.ahead) {
    await show(at, item, width, height);
    const from = await at.tab.evaluate(() => {
      liftFinger();
      return flutterFrames.drawn;
    });
    await atRest(at);
    found.ahead = await at.tab.evaluate(from => flutterFrames.drawn - from, from);
  }
  if (own >= TALL - 2 * PADDING - 1) {
    found.cut = await cutAt(at, item, width, height);
    if (found.cut.length) wrong.push(`its ${height} px frame cuts ${found.cut.join(', ')}`);
  } else if (need > height) {
    wrong.push(`needs ${need} px, its frame is ${height} px`);
  }
  if (item.opens) {
    Object.assign(found, await openedCut(at, item));
    if (found.openCut.length) {
      wrong.push(`opened, its ${height} px frame cuts ${found.openCut.join(', ')}` + (found.openSheet
        ? `; a sheet from the foot ${found.openNeed} px tall` : `; it needs ${found.openNeed} px with the example at the top`));
    }
  }
  return {found, wrong};
}

// Each example in its windows, one look after another: a tab loads each look's code once.
const items = [];
for (const look of Object.keys(lookData)) {
  const ahead = new Set();
  for (const page of pages.filter(page => takes(look, page))) {
    const at = frames[page][look] ?? frames[page][''];
    for (const example of examplesOf(page, look)) {
      const tightest = (a, b) => at[a][example][1] - at[b][example][1] || at[a][example][0] - at[b][example][0];
      const [first] = Object.keys(WINDOWS).sort(tightest);
      const widths = args.widths === 'one' ? [first] : args.widths.split(',');
      const {opens, opensIn, opensNotIn, opensHeld, scrollsIn, openText, opener} = manifests[page];
      const names = list => list?.some(name => name === look || name === `${look}/${example}`);
      for (const js of lookData[look].wasm && ALSO_JS.includes(page) ? [false, true] : [false]) {
        for (const width of widths) {
          items.push({look, page, example, width, frame: at[width][example], tightest: width === first, scrolls: names(scrollsIn), held: names(opensHeld), openText, opener, js,
            ahead: !ahead.has(js) && !!ahead.add(js),
            opens: (opensIn && !names(opensIn)) || names(opensNotIn) ? null : opens});
        }
      }
    }
  }
}

// As a popup goes, the browser can give the app the focus back in the same frame. Flutter then throws while it looks for the
// first control (flutter/flutter#194056), once in some hundred examples. A fault of ours throws every time.
const FOCUS_LOST = /^console error: (Null check operator used on a null value|\s+at )/;
let twice = 0;

const report = [];
await each(items, async (item, at) => {
  const where = `${item.look} ${item.page}/${item.example} ${item.width}${item.js ? ', in JavaScript' : ''}`;
  const began = Date.now();
  const checked = async item => {
    const {found, wrong} = await check(at, item).catch(error => {
      at.build = null;
      return {found: {}, wrong: [String(error.message ?? error).split('\n')[0]]};
    });
    return {found, wrong: [...wrong, ...at.logged.splice(0)]};
  };
  let {found, wrong} = await checked(item);
  if (wrong.length && wrong.every(what => FOCUS_LOST.test(what))) {
    twice++;
    console.log(`AGAIN ${where}: ${wrong[0]}`);
    // It may come from the example before, as that one is left: both once more, in a fresh page.
    at.build = null;
    const before = at.before ? (await checked(at.before)).wrong : [];
    ({found, wrong} = await checked(item));
    wrong.unshift(...before);
  }
  at.before = item;
  report.push({...item, ...found, ms: Date.now() - began});
  for (const what of wrong) fault(where, what);
}, async () => {
  const tab = await browser.newPage({viewport: {width: 390, height: TALL}});
  await countFrames(tab);
  await giveFinger(tab);
  await tab.addInitScript(() => {
    // Flutter then falls back to the JavaScript build.
    if (new URLSearchParams(location.search).has('js')) WebAssembly.validate = () => false;
    window.programsBuilt = 0;
    const link = WebGL2RenderingContext.prototype.linkProgram;
    WebGL2RenderingContext.prototype.linkProgram = function (program) {
      window.programsBuilt++;
      return link.call(this, program);
    };
  });
  if (args.slow) await (await tab.context().newCDPSession(tab)).send('Emulation.setCPUThrottlingRate', {rate: Number(args.slow)});
  const loading = new Set();
  tab.on('request', request => loading.add(request));
  for (const over of ['requestfinished', 'requestfailed']) tab.on(over, request => loading.delete(request));
  return {tab, loading, logged: errorsOf(tab), decoder: await browser.newPage()};
});
if (args.out) fs.writeFileSync(args.out, JSON.stringify(report, null, 1));
await end(`${items.length} examples, ${twice || 'none'} opened a second time for Flutter's focus error`);
