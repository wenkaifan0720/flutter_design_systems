// Checks that the pages around the previews keep their rows: nothing in the header or in a row of tools wraps, touches
// its neighbour, is cut or runs past the page, at any width from a small phone to a large screen.
//
// Every kind of page is opened at each of WIDTHS, then Stint, the home page and a component page are dragged from wide to
// narrow and back in one window, without a reload. On top of the rows it checks:
//
// - The header is one row, on the page's own side margins, and its boxes are of one height.
// - The first Tab of a page reaches "Skip to content" and the second "Screen reader mode", in view while they have the
//   focus and out of it otherwise.
// - The header's menu opens inside the window, and Escape closes it and gives the focus back. A narrow window has it on
//   every page; Stint has none from 700 px up.
// - Stint's app fills its place: an even margin at its sides and foot, the full-app link on its right edge, a scale
//   named only when it isn't 100%. A tablet stands in the middle, or is drawn smaller where the place is narrower. In a
//   window under 700 px it is the phone's version, whatever width the address asks for, until Desktop or Tablet is
//   chosen there, and starts within 160 px of the top.
// - Stint's settings are one column: every control as wide as it, segments and palettes of equal width, no name cut.
//   The three devices keep one line in text of twice the size.
// - Copy page and the link beside it stand on one line and never take a line from the page's title. The button copies the
//   page's text for the chosen look.
// - The home page shows Stint in the look that is picked, and its sample, like a look's page's, has no line
//   too long for it.
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/page_layout_test.mjs [--base URL] [--widths 360,1440] [--pages stint,home] [--browser path/to/chrome]
//                                       [--shots dir]
//
// It exits with 1 when a check fails, and names each as page, width and what is wrong. With --shots, each page is saved
// there at each width.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    widths: {type: 'string', default: '360,402,485,600,768,820,1024,1160,1280,1440,1920,2560'},
    pages: {type: 'string'},
    browser: {type: 'string'},
    shots: {type: 'string'},
  },
});
const base = args.base.endsWith('/') ? args.base : args.base + '/';
const WIDTHS = args.widths.split(',').map(Number);
const heightFor = width => width < 700 ? 860 : width < 1100 ? 1000 : 900;

