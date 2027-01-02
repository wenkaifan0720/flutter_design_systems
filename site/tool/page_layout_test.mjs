// Checks that the pages around the previews stand right from a small phone's width to a large screen's: nothing in the
// header or in a row of tools wraps, touches its neighbour, is cut or runs past the page.
//
// Every kind of page (PAGES) is opened at each of WIDTHS, and has its rows read at 834 and 1920 besides. The home page,
// Stint and a component's page are also dragged from wide to narrow and back in one window. Beside the rows it checks what a
// page alone can show, each rule beside its code:
//
// - every page: the first stops of Tab, the menu, the copy buttons;
// - Stint: the app in its place, the bar, the settings in wider letters and in larger text, the drawn phone (phone_test.mjs);
// - Presets and a preset's page: the filter, the search, light and dark, the preview on a phone and on a desktop, the code;
// - a design system's page: its two apps, each on a drawn phone;
// - addresses: a preset's old name, day and night for light and dark.
//
// How to run it is in browser_check.mjs; --share 1/2 does every second thing, and --looks gloss opens Stint, a component,
// the page and a preset of that design system alone, at three widths. It has four options more: --widths 360,1440;
// --shots dir saves each page at each width; --letters 104 draws every word 4% larger than it is. Linux draws some up to 3%
// wider than a Mac, and a page that leans on a Mac's widths then fails there too. --css site/tool/site.css tries a style sheet
// on a site that was built before it.
import fs from 'node:fs';
import {lookData, PATIENCE_MS, start} from './browser_check.mjs';
import {phoneParts} from './phone_test.mjs';

const {args, asked, base, browser, each, end, fault, looks} = await start({
  widths: {type: 'string'},
  shots: {type: 'string'},
  letters: {type: 'string'},
  css: {type: 'string'},
});
// Among them both sides of 700 and of 1200, where the pages change. That is no design system's own: for one, three are enough.
const WIDTHS = (args.widths ?? (args.looks ? '360,1024,1440' : '360,402,640,699,700,768,1024,1199,1200,1280,1440,2560')).split(',').map(Number);
// A page opened at the one width has its rows read at the other as well, without a reload.
const PASSING = {768: 834, 2560: 1920};
const heightFor = width => width < 700 ? 860 : width < 1100 ? 1000 : 900;

// Each kind of page, in the looks with the longest names, styles and palettes.
const KINDS = Object.entries({
  home: '?look=material_expressive',
  stint: 'stint/?look=ledger',
  'stint-tablet': 'stint/?look=civic&width=820',
  'stint-expressive': 'stint/?look=material_expressive&width=1440&lang=ar',
  component: 'button/?look=lacquer',
  'component-styles': 'button/?look=minimal',
  'component-long': 'date-range-picker/?look=material_expressive',
  'component-reference': 'action-sheet/?look=cupertino',
  look: 'looks/fluent2/',
  'look-long': 'looks/material_expressive/',
  'look-pictures': 'looks/liquid_glass/',
  'look-reference': 'looks/material/',
  guide: 'looks/fluent2/coming-from-fluent-ui/',
  looks: 'looks/',
  presets: 'presets/',
  preset: 'presets/minimal/bento/',
  'preset-long': 'presets/hologram/full_projection/?theme=night',
  'preset-dark': 'presets/carbon/g100/',
  'preset-arcade': 'presets/keycap/arcade/',
  'preset-piano': 'presets/gloss/grand_piano/',
  'preset-credit': 'presets/fluent2/high_contrast/',
  missing: 'no/such/page/',
});
// The pages a look has of its own, named by their kind and the look.
const pagesOf = look => {
  const [, preset] = Object.keys(lookData[look].styles ?? {});
  return [
    ['stint ' + look, `stint/?look=${look}`],
    ['component ' + look, `button/?look=${look}`],
    [(lookData[look].wasm ? 'look-pictures ' : preset ? 'look ' : 'look-reference ') + look, `looks/${look}/`],
    ...(preset ? [['preset ' + look, `presets/${look}/${preset}/`]] : []),
  ];
};
const kindOf = name => name.split(' ')[0];
const PAGES = (args.looks ? looks.flatMap(pagesOf) : KINDS).filter(([name]) => asked(kindOf(name)));

