// Checks that the addresses of a look that has no new versions (site/discontinued.json) still answer and lead somewhere:
// its own page and its presets' say what became of it, a component's page in it leads to the component, and a link that
// asks for it opens its page in another look. None of them logs an error, and the texts say the same.
//
// Its packages give <look>/, beside docs/, as their home page. That is there only in the commit that site/tool/pages.sh
// makes: --commit, with that commit served, checks it too. How to run it is in browser_check.mjs.
import fs from 'node:fs';
import {errorsOf, lookData, start} from './browser_check.mjs';

const {args, base, browser, each, end, fault} = await start({commit: {type: 'boolean', default: false}});
const looks = Object.keys(lookData);
const pages = [], texts = [];
for (const [look, {name, presets}] of Object.entries(JSON.parse(fs.readFileSync(new URL('../discontinued.json', import.meta.url))))) {
  const title = `${name} is discontinued`;
  pages.push(
    ...[`looks/${look}/`, ...(args.commit ? [`../${look}/`] : []), ...presets.map(preset => `presets/${look}/${preset}/`)]
      .map(address => ({look, address, to: `looks/${look}/`, title})),
    ...[[`button/${look}/`, 'button/'], [`date-picker/${look}/?theme=night`, 'date-picker/'], [`button/?look=${look}`, 'button/'],
      [`stint/?look=${look}`, 'stint/']].map(([address, to]) => ({look, address, to})),
  );
  texts.push(`looks/${look}.md`, `index/${look}.md`, ...presets.map(preset => `presets/${look}/${preset}.md`), `button/${look}.md`);
}

await each(pages, async ({look, address, to, title}) => {
  // A browser that last had the look on the site.
  const context = await browser.newContext({viewport: {width: 1440, height: 900}});
  await context.addInitScript(id => localStorage.setItem('flutter-design-systems.look', id), look);
  const page = await context.newPage();
  const wrong = errorsOf(page);
  const answer = await page.request.get(base + address);
  if (!answer.ok()) wrong.push(`answers ${answer.status()}`);
  await page.goto(base + address);
  await page.waitForURL(url => (url.origin + url.pathname) === base + to, {timeout: 10000})
    .catch(() => wrong.push(`leads to ${page.url()}, not to ${to}`));
  await page.waitForLoadState('load');
  const heading = (await page.locator('h1').first().textContent()).trim();
  if (heading === 'Page not found') wrong.push('ends on "Page not found"');
  if (title && heading !== title) wrong.push(`says "${heading}", not "${title}"`);
  if (!title) {
    const chosen = await page.evaluate(ids => [...document.querySelectorAll('select')].map(s => s.value)
      .find(value => ids.includes(value)), [...looks, look]);
    if (!chosen || chosen === look) wrong.push(`shows the look ${chosen}`);
  }
  await context.close();
  for (const what of wrong) fault(address, what);
});
await each(texts, async text => {
  const answer = await fetch(base + text);
  if (!answer.ok) fault(text, `answers ${answer.status}`);
  else if (!(await answer.text()).includes('is discontinued')) fault(text, 'doesn\'t say so');
});
await end(`${pages.length + texts.length} old addresses`);
