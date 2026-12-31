// Checks on the built site that what stands side by side belongs together: of two controls in one row (buttons, links with
// a face, fields, selects, chips, switches) the drawn boxes are equally high and on one line, a label stands on its
// control's line, boxes under each other share their edges, and no words are cut or run out of their box.
//
// It opens every kind of page at each of WIDTHS, and what opens on it: the menu, the search, a page's code, Adjust with a
// setting changed, and Stint's settings. The pages that repeat are opened in three design systems, Adjust in all of them.
// The apps in the pages are left out. page_layout_test.mjs has what is particular to one row.
//
// How to run it is in browser_check.mjs; --looks gloss opens the pages of that design system alone. It has three options
// more: --widths 360,1440; --shots dir saves each page; --css site/tool/site.css tries a style sheet on a site that was built
// before it. It exits with 1 when it finds something, and names each pair once with the pages and widths where it stands.
import fs from 'node:fs';
import {lookData as data, start} from './browser_check.mjs';

const {args, asked, base, browser, each} = await start({
  widths: {type: 'string', default: '360,402,834,1024,1280,1440,1920,2560'},
  css: {type: 'string'},
  shots: {type: 'string'},
});
const WIDTHS = args.widths.split(',').map(Number);
const LOOKS = args.looks?.split(',') ?? ['gloss', 'liquid_glass', 'terminal'];
const ALL = args.looks?.split(',') ?? Object.keys(data);