// Runs in the page: what is wrong with its rows, as sentences.
function readRows() {
  const problems = [];
  const seen = element => element.getClientRects().length > 0 && getComputedStyle(element).visibility !== 'hidden';
  const box = element => element.getBoundingClientRect();
  const named = element => {
    const words = (element.textContent || element.getAttribute('aria-label') || '').replace(/\s+/g, ' ').trim().slice(0, 30);
    return '"' + (words || element.className) + '"';
  };
  const wide = document.documentElement.clientWidth;
  if (document.documentElement.scrollWidth > wide) {
    problems.push(`the page is ${document.documentElement.scrollWidth} px wide in a ${wide} px window`);
  }

  // The words of [element] stand on one line and none of them is cut. Only the command for a skill, longer than a phone is
  // wide, scrolls in its box.
  function oneLine(element, where) {
    const scrolls = element.matches('.pub-add code') && element.textContent.startsWith('dart run skills@');
    const walk = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
    const lines = [];
    for (let node = walk.nextNode(); node; node = walk.nextNode()) {
      if (!node.textContent.trim() || !seen(node.parentElement) || node.parentElement.closest('.sr-only')) continue;
      // A sign's words, for a screen reader alone.
      if (getComputedStyle(node.parentElement).clipPath === 'inset(50%)') continue;
      const range = document.createRange();
      range.selectNodeContents(node);
      const rects = [...range.getClientRects()].filter(r => r.width > 1);
      lines.push(...rects);
      const own = node.parentElement;
      if (!scrolls && own.scrollWidth > own.clientWidth + 1 && getComputedStyle(own).overflowX !== 'visible') {
        problems.push(`${where}: ${named(own)} is cut`);
      }
      const outer = box(element);
      if (!scrolls && rects.some(r => r.left < outer.left - 1 || r.right > outer.right + 1)) {
        problems.push(`${where}: ${named(element)} runs past its box`);
      }
    }
    if (lines.some(a => lines.some(b => a.top >= b.bottom - 2))) problems.push(`${where}: ${named(element)} wraps`);
  }

  // The [items] of a row share a line, stand at least [gap] apart and stay inside [frame].
  function oneRow(where, items, {gap = 4, frame = {left: 0, right: wide}} = {}) {
    const shown = items.filter(seen);
    const boxes = shown.map(box);
    for (const [i, a] of boxes.entries()) {
      oneLine(shown[i], where);
      if (a.left < frame.left - 1 || a.right > frame.right + 1) problems.push(`${where}: ${named(shown[i])} runs past the row`);
      for (const [j, b] of boxes.entries()) {
        if (j <= i) continue;
        if (Math.abs((a.top + a.bottom) / 2 - (b.top + b.bottom) / 2) > 3) {
          problems.push(`${where}: ${named(shown[j])} is on another line than ${named(shown[i])}`);
        } else if (Math.max(a.left, b.left) - Math.min(a.right, b.right) < gap) {
          problems.push(`${where}: ${named(shown[i])} and ${named(shown[j])} are less than ${gap} px apart`);
        }
      }
    }
    return boxes;
  }
  const all = selector => [...document.querySelectorAll(selector)].filter(seen);

  // The page's title and the button that copies its text.
  const pageText = document.querySelector('.page-text');
  if (pageText) {
    oneRow('title', [...pageText.querySelectorAll('.copy-page, a')], {gap: 8, frame: box(pageText)});
    const title = document.querySelector('.page-head h1');
    const {height} = box(title);
    if (Math.max(box(title).left, box(pageText).left) < Math.min(box(title).right, box(pageText).right) &&
      box(pageText).top < box(title).bottom) problems.push('title: the button stands on it');
    pageText.style.display = 'none';
    if (box(title).height < height - 1) problems.push('title: it wraps for the button');
    pageText.style.display = '';
  }

  // The header.
  const mast = document.querySelector('.mast');
  const gutter = parseFloat(getComputedStyle(mast).paddingLeft);
  const items = [...mast.querySelectorAll('.brand, .mast-nav a, .repo-link, .menu-button')];
  // The links stand side by side with their padding between them.
  // A headless browser hides the scroll bar whose room the Presets page keeps: its page is narrower than its window.
  const edge = box(document.documentElement).right - gutter;
  const bars = oneRow('header', items, {gap: 0, frame: {left: gutter, right: edge + 11}});
  if (box(mast).height > 60) problems.push(`header: ${box(mast).height} px tall`);
  if (new Set(bars.map(b => Math.round(b.height))).size > 1) {
    problems.push('header: boxes of ' + [...new Set(bars.map(b => Math.round(b.height)))].join(', ') + ' px');
  }
  if (Math.abs(bars[0].left - gutter) > 1) problems.push('header: the name is off the page\'s left margin');
  const menu = seen(mast.querySelector('.menu-button'));
  if (innerWidth < 700 && !menu) problems.push('header: no menu in a narrow window');
  if (innerWidth >= 700 && menu && document.body.dataset.page === 'stint') problems.push('header: a menu on Stint in a wide window');
  const last = items.filter(seen).at(-1);
  const end = box(last).right - (last.matches('.repo-link') ? parseFloat(getComputedStyle(last).paddingRight) : 0);
  if (Math.abs(end - edge) > 1) problems.push(`header: ${named(last)} is off the page's right margin`);
  for (const stop of document.querySelectorAll('.skip')) {
    if (stop !== document.activeElement && box(stop).bottom > 0) problems.push(`header: ${named(stop)} shows without the focus`);
  }

  // Rows of tools, by what stands in them.
  for (const [row, parts, gap] of [
    ['.home-actions', ':scope > a', 8], ['.look-pick', ':scope > *', 8], ['.look-links', ':scope > a', 12],
    ['.tools', '.frame-options, .environment', 4], ['.tools .frame-options', 'button', 1], ['.tools .environment', 'button', 1],
    ['.caption', ':scope > *', 8], ['.example-tabs', 'button', 8], ['.pub-add', ':scope > *', 4], ['.foot p', 'a', 16],
    ['.step-head', ':scope > *', 16], ['.stint-tools', ':scope > *', 8], ['.sg-head', ':scope > *', 8], ['.segc', '.opt', 0],
  ]) {
    for (const element of all(row)) {
      const {left, right} = box(element);
      oneRow(row, [...element.querySelectorAll(parts)], {gap: gap - .5, frame: {left, right}});
    }
  }
  // The close button's cross, not its target, ends on the column's edge.
  for (const element of all('.s-head')) {
    const {left, right} = box(element);
    oneRow('.s-head', [...element.children], {gap: 8, frame: {left, right: right + 10}});
  }
  for (const element of all('.stint-bar')) {
    const {left, right} = box(element);
    // One row down to 700. Under it the design systems and Customise have a second.
    oneRow('.stint-bar', [...element.children].filter(e => !e.matches('.stint-tools') || innerWidth >= 700), {gap: 8, frame: {left, right}});
    // The devices and light and dark, where the settings are folded away: named, as high as the controls beside them, and
    // the same chosen as in the settings.
    const signs = element.querySelector('.view-bar');
    if (seen(signs) !== innerWidth < 1200) problems.push('Stint: the bar ' + (seen(signs) ? 'has' : 'has no') + ' devices');
    for (const sign of signs.querySelectorAll('button')) if (!sign.title || !sign.textContent.trim()) problems.push(`Stint: ${sign.outerHTML.slice(0, 80)} has no name`);
    const tall = [...element.querySelectorAll('.segc, .look-select select, .customise')].filter(seen).map(box);
    if (tall.some(({top, height}) => Math.abs(height - tall[0].height) > .5 || (innerWidth >= 700 && Math.abs(top - tall[0].top) > .5))) {
      problems.push('Stint: controls of ' + tall.map(b => b.height + ' px at ' + b.top).join(', ') + ' in the bar');
    }
    for (const set of ['width', 'theme']) {
      const chosen = [...document.querySelectorAll(`[data-set="${set}"]`)].map(group => group.querySelector('[aria-checked="true"]')?.dataset.value);
      if (chosen.length !== 2 || chosen[0] !== chosen[1]) problems.push(`Stint: ${set} is ${chosen.join(' and ')}`);
    }
  }
  // Of segments, the chosen one is drawn as tall as their box.
  for (const group of all('.segc')) {
    const drawn = [group, ...group.children].map(part => {
      const {top, bottom} = getComputedStyle(part, '::before'), {top: from, bottom: to} = box(part);
      return [from + parseFloat(top), to - parseFloat(bottom)];
    });
    if (drawn.some(([top, bottom]) => Math.abs(top - drawn[0][0]) > .5 || Math.abs(bottom - drawn[0][1]) > .5)) problems.push(`.segc: ${named(group)} has parts of another height than its box`);
  }

  // Grids of choices: whole names, equal columns.
  for (const grid of all('.chips, .look-chips, .swatch-grid, .segc')) {
    const cells = [...grid.children].filter(seen);
    for (const cell of cells) oneLine(cell, grid.className);
    // Names of chips begin on one line, the bold one's too.
    for (const label of grid.querySelectorAll('.chip .lbl')) {
      if (!seen(label)) continue;
      const words = document.createRange();
      words.selectNodeContents(label);
      if (words.getBoundingClientRect().left - box(label).left > .5) problems.push(`${grid.className}: ${named(label)} begins beside the others' line`);
    }
    if (getComputedStyle(grid).display === 'grid') {
      const widths = cells.filter(c => getComputedStyle(c).gridColumnEnd !== '-1').map(c => Math.round(box(c).width));
      if (Math.max(...widths) - Math.min(...widths) > 1) problems.push(`${grid.className}: columns of ${[...new Set(widths)].join(', ')} px`);
    } else if (grid.matches('.chips')) {
      // They may take a second row; none gives up its own room.
      for (const cell of cells) {
        const room = box(cell).right - box(cell.querySelector('.lbl')).right;
        if (room < 8) problems.push(`chips: ${named(cell)} has ${room.toFixed(1)} px after its words`);
      }
    } else if (cells.some(c => Math.abs(box(c).top - box(cells[0]).top) > 1)) {
      problems.push(`${grid.className}: wraps`);
    }
  }

  // The groups of looks: the name apart from its looks, and one set of columns for all.
  const picks = all('.pick');
  for (const pick of picks) {
    const [name, looks] = [...pick.children].map(box);
    if (Math.max(looks.left - name.right, looks.top - name.bottom) < 6) problems.push(`.pick: ${named(pick.children[0])} touches its looks`);
  }
  const columns = picks.map(pick => getComputedStyle(pick.querySelector('.look-chips')).gridTemplateColumns);
  if (new Set(columns).size > 1) problems.push('.pick: groups of different columns');

  // The settings beside or over Stint: one column.
  const settings = document.querySelector('#settings');
  if (settings && seen(settings)) {
    const column = box(settings.querySelector('.sg-head'));
    for (const control of settings.querySelectorAll('.look-select, .chips, .segc, .s-rows, .s-row')) {
      if (!seen(control) || control.matches('.s-row *')) continue;
      const {left, right} = box(control);
      const inset = control.matches('.s-row') ? 1 : 0;
      if (Math.abs(left - column.left - inset) > 1 || Math.abs(right - column.right + inset) > 1) {
        problems.push(`settings: ${control.className} is not as wide as the column`);
      }
    }
  }

  // Stint's app in its place.
  const stage = document.querySelector('.study .stage');
  if (stage && seen(stage)) {
    const place = box(stage);
    const app = box(stage.querySelector('.viewport'));
    const label = document.querySelector('.stint-bar .frame-size');
    const link = box(document.querySelector('.stint-bar .open-preview'));
    const scale = app.width / stage.querySelector('iframe').clientWidth;
    const device = document.querySelector('[data-set="width"] [aria-checked="true"]').textContent;
    // Where the bar is full the label goes first.
    if (label.hidden === Math.abs(scale - 1) > .005) problems.push(`Stint: drawn at ${Math.round(scale * 100)}%, and the label says ${label.hidden ? 'nothing' : label.textContent}`);
    if (innerWidth < 700) {
      if (device !== 'Phone') problems.push(`Stint: ${device} in a narrow window`);
      if (place.top > 160) problems.push(`Stint: the app starts at ${Math.round(place.top)} px`);
      if (Math.abs(innerHeight - place.bottom) > 1 || place.left > .5 || place.right < wide - .5) problems.push('Stint: the app doesn\'t reach the window\'s edges');
    } else {
      if (Math.abs(place.top - 112) > 1) problems.push(`Stint: the app starts at ${place.top} px, not under one row`);
      const [room, depth] = [stage.clientWidth, stage.clientHeight];
      const drawn = Math.min(1, room / 820);
      const [across, down] = {
        Desktop: [room, depth],
        Tablet: [820 * drawn, Math.min(1180 * drawn, drawn === 1 ? depth - 32 : depth)],
        Phone: stage.querySelector('.drawn-phone') ? [402 * scale, 874 * scale] : [390, Math.min(844, depth - 32)],
      }[device];
      if (Math.abs(app.width - across) > 2 || Math.abs(app.height - down) > 2) {
        problems.push(`Stint: ${device} is ${Math.round(app.width)} × ${Math.round(app.height)} px, not ${Math.round(across)} × ${Math.round(down)}`);
      }
      if (Math.abs(app.left + app.right - place.left - place.right) > 2 || Math.abs(app.top + app.bottom - place.top - place.bottom) > 2) {
        problems.push(`Stint: ${device} is off the middle`);
      }
      const edge = settings && getComputedStyle(settings).position !== 'fixed' ? box(settings).left : wide;
      const margins = innerWidth > 760 ? [place.left, edge - place.right, innerHeight - place.bottom] : [];
      if (margins.length && Math.max(...margins) - Math.min(...margins) > 1) problems.push(`Stint: margins of ${margins.map(Math.round).join(', ')} px`);
    }
    if (innerWidth >= 1200 && Math.abs(link.right - place.right) > 1) problems.push('Stint: the full-app link is off the app\'s right edge');
  }
  // An empty field says in full what it is for.
  const pen = document.createElement('canvas').getContext('2d');
  for (const field of all('input[placeholder]')) {
    const {font, paddingLeft, paddingRight} = getComputedStyle(field);
    pen.font = font;
    const [words, room] = [pen.measureText(field.placeholder).width, field.clientWidth - parseFloat(paddingLeft) - parseFloat(paddingRight)];
    if (words > room) problems.push(`"${field.placeholder}" is cut: ${Math.round(words)} px in ${Math.round(room)}`);
  }
  // The arrow of a link that leads away stands beside its last word.
  for (const arrow of all('a > span[aria-hidden="true"]')) {
    if (arrow.textContent !== '↗' || arrow.previousSibling?.nodeType !== Node.TEXT_NODE) continue;
    const words = document.createRange();
    words.selectNodeContents(arrow.previousSibling);
    const last = [...words.getClientRects()].filter(r => r.width > 1).at(-1);
    if (last && box(arrow).top >= last.bottom - 2) problems.push(`the arrow of ${named(arrow.parentElement)} stands on a line of its own`);
  }
  for (const sample of all('pre.setup, .look-facts > pre')) {
    if (sample.scrollWidth > sample.clientWidth) problems.push('the sample scrolls sideways');
  }
  return [...new Set(problems)];
}

