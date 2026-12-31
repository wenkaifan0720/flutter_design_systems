// Checks that a page of one build and a script of another work together.
//
// A browser and GitHub's servers keep a file for ten minutes, so after a push a reader can get a new page with the old
// script, or the other way round. A page carries the styles and palettes of its own look; site.js and stint.js have
// every look's (withLookAppearances in site/tool/pages.dart). Checked, without an error on any page:
// - The script doesn't have the look yet: the page's own look shows its styles all the same. Another look shows its
//   preview, in the style the address names, without a row of styles.
// - The page doesn't have the look yet: it shows its own.
// - The page names other styles than the script: its own count.
//
// How to run it is in browser_check.mjs.
import {lookData as looks, start} from './browser_check.mjs';

const {base, browser, end, fault} = await start();
// Two looks with several styles: the page's own, and the one that only one of the two files knows.
const [own, other] = Object.keys(looks).filter(id => Object.keys(looks[id].styles ?? {}).length > 1);
const style = Object.keys(looks[other].styles)[1];
const names = id => Object.values(looks[id].styles).join(', ');

let pages = 0;

// Opens [address] with its table of looks changed by [script] and the page by [html]; [check] gets what it shows.
async function open(what, address, {script = text => text, html = text => text}, check) {
  const context = await browser.newContext({viewport: {width: 1440, height: 900}});
  const tab = await context.newPage();
  tab.on('pageerror', error => fault(what, error.message));
  const change = (pattern, by) => tab.route(pattern, async route => {
    const response = await route.fetch();
    const text = await response.text();
    const changed = by(text);
    await route.fulfill({response, body: changed});
  });
  await change(/\/docs\/(site|stint)\.js/, script);
  await change(url => url.href.startsWith(base) && !url.pathname.includes('/examples') && url.pathname.endsWith('/'),
    html);
  await tab.goto(base + address);
  const app = '.example iframe, #study iframe';
  const frame = tab.locator(app).first();
  const opened = await tab.waitForFunction(selector => document.querySelector(selector)?.src, app, {timeout: 15000})
    .then(() => true, () => false);
  if (!opened) {
    fault(what, 'no preview is opened');
    await context.close();
    return;
  }
  const rows = await tab.locator('[data-set="preset"]').evaluateAll(groups => groups.map(group => ({
    shown: !group.closest('.prow, .sgroup').hidden,
    names: [...group.querySelectorAll('.lbl')].map(name => name.textContent).join(', '),
  })));
  await check({row: rows[0], src: decodeURIComponent(await frame.getAttribute('src')), title: await tab.title()});
  await context.close();
  pages++;
}
const expect = (what, right, found) => { if (!right) fault(what, JSON.stringify(found)); };

const table = /^const lookAppearances = .*;$/m;
const without = id => text => {
  if (!table.test(text)) throw new Error('the script has no lookAppearances');
  const all = JSON.parse(text.match(table)[0].slice('const lookAppearances = '.length, -1));
  delete all[id];
  return text.replace(table, () => 'const lookAppearances = ' + JSON.stringify(all) + ';');
};
const option = id => new RegExp('<option value="' + id + '"[^>]*>[^<]*</option>');

{
  const what = 'button/' + own + '/, its look not in the script';
  await open(what, 'button/' + own + '/', {script: without(own)}, found =>
    expect(what, found.row.shown && found.row.names === names(own), found));
}
for (const address of ['button/' + own + '/', 'stint/']) {
  const what = address + ' in a look that is not in the script';
  await open(what, address + '?look=' + other + '&preset=' + style, {script: without(other)}, found =>
    expect(what, !found.row.shown && found.src.includes(other) && found.src.includes('preset=' + style) &&
      found.title.includes(looks[other].name), found));
}
{
  const what = 'a page without a look that the script has';
  await open(what, 'button/' + own + '/?look=' + other, {html: text => text.replace(option(other), '')}, found =>
    expect(what, found.row.names === names(own) && found.src.includes('/' + own + '/'), found));
}
{
  const what = 'a page with styles of its own';
  const styles = JSON.stringify({default: 'Default', [style]: 'As it was'}).replaceAll('"', '&quot;');
  await open(what, 'button/' + own + '/?look=' + other, {
    html: text => text.replace('<option value="' + other + '"', start => start + ' data-styles="' + styles + '"'),
  }, found => expect(what, found.row.names === 'Default, As it was', found));
}
await end(`${pages} pages`);