// Runs in the page: what is wrong with what stands side by side, as sentences.
function readNeighbours() {
  const found = [];
  const box = element => element.getBoundingClientRect();
  const solid = colour => colour !== 'transparent' && !/, 0\)$/.test(colour);
  const wide = document.documentElement.clientWidth;
  const shown = element => {
    if (!element.checkVisibility({checkOpacity: true, checkVisibilityCSS: true}) || element.closest('.sr-only, .skip')) return false;
    const {width, height, right, left} = box(element);
    return width > 1 && height > 1 && right > 0 && left < wide;
  };
  const named = element => '"' + ((element.matches('select') ? element.selectedOptions[0]?.textContent : element.textContent) ||
    element.getAttribute('aria-label') || element.placeholder || element.className).replace(/\s+/g, ' ').trim().slice(0, 28) + '"' +
    (element.id ? '#' + element.id : element.classList[0] ? '.' + element.classList[0] : '');
  const round = number => Math.round(number * 10) / 10;

  // The box that is drawn: the element's own, or one of its pseudo-elements that covers it; null: words alone.
  function face(element) {
    const own = box(element);
    for (const part of [null, '::before', '::after']) {
      const style = getComputedStyle(element, part);
      if (part && (style.content === 'none' || style.position !== 'absolute')) continue;
      const lined = ['Top', 'Bottom'].every(side => parseFloat(style['border' + side + 'Width']) > 0 && solid(style['border' + side + 'Color']));
      if (!lined && !solid(style.backgroundColor) && style.boxShadow === 'none') continue;
      if (!part) return {top: own.top, bottom: own.bottom, left: own.left, right: own.right};
      const at = side => parseFloat(style[side]) || 0;
      const drawn = {top: own.top + at('top'), bottom: own.bottom - at('bottom'), left: own.left + at('left'), right: own.right - at('right')};
      if (drawn.bottom - drawn.top > own.height * .5 && drawn.right - drawn.left > own.width * .8) return drawn;
    }
    return null;
  }
  // The lines of an element's words, and the baseline of the first.
  const pen = document.createElement('canvas').getContext('2d');
  function words(element) {
    const walk = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
    const lines = [];
    let line = null;
    for (let node = walk.nextNode(); node; node = walk.nextNode()) {
      const own = node.parentElement;
      if (!node.textContent.trim() || own.closest('.sr-only, [aria-hidden=true]') || !shown(own) || own.closest('option')) continue;
      const range = document.createRange();
      range.selectNodeContents(node);
      const rects = [...range.getClientRects()].filter(rect => rect.width > 1);
      if (!rects.length) continue;
      lines.push(...rects.map(rect => ({top: rect.top, bottom: rect.bottom, left: rect.left, right: rect.right})));
      if (!line) {
        const style = getComputedStyle(own);
        pen.font = `${style.fontStyle} ${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;
        const {fontBoundingBoxAscent: up, fontBoundingBoxDescent: down} = pen.measureText('x');
        line = rects[0].top + (rects[0].height - up - down) / 2 + up;
      }
    }
    return {lines, line};
  }

  // Everything that can be pressed or filled in, and the words that stand in a row with it.
  const CONTROLS = 'button, summary, select, input:not([type=hidden]), .search, .segc, a, [role=switch]';
  const items = [];
  for (const element of document.querySelectorAll(CONTROLS)) {
    if (!shown(element) || element.closest('.stage, pre') || element.parentElement.closest('.search, summary, button')) continue;
    const drawn = element.matches('input[type=range]') ? null : face(element);
    if (element.matches('a') && !drawn && getComputedStyle(element.parentElement).display.indexOf('flex') < 0) continue;
    items.push({element, drawn, ...words(element)});
  }
  for (const element of document.querySelectorAll('label, span, p, h1, h2, h3, strong, output, small, code, kbd')) {
    if (!shown(element) || element.closest(CONTROLS + ', .stage, pre') || ![...element.childNodes].some(node => node.nodeType === 3 && node.textContent.trim())) continue;
    let place = element;
    while (getComputedStyle(place).display === 'inline' && place.parentElement) place = place.parentElement;
    if (!/flex|grid/.test(getComputedStyle(place.parentElement ?? place).display) && !/flex|grid/.test(getComputedStyle(element.parentElement).display)) continue;
    const {lines, line} = words(element);
    if (lines.length === 1) items.push({element, drawn: null, lines, line, plain: true});
  }
  for (const item of items) {
    const all = item.lines;
    item.at = item.drawn ?? (all.length ? {
      top: Math.min(...all.map(l => l.top)), bottom: Math.max(...all.map(l => l.bottom)),
      left: Math.min(...all.map(l => l.left)), right: Math.max(...all.map(l => l.right)),
    } : box(item.element));
    item.middle = (item.at.top + item.at.bottom) / 2;
  }
  const tall = ({at}) => at.bottom - at.top;
  const over = (a, b, from, to) => Math.min(a[to], b[to]) - Math.max(a[from], b[from]);
  const apart = (a, b) => a.element.contains(b.element) || b.element.contains(a.element);
  const layer = ({element}) => element.closest('.settings.open, .docked, .mast, #sidebar, .stage') ?? document.body;

  for (const a of items) {
    const right = items.filter(b => b !== a && !apart(a, b) && layer(a) === layer(b) && b.at.left >= a.at.right - 1 &&
      over(a.at, b.at, 'top', 'bottom') > Math.min(tall(a), tall(b)) * .5);
    const b = right.sort((x, y) => x.at.left - y.at.left)[0];
    if (b && !(a.plain && b.plain)) {
      const gap = b.at.left - a.at.right;
      const row = a.element.parentElement === b.element.parentElement;
      // A switch's box is as high as a slider with its name.
      const boxed = [a, b].some(({element}) => element.matches('.s-row')) && [a, b].some(({element}) => element.matches('input[type=range]'));
      if (!boxed && (gap <= 40 || row)) {
        const pair = named(a.element) + ' | ' + named(b.element);
        if (a.drawn && b.drawn) {
          if (Math.abs(tall(a) - tall(b)) > .5) found.push(['height', pair, round(tall(a)) + ' and ' + round(tall(b)) + ' high']);
          else if (Math.abs(a.middle - b.middle) > .5) found.push(['line', pair, round(a.middle - b.middle) + ' px off each other\'s line']);
        } else if (Math.abs(a.middle - b.middle) > 1 && !(a.line && b.line && Math.abs(a.line - b.line) <= 1)) {
          found.push(['middle', pair, 'middles ' + round(a.middle - b.middle) + ' px apart' + (a.line && b.line ? ', words ' + round(a.line - b.line) : '')]);
        }
      }
    }
    // The next box under it, where both have a face and stand in one column.
    if (!a.drawn) continue;
    const under = items.filter(b => b.drawn && b !== a && !apart(a, b) && layer(a) === layer(b) && b.at.top >= a.at.bottom - 1 &&
      b.at.top - a.at.bottom <= 64 && over(a.at, b.at, 'left', 'right') > Math.min(a.at.right - a.at.left, b.at.right - b.at.left) * .5);
    const next = under.sort((x, y) => x.at.top - y.at.top)[0];
    // Only of boxes that fill their place: others start and end where words do.
    const fills = ({element, at}) => at.right - at.left > Math.max(120, box(element.parentElement).width * .9);
    if (!next || !fills(a) || !fills(next) || Math.abs(a.at.left - next.at.left) > 6 || Math.abs(a.at.right - next.at.right) > 6) continue;
    for (const side of ['left', 'right']) {
      const off = Math.abs(a.at[side] - next.at[side]);
      if (off > .5) found.push(['edge', named(a.element) + ' over ' + named(next.element), `${side} edges ${round(off)} px apart`]);
    }
  }

  // Words that are cut, or run out of their box or the page.
  for (const {element, drawn, lines} of items) {
    for (const own of [element, ...element.querySelectorAll('*')]) {
      if (!shown(own) || own.closest('svg, .sr-only, option')) continue;
      const style = getComputedStyle(own);
      if (/hidden|clip/.test(style.overflowX) && own.scrollWidth > own.clientWidth + 1 && own.textContent.trim()) {
        found.push(['cut', named(element), `${own.scrollWidth} px of words in ${own.clientWidth}`]);
      }
    }
    if (element.matches('select')) {
      const style = getComputedStyle(element);
      pen.font = `${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;
      const need = pen.measureText(element.selectedOptions[0]?.textContent ?? '').width;
      const room = element.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight);
      if (need > room + .5) found.push(['cut', named(element), `${round(need)} px of words in ${round(room)}`]);
    }
    // A command scrolls in its box.
    if (element.closest('.pub-add')) continue;
    const inside = drawn ?? {left: 0, right: wide, top: -1e6, bottom: 1e6};
    if (lines.some(l => l.left < inside.left - .5 || l.right > inside.right + .5 || l.top < inside.top - 2 || l.bottom > inside.bottom + 2)) {
      found.push(['over', named(element), 'its words run out of its box']);
    }
  }
  return found;
}