// Runs in the page: what is wrong with the rows of Stint's settings, the system's and those of accessibility. In [large]
// text a row is as high as it has to be, and its control may stand under its name. Four choices always do, as wide as the row.
function readSettings(large) {
  const settings = document.querySelector('#settings');
  if (getComputedStyle(settings).visibility === 'hidden') return [];
  const problems = [];
  const [row, inner] = innerWidth < 1200 ? [44, 34] : [36, 26];
  const off = (a, b) => Math.abs(a - b) > .5;
  for (const frame of settings.querySelectorAll('.s-rows')) {
    if (!frame.getClientRects().length) continue;
    const around = frame.getBoundingClientRect();
    for (const line of frame.children) {
      const [name, control] = line.children, one = line.getBoundingClientRect(), at = control.getBoundingClientRect();
      const range = document.createRange();
      range.selectNodeContents(name);
      const words = range.getBoundingClientRect(), says = name.textContent + ': ';
      if (at.left < around.left || at.right > around.right || control.scrollWidth > control.clientWidth + 1) problems.push(says + 'it runs out of its box');
      const parts = [...control.querySelectorAll('.lbl')].map(part => part.getBoundingClientRect());
      if (parts.some((part, i) => i && (part.left < parts[i - 1].right || off(part.top, parts[0].top)))) problems.push(says + 'its choices touch or wrap');
      const ends = around.right - 1 - at.right;
      if (off(ends, large ? parseFloat(getComputedStyle(line).paddingRight) : 8)) problems.push(says + `it ends ${ends} px inside the box`);
      if (at.top < words.bottom && at.left < words.right) problems.push(says + 'it stands on its name');
      if (large) continue;
      const shares = [...control.querySelectorAll('.opt')].map(part => part.getBoundingClientRect());
      const under = shares.length > 3, width = under ? around.width - 21 : 198;
      if (off(one.height, under ? row + 24 : row)) problems.push(says + `a row ${one.height} px high`);
      if (off(words.left, around.left + 12)) problems.push(says + `its name begins ${words.left - around.left - 1} px inside the box`);
      if (under ? at.top < words.bottom : off((words.top + words.bottom) / 2, (at.top + at.bottom) / 2)) problems.push(says + 'its middle is off its name\'s');
      if (control.matches('.box')) continue;
      if (off(at.width, width) || off(at.height, inner)) problems.push(says + `${at.width} × ${at.height} px`);
      if (shares.some(share => off(share.width, width / shares.length))) problems.push(says + 'choices of ' + shares.map(share => share.width).join(', ') + ' px');
      if (parts.some((part, i) => Math.min(part.left - shares[i].left, shares[i].right - part.right) < 5)) problems.push(says + 'a word less than 5 px from the edge of its share');
    }
  }
  return problems;
}