// Each kind of page, in the looks with the longest names, styles and palettes.
const PAGES = Object.entries({
  home: '?look=material_expressive',
  stint: 'stint/?look=ledger',
  'stint-tablet': 'stint/?look=civic&width=820',
  'stint-expressive': 'stint/?look=material_expressive&width=1440&lang=ar',
  component: 'button/?look=lacquer',
  'component-long': 'date-range-picker/?look=material_expressive',
  'component-reference': 'action-sheet/?look=cupertino',
  look: 'looks/fluent2/',
  'look-long': 'looks/material_expressive/',
  'look-reference': 'looks/material/',
  looks: 'looks/',
  missing: 'no/such/page/',
}).filter(([name]) => !args.pages || args.pages.split(',').includes(name));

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

  // The words of [element] stand on one line and none of them is cut.
  function oneLine(element, where) {
    const walk = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
    const lines = [];
    for (let node = walk.nextNode(); node; node = walk.nextNode()) {
      if (!node.textContent.trim() || !seen(node.parentElement) || node.parentElement.closest('.sr-only')) continue;
      const range = document.createRange();
      range.selectNodeContents(node);
      const rects = [...range.getClientRects()].filter(r => r.width > 1);
      lines.push(...rects);
      const own = node.parentElement;
      if (own.scrollWidth > own.clientWidth + 1 && getComputedStyle(own).overflowX !== 'visible') {
        problems.push(`${where}: ${named(own)} is cut`);
      }
      const outer = box(element);
      if (rects.some(r => r.left < outer.left - 1 || r.right > outer.right + 1)) {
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
  const bars = oneRow('header', items, {gap: 0, frame: {left: gutter, right: wide - gutter + 11}});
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
  if (Math.abs(end - (wide - gutter)) > 1) problems.push(`header: ${named(last)} is off the page's right margin`);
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
    const parts = [...element.children].filter(e => !e.matches('.stint-tools') || wide > 760);
    oneRow('.stint-bar', parts.filter(e => !e.matches('.stint-tools')), {gap: 8, frame: {left, right}});
  }

  // Grids of choices: whole names, equal columns.
  for (const grid of all('.chips, .look-chips, .swatch-grid, .segc')) {
    const cells = [...grid.children].filter(seen);
    for (const cell of cells) oneLine(cell, grid.className);
    if (getComputedStyle(grid).display === 'grid') {
      const widths = cells.filter(c => getComputedStyle(c).gridColumnEnd !== '-1').map(c => Math.round(box(c).width));
      if (Math.max(...widths) - Math.min(...widths) > 1) problems.push(`${grid.className}: columns of ${[...new Set(widths)].join(', ')} px`);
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
    for (const control of settings.querySelectorAll('.look-select, .chips, .segc, .toggles, .toggle')) {
      if (!seen(control)) continue;
      const {left, right} = box(control);
      const inset = control.matches('.toggle') ? 1 : 0;
      if (Math.abs(left - column.left - inset) > 1 || Math.abs(right - column.right + inset) > 1) {
        problems.push(`settings: ${control.className} is not as wide as the column`);
      }
    }
    for (const toggle of settings.querySelectorAll('.toggle')) if (seen(toggle)) oneLine(toggle, 'settings');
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
    if (seen(label) !== Math.abs(scale - 1) > .005) problems.push(`Stint: drawn at ${Math.round(scale * 100)}%, and the label is ${seen(label) ? 'shown' : 'hidden'}`);
    if (innerWidth < 700) {
      if (device !== 'Phone') problems.push(`Stint: ${device} in a narrow window`);
      if (app.top > 160) problems.push(`Stint: the app starts at ${Math.round(app.top)} px`);
      if (Math.abs(innerHeight - place.bottom) > 1 || place.left > .5 || place.right < wide - .5) problems.push('Stint: the app doesn\'t reach the window\'s edges');
    } else {
      const [room, depth] = [stage.clientWidth, stage.clientHeight];
      const drawn = Math.min(1, room / 820);
      const [across, down] = {
        Desktop: [room, depth],
        Tablet: [820 * drawn, Math.min(1180 * drawn, drawn === 1 ? depth - 32 : depth)],
        Phone: [390, Math.min(844, depth - 32)],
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
  for (const sample of all('pre.setup, .look-facts > pre')) {
    if (sample.scrollWidth > sample.clientWidth) problems.push('the sample scrolls sideways');
  }
  return [...new Set(problems)];
}

const browser = await chromium.launch(args.browser ? {executablePath: args.browser} : {});
const failures = [];
let checks = 0;
const check = (page, width, problems) => {
  checks++;
  for (const problem of problems) {
    failures.push(problem);
    console.log(`FAIL ${page} at ${width}: ${problem}`);
  }
};
const settled = page => page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))));

async function open(tab, name, path) {
  await tab.goto(base + path, {waitUntil: 'load'});
  if (name.startsWith('stint')) {
    // The palettes come with the running app.
    await tab.waitForFunction(() => document.querySelector('[data-set="accent"] [role="radio"]'), null, {timeout: 120000});
  } else if (name.startsWith('component')) {
    await tab.waitForFunction(() => !document.querySelector('#specimens').hasAttribute('aria-busy'), null, {timeout: 60000});
  }
  await tab.evaluate(() => document.fonts.ready);
}

for (const [name, path] of PAGES) {
  for (const width of WIDTHS) {
    const tab = await browser.newPage({viewport: {width, height: heightFor(width)}});
    // What a page copies is read here, not put on the clipboard of whoever runs this.
    await tab.addInitScript(() => {
      navigator.clipboard.write = async ([item]) => {
        window.copiedText = await (await item.getType('text/plain')).text();
      };
    });
    try {
      await open(tab, name, path);
      check(name, width, await tab.evaluate(readRows));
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
      if (name.startsWith('stint') && await tab.locator('#customise').isVisible()) {
        await tab.click('#customise');
        await tab.waitForTimeout(350);
        check(name + ' with its settings open', width, await tab.evaluate(readRows));
        if (width < 700) {
          const [device, across] = name === 'stint-tablet' ? ['Tablet', 820] : ['Desktop', 1024];
          await tab.click(`[data-set="width"] :text("${device}")`);
          await settled(tab);
          const shown = () => tab.evaluate(() => document.querySelector('#study iframe').clientWidth);
          const chosen = await shown() === across;
          await tab.reload();
          await settled(tab);
          check(name, width, [...(chosen ? [] : [device + ', chosen in a narrow window, is not shown']),
            ...(await shown() === across ? [] : [`a reload forgets the ${device} chosen in a narrow window`])]);
        }
      }
      if (name === 'stint-tablet') {
        // The text alone at twice its size, as a browser's text zoom draws it.
        check(name + ' in large text', width, await tab.evaluate(async () => {
          const sizes = [...document.querySelectorAll('body, body *')].map(e => [e, parseFloat(getComputedStyle(e).fontSize)]);
          for (const [element, size] of sizes) element.style.fontSize = size * 2 + 'px';
          await new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)));
          const row = document.querySelector('[data-set="width"]');
          const devices = [...row.children].map(e => e.getBoundingClientRect());
          return [
            ...(devices.some(d => Math.abs(d.top - devices[0].top) > 1) ? ['the devices wrap'] : []),
            ...([...row.children].some(e => e.scrollWidth > e.clientWidth) || row.scrollWidth > row.clientWidth ? ['a device is cut'] : []),
          ];
        }));
      }

      // The home page's picture follows the look.
      if (name === 'home') {
        const other = 'polariscope';
        if (await tab.locator('#start-look').isVisible()) await tab.selectOption('#start-look', other);
        else await tab.click(`.look-chips [data-look="${other}"]`);
        const follows = await tab.waitForFunction(look => {
          const picture = document.querySelector('.study-card img');
          return picture.src.includes('stint-' + look) && picture.naturalWidth > 0;
        }, other, {timeout: 15000}).then(() => true, () => false);
        check(name, width, [...(follows ? [] : ['the picture is not of the picked look']), ...await tab.evaluate(readRows)]);
      }

      // Copy page, on a component page in another look than the one it opened in.
      if (await tab.locator('.copy-page').count()) {
        if (name === 'component') {
          await tab.selectOption('#look', 'frosted');
          await tab.waitForFunction(() => document.querySelector('#page-text').href.endsWith('/frosted.md'), null, {timeout: 15000}).catch(() => {});
        }
        const address = await tab.locator('#page-text').evaluate(link => link.href);
        const text = await (await tab.request.get(address)).text();
        await tab.click('.copy-page');
        const copied = await tab.waitForFunction(() => document.querySelector('.copy-page.copied') &&
          document.querySelector('.page-text [role="status"]').textContent === 'Copied', null, {timeout: 15000}).then(() => true, () => false);
        const same = await tab.evaluate(() => window.copiedText) === text;
        check(name, width, [...(same ? [] : ['Copy page does not copy ' + address]),
          ...(name === 'component' && !address.endsWith('/frosted.md') ? ['its text is ' + address + ', not the chosen look\'s'] : []),
          ...(copied ? [] : ['Copied is not shown and spoken'])]);
      }
    } catch (error) {
      check(name, width, ['the check broke: ' + error.message.split('\n')[0]]);
    } finally {
      await tab.close();
    }
  }
}

// One window, dragged narrow and wide again.
for (const [name, path] of PAGES.filter(([name]) => ['home', 'stint-expressive', 'component'].includes(name))) {
  const tab = await browser.newPage({viewport: {width: 1600, height: 900}});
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
await browser.close();
console.log(failures.length ? `${failures.length} faults in ${checks} checks` : `${checks} checks, no faults`);
process.exitCode = failures.length ? 1 : 0;