const faults = new Map();
let read = 0;
const settled = tab => tab.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(done, 30))))
  .then(() => Promise.all(document.getAnimations().map(moving => moving.finished.catch(() => {})))));

// One page in one window: [act] opens what is to be looked at and returns false where that isn't there.
async function look(tab, name, width, act) {
  await tab.setViewportSize({width, height: width < 700 ? 860 : 1000});
  await settled(tab);
  if (act && await act(tab, width) === false) return;
  await settled(tab);
  read++;
  for (const [kind, what, how] of await tab.evaluate(readNeighbours)) {
    const key = kind + ': ' + what;
    if (!faults.has(key)) faults.set(key, new Map());
    const at = faults.get(key);
    at.set(how, [...(at.get(how) ?? []), name + ' ' + width]);
  }
  if (args.shots) {
    fs.mkdirSync(args.shots, {recursive: true});
    await tab.screenshot({path: `${args.shots}/${name.replaceAll('/', '_')}-${width}.png`});
  }
}
const click = async (tab, where) => await tab.locator(where).first().isVisible() && (await tab.locator(where).first().click(), true);
async function openSearch(tab) {
  if (!await tab.locator('.search input').first().isVisible() && await tab.locator('.menu-button').getAttribute('aria-expanded') !== 'true') await click(tab, '.menu-button');
  await tab.locator('#sidebar .search input').fill('sel');
}
async function changeAdjust(tab) {
  const first = tab.locator('#adjust [data-setting], #adjust [role=radio]').first();
  if (!await click(tab, '#customise')) await click(tab, '.adjust-open');
  if (!await tab.locator('#adjust').isVisible()) return false;
  if (await tab.locator('details#adjust:not([open])').count()) await tab.locator('#adjust > summary').click();
  if (!await first.isVisible() || await tab.locator('.adjust-reset').first().isVisible()) return;
  const range = tab.locator('#adjust input[type=range]:visible').first();
  if (await range.count()) { await range.focus(); await tab.keyboard.press(await range.evaluate(r => r.value === r.max) ? 'ArrowLeft' : 'ArrowRight'); }
}

const JOBS = [
  ...(args.looks ? [] : [
    ['home', '', null], ['looks', 'looks/', null], ['presets', 'presets/', null],
    ['missing', 'no/such/page/', null], ['menu', 'button/', (tab, width) => width < 1100 && click(tab, '.menu-button[aria-expanded=false]')],
    ['search', 'button/', openSearch],
  ]),
  ...LOOKS.flatMap(id => [
    ['look ' + id, `looks/${id}/`, null], ['component ' + id, `button/${id}/`, null], ['long ' + id, `date-range-picker/${id}/`, null],
    ['code ' + id, `button/${id}/`, tab => click(tab, '.example-tabs [aria-selected=false]').then(() => {})],
    ['preset ' + id, `presets/${id}/${Object.keys(data[id].styles ?? {}).at(-1)}/`, null],
    ['style ' + id, `presets/${id}/${Object.keys(data[id].styles ?? {}).at(-1)}/`, changeAdjust],
    ['stint ' + id, `stint/?look=${id}`, null],
  ]),
  ...ALL.flatMap(id => [
    ['adjust ' + id, `button/${id}/`, changeAdjust], ['settings ' + id, `stint/?look=${id}`, changeAdjust],
  ]),
].filter(([name]) => asked(name.split(' ')[0]));

await each(JOBS, async ([name, path, act]) => {
  const tab = await browser.newPage({viewport: {width: WIDTHS[0], height: 900}});
  await tab.route(/\/examples(-wasm)?\//, route => route.abort());
  if (args.css) await tab.route(/\/site\.css/, route => route.fulfill({contentType: 'text/css', body: fs.readFileSync(args.css, 'utf8')}));
  try {
    for (const width of WIDTHS) {
      // What opens over a page is opened anew in each window.
      if (act || width === WIDTHS[0]) {
        await tab.setViewportSize({width, height: 900});
        await tab.goto(base + path, {waitUntil: 'load'});
        await tab.evaluate(() => document.fonts.ready);
      }
      await look(tab, name, width, act);
    }
  } catch (error) {
    faults.set('error: ' + name, new Map([[error.message.split('\n')[0], [name]]]));
  }
  await tab.close();
});
await browser.close();
for (const [key, ways] of [...faults].sort()) {
  console.log(key);
  for (const [how, where] of ways) console.log('    ' + how + ' (' + where.length + '): ' + where.slice(0, 9).join(', ') + (where.length > 9 ? ' …' : ''));
}
console.log(faults.size ? `${faults.size} faults on ${read} pages` : `${read} pages, no faults`);
process.exitCode = faults.size ? 1 : 0;