async function openTab(options) {
  const tab = await browser.newPage(options);
  if (args.letters || args.css) {
    await tab.route(/\/site\.css/, async route => {
      const css = args.css ? fs.readFileSync(args.css, 'utf8') : await (await route.fetch()).text();
      await route.fulfill({contentType: 'text/css', body: args.letters ? css.replaceAll('@font-face {', `@font-face {\n  size-adjust: ${args.letters}%;`) : css});
    });
  }
  return tab;
}
let checks = 0;
const check = (page, width, problems) => {
  checks++;
  for (const problem of problems) fault(`${page} at ${width}`, problem);
};
// Until the drawer with Stint's settings has come all the way, however long a busy computer takes over it.
const stands = async page => {
  await settled(page);
  await page.evaluate(() => Promise.all(document.getAnimations()
    .filter(moving => moving.effect.getComputedTiming().iterations !== Infinity).map(moving => moving.finished.catch(() => {}))).then(() => {}));
};
const settled = page => page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))));

// Until the app on Stint's page has named its palettes: their row comes then, and the settings under it make room.
const answers = page => page.waitForFunction(() => document.querySelector('[data-set="accent"] [role="radio"]'), null, {timeout: PATIENCE_MS});

async function open(tab, name, path) {
  await tab.goto(base + path, {waitUntil: 'load'});
  if (name.startsWith('stint')) {
    await answers(tab);
  } else if (name.startsWith('component')) {
    await tab.waitForFunction(() => !document.querySelector('#specimens').hasAttribute('aria-busy'), null, {timeout: PATIENCE_MS});
  }
  await tab.evaluate(() => document.fonts.ready);
}

// Opens the page [name] at [width] and does there what a reader does.
async function visit(name, path, width) {
  const kind = kindOf(name);
  const tab = await openTab({viewport: {width, height: heightFor(width)}});
  // Liquid Glass's pictures are looked at without its apps, which this browser would draw without a graphics card.
  if (kind === 'look-pictures') await tab.route('**/examples-wasm/**', route => route.abort());
  // What a page copies is read here, not put on the clipboard of whoever runs this.
  await tab.addInitScript(() => {
    navigator.clipboard.write = async ([item]) => {
      window.copiedText = await (await item.getType('text/plain')).text();
    };
    navigator.clipboard.writeText = async text => { window.copiedText = text; };
  });
  try {
    await open(tab, name, path);
    for (const wide of [PASSING[width], width].filter(Boolean)) {
      await tab.setViewportSize({width: wide, height: heightFor(wide)});
      await settled(tab);
      check(name, wide, await tab.evaluate(readRows));
      if (kind.startsWith('stint')) check(name, wide, await tab.evaluate(readSettings));
    }
    if (args.shots) {
      fs.mkdirSync(args.shots, {recursive: true});
      await tab.screenshot({path: `${args.shots}/${name}_${width}.png`});
    }

    // The first two stops.
    const stops = [];
    for (let i = 0; i < 2; i++) {
      await tab.keyboard.press('Tab');
      stops.push(await tab.evaluate(() => {
        const {top, left, right} = document.activeElement.getBoundingClientRect();
        return document.activeElement.textContent.trim() + (top >= 0 && left >= 0 && right <= innerWidth ? '' : ' (out of view)');
      }));
    }
    check(name, width, stops.join(', ') === 'Skip to content, Screen reader mode' ? [] : ['the first stops are ' + stops.join(', ')]);

    // The menu.
    if (await tab.locator('.menu-button').isVisible()) {
      await tab.click('.menu-button');
      const opened = await tab.evaluate(readRows);
      const menu = await tab.evaluate(() => {
        const {left, right, top, bottom} = document.querySelector('#sidebar').getBoundingClientRect();
        return left >= 0 && right <= innerWidth && bottom <= innerHeight + 1 &&
          Math.abs(top - document.querySelector('.mast').getBoundingClientRect().bottom) <= 1;
      });
      await tab.keyboard.press('Escape');
      const back = await tab.evaluate(() => document.activeElement.matches('.menu-button') &&
        !document.querySelector('#sidebar').getClientRects().length);
      check(name + ' with its menu open', width, [...opened, ...(menu ? [] : ['the menu is not under the header, inside the window']),
        ...(back ? [] : ['Escape does not close it and give the focus back'])]);
    }

    // Stint's drawer, and a larger device chosen in a narrow window.
    if (kind.startsWith('stint') && await tab.locator('#customise').isVisible()) {
      await tab.click('#customise');
      await stands(tab);
      check(name + ' with its settings open', width, [...await tab.evaluate(readRows), ...await tab.evaluate(readSettings)]);
      if (width < 700) {
        const [device, across, value] = kind === 'stint-tablet' ? ['Tablet', 820, 820] : ['Desktop', 1024, 1440];
        await tab.keyboard.press('Escape');
        await tab.click(`#view [data-set="width"] [data-value="${value}"]`);
        await settled(tab);
        const shown = () => tab.evaluate(() => document.querySelector('#study iframe').clientWidth);
        const chosen = await shown() === across;
        await tab.reload();
        await answers(tab);
        await settled(tab);
        check(name, width, [...(chosen ? [] : [device + ', chosen in a narrow window, is not shown']),
          ...(await shown() === across ? [] : [`a reload forgets the ${device} chosen in a narrow window`])]);
      }
    }
    if (kind === 'stint-tablet') {
      if (width < 1200 && !await tab.locator('#settings.open').count()) await tab.click('#customise');
      await stands(tab);
      const places = () => tab.evaluate(() => [...document.querySelectorAll('#settings :is(.sgroup, .s-row, .segc)')].map(e => JSON.stringify(e.getBoundingClientRect())).join());
      const before = await places();
      await tab.click('#settings [data-set="width"] [data-value="390"]');
      await settled(tab);
      check(name + ' with another device', width, await places() === before ? [] : ['the settings move']);
      const wider = await tab.addStyleTag({content: '* { letter-spacing: .022em !important; }'});
      check(name + ' in wider letters', width, await tab.evaluate(readSettings));
      await wider.evaluate(style => style.remove());
      // The text alone in another size, as a browser's text zoom draws it.
      for (const size of [1.5, 2]) {
        await tab.evaluate(async size => {
          const all = [...document.querySelectorAll('body, body *')];
          const sizes = all.map(e => parseFloat(e.dataset.size ??= parseFloat(getComputedStyle(e).fontSize)));
          all.forEach((element, i) => { element.style.fontSize = sizes[i] * size + 'px'; });
          await new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)));
        }, size);
        check(name + ' in text of ' + size * 100 + '%', width, await tab.evaluate(readSettings, true));
      }
    }

    // The home page's picture follows the look.
    if (kind === 'home') {
      const other = 'polariscope';
      if (await tab.locator('#start-look').isVisible()) await tab.selectOption('#start-look', other);
      else await tab.click(`.look-chips [data-look="${other}"]`);
      const follows = await tab.waitForFunction(look => {
        const picture = document.querySelector('.study-card img');
        return picture.src.includes('stint-' + look) && picture.naturalWidth > 0;
      }, other).then(() => true, () => false);
      const skill = await tab.evaluate(look => {
        const step = document.querySelector('#start-skill');
        const {skill} = document.querySelector(`[data-look="${look}"]`).dataset;
        return skill ? !step.hidden && step.querySelector('code').textContent.endsWith(' ' + skill) : step.hidden;
      }, other);
      check(name, width, [
        ...(follows ? [] : ['the picture is not of the picked look']),
        ...(skill ? [] : ['the command for the skill is not the picked look\'s']),
        ...await tab.evaluate(readRows),
      ]);
    }

    // The commands, as the pages offer them.
    for (const command of await tab.locator('.pub-add:visible').all()) {
      const line = await command.locator('code').textContent();
      await command.locator('.copy').click();
      const copied = await tab.waitForFunction(text => window.copiedText === text, line).then(() => true, () => false);
      const inside = await command.evaluate(box => {
        const [frame, copy] = [box, box.querySelector('.copy')].map(e => e.getBoundingClientRect());
        return copy.left >= frame.left && copy.right <= frame.right && frame.right <= innerWidth;
      });
      check(name, width, [
        ...(copied ? [] : [`Copy does not copy "${line}"`]),
        ...(inside ? [] : [`Copy runs out of the box of "${line}"`]),
      ]);
    }

    if (kind === 'presets') check(name, width, await presetsPage(tab, width));
    if (kind.startsWith('preset-') || kind === 'preset') check(name, width, await presetPage(tab));
    // Dark in light mode too, or at the foot alone: the phone's home bar is light on it.
    if (kind === 'preset-arcade' || kind === 'preset-piano') {
      check(name, width, await tab.evaluate(() =>
        getComputedStyle(document.querySelector('.phone-home')).fill === 'rgb(255, 255, 255)' ? [] : ['the home bar is dark on a dark foot']));
    }
    if (kind === 'look' || kind === 'look-long') check(name, width, await lookPhones(tab));
    // Where the labels stand beside their choices, the design system's stands in line with them.
    if (kind.startsWith('component')) {
      check(name, width, await tab.evaluate(() => {
        const row = [...document.querySelectorAll('.comp-bar .prow')].find(row => row.getClientRects().length);
        if (!row || getComputedStyle(row).gridTemplateColumns.split(' ').length < 2) return [];
        const off = document.querySelector('.comp-bar .look-select').getBoundingClientRect().left - row.querySelector('.chips').getBoundingClientRect().left;
        return Math.abs(off) > 1 ? [`the design system stands ${off.toFixed(1)} px beside the choices under it`] : [];
      }));
      // Under Desktop every design system draws a desktop's parts, however narrow the place.
      check(name, width, await tab.evaluate(() => {
        const example = document.querySelector('.example'), app = example.querySelector('iframe'), place = example.querySelector('.viewport');
        const drawn = app.getBoundingClientRect(), around = place.getBoundingClientRect();
        return [
          ...(example.querySelector('[data-width="1440"]').getAttribute('aria-pressed') === 'true' && app.contentWindow.innerWidth < 600 ?
            [`Desktop shows an app ${app.contentWindow.innerWidth} px wide`] : []),
          ...(Math.abs(drawn.width - around.width) > 1 || Math.abs(drawn.height - around.height) > 1 ? ['the preview does not fill its place'] : []),
        ];
      }));
    }
    if (kind === 'look-pictures') check(name, width, await tab.evaluate(phonePictures));

    // Copy page, on a component page in another look than the one it opened in.
    if (await tab.locator('.copy-page').count()) {
      if (kind === 'component') {
        await tab.selectOption('#look', 'frosted');
        await tab.waitForFunction(() => document.querySelector('#page-text').href.endsWith('/frosted.md')).catch(() => {});
      }
      const address = await tab.locator('#page-text').evaluate(link => link.href);
      const text = await (await tab.request.get(address)).text();
      // The note stays two seconds. The page writes down that it was there, so a busy computer can't look too late.
      await tab.evaluate(() => {
        const area = document.querySelector('.page-text');
        new MutationObserver(() => {
          window.copiedShown ||= area.querySelector('.copy-page.copied') !== null &&
            area.querySelector('[role="status"]').textContent === 'Copied';
        }).observe(area, {attributes: true, childList: true, characterData: true, subtree: true});
      });
      await tab.click('.copy-page');
      const copied = await tab.waitForFunction(() => window.copiedShown).then(() => true, () => false);
      const same = await tab.evaluate(() => window.copiedText) === text;
      check(name, width, [...(same ? [] : ['Copy page does not copy ' + address]),
        ...(kind === 'component' && !address.endsWith('/frosted.md') ? ['its text is ' + address + ', not the chosen look\'s'] : []),
        ...(copied ? [] : ['Copied is not shown and spoken'])]);
    }
  } catch (error) {
    check(name, width, ['the check broke: ' + error.message.split('\n')[0]]);
  } finally {
    await tab.close();
  }
}

// Runs in the page: what is wrong with its pictures of phones. The body is 438 by 910 and the screen in it 402 by 874.
function phonePictures() {
  const problems = [];
  const shown = [...document.querySelectorAll('.phone-picture')].filter(picture => picture.getClientRects().length);
  if (!shown.length) problems.push('there is no picture of a phone');
  for (const picture of shown) {
    const name = '"' + picture.parentElement.querySelector('strong').textContent + '"';
    const [body, screen] = [picture, picture.querySelector('img')].map(element => element.getBoundingClientRect());
    const point = body.width / 438;
    if (Math.abs(body.height / point - 910) > 3) problems.push('the phone of ' + name + ' has other proportions');
    const off = [[screen.left - body.left, 18], [screen.top - body.top, 18], [screen.width, 402], [screen.height, 874]];
    if (off.some(([is, should]) => Math.abs(is / point - should) > 3)) problems.push('the screen of ' + name + ' is not in its phone');
    if (!getComputedStyle(picture, '::after').backgroundImage.includes('phone.svg')) problems.push(name + ' has no phone round it');
  }
  return problems;
}

// Runs in the page: what is wrong with the drawn phone round the app in [box], which stands in [place].
function drawnPhoneIn([box, place]) {
  const body = box.querySelector('.phone-body').getBoundingClientRect();
  const screen = box.querySelector('iframe').getBoundingClientRect();
  const around = place.getBoundingClientRect();
  const {innerWidth, innerHeight} = box.querySelector('iframe').contentWindow;
  return [
    ...(body.width ? [] : ['there is no phone']),
    ...(Math.abs(body.height / body.width - 910 / 438) > .01 ? ['the phone has other proportions'] : []),
    ...(Math.abs(screen.width / body.width - 402 / 438) > .01 ? ['the app does not fill the phone'] : []),
    ...(innerWidth !== 402 || innerHeight !== 874 ? [`the app is ${innerWidth} by ${innerHeight}`] : []),
    ...(body.left < around.left - 1 || body.right > around.right + 1 || body.top < around.top - 1 || body.bottom > around.bottom + 1 ?
      ['the phone runs past its place'] : []),
    ...(around.width >= 160 && Math.max(body.width / around.width, body.height / 800) < .9 ? ['the phone leaves room unused'] : []),
  ];
}

// What is wrong with the two apps of a look's page.
async function lookPhones(tab) {
  const drawn = await tab.waitForFunction(() => {
    const apps = [...document.querySelectorAll('.mini-app')];
    return apps.length === 2 && apps.every(app => app.getAttribute('aria-busy') === 'false');
  }, null, {timeout: PATIENCE_MS}).then(() => true, () => false);
  if (!drawn) return ['its apps never start'];
  const problems = [];
  for (const place of await tab.locator('.mini-place').elementHandles()) {
    problems.push(...await tab.evaluate(drawnPhoneIn, [await place.$('.mini-app'), place]));
  }
  problems.push(...await tab.evaluate(() => {
    const phones = [...document.querySelectorAll('.mini-app')];
    const [first, second] = phones.map(phone => phone.querySelector('.phone-body').getBoundingClientRect());
    const frame = phones[1].querySelector('iframe');
    const news = island => new frame.contentWindow.CustomEvent('stint-phone', {detail: {island}, bubbles: true});
    // The first may have grown its own by itself, in a system whose app shows one.
    const grown = () => phones.map(phone => phone.classList.contains('island-grown'));
    const [before] = grown();
    const heard = [true, false].map(island => {
      frame.dispatchEvent(news(island));
      return grown().join();
    }).join(' ');
    const styles = [...document.querySelectorAll('#styles [data-set="preset"] [role="radio"]')];
    const chosen = styles.find(style => style.getAttribute('aria-checked') === 'true');
    const credits = [...document.querySelectorAll('.style-credits li')].filter(credit => credit.getClientRects().length);
    const own = document.querySelector('.preset-pair figcaption').textContent;
    return [
      ...(own === styles[0].textContent.trim() ? [] : [`the first phone is called "${own}", its button "${styles[0].textContent.trim()}"`]),
      ...credits.filter(credit => credit.dataset.style !== chosen.dataset.value).map(credit => `"${credit.textContent}" stands under another style`),
      ...(Math.abs(first.top - second.top) > 1 || second.left < first.right ? ['the two phones do not stand side by side'] : []),
      ...(heard === `${before},true ${before},false` ? [] : ['a phone hears the other one\'s app']),
    ];
  }));
  return problems;
}

// What is wrong with the pictures, the filter, the search and the light switch of the Presets page.
async function presetsPage(tab, width) {
  const problems = [];
  const read = () => tab.evaluate(() => {
    const shown = [...document.querySelectorAll('.preset-tile')].filter(tile => tile.getClientRects().length);
    const first = shown[0]?.closest('.preset-grid');
    const [top] = shown.map(tile => tile.getBoundingClientRect().top);
    return {
      names: shown.map(tile => tile.querySelector('strong').textContent),
      row: shown.filter(tile => tile.closest('.preset-grid') === first && tile.getBoundingClientRect().top === top).length,
      columns: first ? getComputedStyle(first).gridTemplateColumns.split(' ').length : 0,
      dark: shown.filter(tile => tile.querySelector('img').src.includes('-night')).length,
      none: document.querySelector('#no-preset').getClientRects().length > 0,
      counted: Number(document.querySelector('.filter[aria-pressed="true"] span').textContent),
      counts: [...document.querySelectorAll('.filter span')].map(count => Number(count.textContent)),
      gutter: getComputedStyle(document.documentElement).scrollbarGutter,
      filters: document.querySelector('.filters').getBoundingClientRect().width,
      search: location.search,
    };
  });
  const all = await read();
  if (width >= 1200 && all.columns !== 6) problems.push(`${all.columns} pictures on a line, not six`);
  if (width <= 485 && all.columns !== 2) problems.push(`${all.columns} pictures on a line, not two`);
  problems.push(...await tab.evaluate(phonePictures));
  if (all.names.length !== all.counted) problems.push(`All says ${all.counted} and shows ${all.names.length}`);
  await tab.click('.filter[data-group="themed"]');
  const themed = await read();
  if (themed.names.length !== themed.counted || themed.names.length >= all.names.length || !themed.search.includes('group=themed')) {
    problems.push('Themed does not show its presets alone');
  }
  await tab.click('.filter[data-group="all"]');
  await tab.fill('#find-preset', 'heroui');
  const found = await read();
  if (found.names.join() !== 'Bento' || !found.search.includes('q=heroui')) problems.push('HeroUI finds ' + (found.names.join() || 'nothing'));
  if (found.counts.join() !== '1,1,0,0') problems.push('the filters count ' + found.counts.join() + ' for HeroUI');
  if (all.gutter !== 'stable') problems.push('the page moves when a search leaves it no scroll bar');
  if (Math.abs(found.filters - all.filters) > .5) problems.push('the filters move as their figures change');
  await tab.fill('#find-preset', 'no such kit');
  if (!(await read()).none) problems.push('nothing says that no preset was found');
  await tab.fill('#find-preset', '');
  await tab.click('.light-switch [data-value="night"]');
  const dark = await read();
  if (dark.dark < dark.names.length - 4 || !dark.search.includes('theme=dark')) problems.push('Dark leaves pictures light');
  await tab.click('.light-switch [data-value="day"]');
  return problems;
}

// What is wrong with a preset's own page: its preview, and the code its button copies.
async function presetPage(tab) {
  const problems = [];
  const drawn = await tab.waitForFunction(() => document.querySelector('.preset-frame[aria-busy="false"]'), null, {timeout: PATIENCE_MS})
    .then(() => true, () => false);
  if (!drawn) return ['its preview never starts'];
  await tab.evaluate(() => { document.querySelector('.preset-frame iframe').contentWindow.sameApp = true; });
  for (const device of ['desktop', 'phone']) {
    await tab.click(`.preset-tools [data-value="${device}"]`);
    problems.push(...await tab.evaluate(device => {
      const frame = document.querySelector('.preset-frame').getBoundingClientRect();
      const app = document.querySelector('.preset-frame iframe').getBoundingClientRect();
      const stage = document.querySelector('.preset-stage').getBoundingClientRect();
      const phone = document.querySelector('.preset-frame .phone-body').getClientRects().length > 0;
      return [
        ...(Math.abs(app.width - frame.width) > 1 || Math.abs(app.height - frame.height) > 1 ? [device + ': the preview is cut'] : []),
        ...(frame.left < stage.left - 1 || frame.right > stage.right + 1 ? [device + ': the preview runs past its place'] : []),
        ...(phone && device !== 'phone' ? [device + ': it stands on a phone'] : []),
      ];
    }, device));
  }
  problems.push(...await tab.evaluate(drawnPhoneIn, await Promise.all(['.preset-frame', '.preset-stage'].map(name => tab.$(name)))));
  if (!await tab.evaluate(() => document.querySelector('.preset-frame iframe').contentWindow.sameApp)) {
    problems.push('the preview starts again on another device');
  }
  const file = await tab.evaluate(() => new URL(document.querySelector('.preset-code .filename').textContent, location.origin + location.pathname).href);
  const code = await (await tab.request.get(file)).text();
  await tab.click('.preset-code [data-copy-preset]');
  if (await tab.evaluate(() => window.copiedText) !== code) problems.push('Copy code does not copy ' + file);
  return problems;
}

// A preset's old name ("renamedStyles" in looks.json) still leads to it: its page, and a link to a page that shows it.
async function oldName(look, old, now) {
  const tab = await openTab({viewport: {width: 1440, height: 900}});
  const problems = [];
  await tab.goto(`${base}presets/${look}/${old}/?theme=night`);
  await tab.waitForURL(`**/presets/${look}/${now}/?theme=night`)
    .catch(() => problems.push('its old page stays at ' + tab.url()));
  for (const path of [`stint/?look=${look}&preset=${old}`, `looks/${look}/?preset=${old}`, `button/?look=${look}&preset=${old}`]) {
    await tab.goto(base + path);
    await tab.waitForFunction(now => document.querySelector('[data-set="preset"] [aria-checked="true"]')?.dataset.value === now,
      now, {timeout: PATIENCE_MS}).catch(() => problems.push(path + ' does not choose ' + now));
  }
  check(`${look}'s ${old}, now ${now}`, 1440, problems);
  await tab.close();
}

// A look's page opens on a style that one can tell from the default ("stylesAlike" in looks.json names the others), and
// calls the first phone as its button is called.
async function opensOn(look, {styles = {x: ''}, stylesAlike}) {
  const [[, own], ...others] = Object.entries(styles);
  if (!others.length) return;
  const tab = await openTab({viewport: {width: 1440, height: 900}});
  await tab.route('**/examples*/**', route => route.abort());
  await tab.goto(`${base}looks/${look}/`);
  const shows = await tab.evaluate(() => [
    document.querySelector('#styles [data-set="preset"] [aria-checked="true"]').dataset.value,
    document.querySelector('.preset-pair figcaption').textContent,
  ]);
  check(`${look}'s page`, 1440, [
    ...(stylesAlike?.includes(shows[0]) && others.some(([style]) => !stylesAlike.includes(style)) ?
      [`it opens on ${shows[0]}, which looks like the default`] : []),
    ...(shows[1] === own ? [] : [`its first phone is called "${shows[1]}", not "${own}"`]),
  ]);
  await tab.close();
}

// An address says light and dark, and an old one that says day and night opens the same.
async function opensDark(path, held) {
  const tab = await browser.newPage({viewport: {width: 1440, height: 900}});
  await tab.goto(base + path);
  await tab.waitForSelector(held);
  await tab.waitForTimeout(path.startsWith('stint') ? 6000 : 800);
  const [search, dark] = await tab.evaluate(() => [location.search + [...document.querySelectorAll('main a[href*="theme="], main a[href*="brightness="]')]
    .map(link => link.href).filter(href => !href.includes('/examples')).join(' '),
  document.querySelector('[aria-checked="true"][data-value="night"], [data-setting="theme"][aria-pressed="true"]') !== null]);
  check(path, 1440, [...(dark ? [] : ['it does not open dark']),
    ...(!path.startsWith('presets/minimal') && /=(day|night)\b/.test(search) ? ['it says day or night: ' + search.slice(0, 160)] : [])]);
  await tab.close();
}

// One window, dragged narrow and wide again.
async function dragged(name, path) {
  const tab = await openTab({viewport: {width: 1600, height: 900}});
  await open(tab, name, path);
  const steps = [];
  for (let width = 1600; width >= 360; width -= 20) steps.push(width);
  for (const width of [...steps, ...steps.toReversed()]) {
    await tab.setViewportSize({width, height: 900});
    await settled(tab);
    check(name + ', dragged', width, await tab.evaluate(readRows));
  }
  await tab.close();
}

const all = Object.entries(lookData).filter(([look]) => !args.looks || looks.includes(look));
const others = !args.looks;
const [part, parts] = args.share.split('/').map(Number);
// The long ones first.
await each([
  ...(others && asked('phone') ? phoneParts(browser, base, (part, problems) => check('phone', part, problems)) : []),
  ...PAGES.filter(([name]) => ['home', 'stint-expressive', 'component'].includes(name)).map(page => () => dragged(...page)),
  ...PAGES.flatMap(page => WIDTHS.map(width => () => visit(...page, width))),
  ...(asked('preset') ? all.flatMap(([look, {renamedStyles = {}}]) => Object.entries(renamedStyles).map(names => () => oldName(look, ...names))) : []),
  ...(asked('look') ? all.map(([look, about]) => () => opensOn(look, about)) : []),
  ...(others && asked('address') ? [['button/?look=minimal&theme=night', '#look'], ['looks/minimal/?brightness=dark', '#look-directory'],
    ['stint/?look=minimal&brightness=night', '#look'], ['presets/?theme=dark', '.light-switch'],
    ['presets/minimal/bento/?theme=night', '.light-switch']].map(address => () => opensDark(...address)) : []),
].filter((_, i) => i % parts === part - 1), act => act());
await end(`${checks} checks`);
