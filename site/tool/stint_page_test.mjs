// Checks what the settings of the Stint page do with the app beside them.
//
// - The palettes stay hidden until the app names its own, and are its own then: the first is chosen. Its row is one stop of
//   Tab; arrows, Home and End choose. A palette and a style are there again after a reload.
// - Another design system brings its own palettes and opens on the page that the one before was left on.
// - The note under Tap targets names the size that the design system asks for, a pointer's or a finger's.
// - On a phone Tab stays in the drawer, and Escape, a press beside it and Close shut it and give the focus back.
//
// How to run it is in browser_check.mjs. It takes the first two design systems, or those of --looks.
import {lookData, start} from './browser_check.mjs';

const {base, browser, each, end, fault, looks} = await start();
const [first, second] = looks;
const LOAD_MS = 60000;

// What the note says of a design system: [under a pointer, under a finger]. One whose own size under a finger is below 40 has
// it raised to 40 on this page.
const raised = (from, own) => [`Larger tap targets: 40 by 40 under a finger, raised from ${own ?? ''}${from}. A pointer reaches the controls here: green meets the 24 × 24 pointer minimum`,
  `Larger tap targets: 40 by 40 under a finger, raised from ${own ?? ''}${from}. Green meets it`];
const plain = (pointer, finger, by = '') => [`the ${pointer} pointer minimum (${finger} on touch${by && ', ' + by})`, `the ${finger} touch minimum${by && ' (' + by + ')'}`];
const NOTES = {
  carbon: ['Larger tap targets: 40 by 40 under a finger; IBM Carbon sets no minimum of its own. A pointer reaches the controls here, at IBM Carbon’s own sizes.',
    'Larger tap targets: 40 by 40 under a finger; IBM Carbon sets no minimum of its own. Green meets it'],
  comic: plain('40 × 40', '40 × 40'),
  fluent2: raised('24 × 24', 'Fluent’s own '),
  frosted: plain('40 × 40', '40 × 40'),
  hologram: raised('32 × 32'),
  hyper: plain('24 × 24', '44 × 44'),
  liquid_glass: raised('28 × 28'),
  material_expressive: plain('48 × 48', '48 × 48', 'Compose’s minimum'),
  nothing: raised('40 × 36'),
  one_ui: plain('24 × 24', '44 × 44'),
  pixel_art: raised('32 × 32'),
  polariscope: raised('32 × 32'),
  streamline: raised('36 × 36'),
  terminal: plain('24 × 24', '48 × 48'),
};

// The row of palettes as it stands, and once the app has named them.
const palettes = page => page.evaluate(() => {
  const row = document.querySelector('[data-set="accent"]'), all = [...row.querySelectorAll('[role="radio"]')];
  return {
    hidden: row.closest('.prow, .sgroup').hidden,
    ids: all.map(one => one.dataset.value),
    names: all.map(one => one.textContent.trim()),
    chosen: all.filter(one => one.getAttribute('aria-checked') === 'true').map(one => one.dataset.value).join(),
    stops: all.filter(one => one.tabIndex === 0).map(one => one.dataset.value).join(),
  };
});
const named = async page => {
  await page.waitForFunction(() => document.querySelector('.sgroup:not([hidden]) [data-set="accent"] [role="radio"]'), null, {timeout: LOAD_MS});
  return palettes(page);
};
// One whose colours come with its package offers those, every other one the site's six.
const enough = (look, {ids}) => lookData[look].shipsPalettes ? ids.length > 1 : ids.length === 6;
const asked = (page, key) => new URL(page.url()).searchParams.get(key);

async function note(page, wrong, finger) {
  await page.click('[data-toggle="targets"]');
  await page.waitForFunction(() => /tap targets/i.test(document.querySelector('#quick-note').textContent), null, {timeout: LOAD_MS}).catch(() => {});
  const says = await page.textContent('#quick-note');
  const right = (NOTES[first] ?? plain('24 × 24', '40 × 40'))[finger ? 1 : 0];
  if (!says.includes(right)) wrong(`the note says "${says}", not "${right}"`);
}

const parts = {
  'its palettes': async (page, wrong) => {
    const before = await palettes(page);
    if (!before.hidden || before.ids.length) wrong('they show before the app has named its own');
    const own = await named(page);
    if (!enough(first, own) || new Set(own.names).size !== own.names.length || own.names.some(name => !name)) wrong('they are ' + own.names.join(', '));
    if (own.chosen !== own.ids[0] || own.stops !== own.ids[0]) wrong(`${own.chosen} is chosen, and ${own.stops} a stop of Tab`);

    await page.focus('[data-set="accent"] [aria-checked="true"]');
    const went = [];
    for (const key of ['ArrowRight', 'ArrowRight', 'End', 'Home', 'ArrowLeft']) {
      await page.keyboard.press(key);
      // The row shows what the app has: its answer comes a little later.
      await page.waitForFunction(() => document.activeElement.getAttribute('aria-checked') === 'true', null, {timeout: LOAD_MS}).catch(() => {});
      const {chosen, stops} = await palettes(page);
      went.push(chosen === stops ? chosen : `${chosen}/${stops}`);
    }
    const {ids} = own, right = [ids[1], ids[2], ids.at(-1), ids[0], ids.at(-1)];
    if (went.join() !== right.join()) wrong(`the keys choose ${went.join(', ')}, not ${right.join(', ')}`);

    const style = Object.keys(lookData[first].styles ?? {})[1];
    if (style) await page.click(`[data-set="preset"] [data-value="${style}"]`);
    await page.click(`[data-set="accent"] [data-value="${ids[2]}"]`);
    await page.waitForFunction(id => new URLSearchParams(location.search).get('palette') === id, ids[2], {timeout: LOAD_MS});
    await page.reload({waitUntil: 'domcontentloaded'});
    const kept = [(await named(page)).chosen, style && await page.locator('[data-set="preset"] [aria-checked="true"]').getAttribute('data-value')];
    if (kept.join() !== [ids[2], style].join()) wrong(`a reload brings ${kept.join(' and ')}, not ${[ids[2], style].join(' and ')}`);

    await page.selectOption('#look', second);
    const between = await palettes(page);
    if (!between.hidden || between.ids.length || asked(page, 'palette')) wrong('those of the design system before stay while another loads');
    const next = await named(page);
    if (!enough(second, next) || next.chosen !== next.ids[0]) wrong(`${second} has ${next.ids.join(', ')}, and ${next.chosen} is chosen`);
  },

  'its place': async (page, wrong) => {
    await named(page);
    const {beside, whole} = await page.evaluate(() => {
      const [settings, app] = ['#settings', '#study .viewport'].map(one => document.querySelector(one).getBoundingClientRect());
      return {beside: settings.left >= app.right, whole: app.bottom <= innerHeight + 1 && document.documentElement.scrollWidth <= innerWidth};
    });
    if (!beside || !whole) wrong(beside ? 'the window cuts the app' : 'the settings do not stand beside the app');
    await note(page, wrong, false);

    const app = page.frameLocator('#study iframe');
    const settings = ['tab', 'button', 'link'].map(role => app.getByRole(role, {name: /^Settings/})).reduce((a, b) => a.or(b));
    // A side list folded to its icons keeps Settings for when it is open.
    const folded = app.getByRole('button', {name: 'Show menu', exact: true});
    await settings.or(folded).first().waitFor({state: 'attached', timeout: LOAD_MS});
    if (!await settings.count()) await folded.click({timeout: LOAD_MS});
    await settings.first().click({timeout: LOAD_MS});
    const there = () => page.waitForFunction(() => new URLSearchParams(location.search).get('page') === 'settings', null, {timeout: LOAD_MS}).then(() => true, () => false);
    if (!await there()) wrong('the address does not name the page one is on');
    await page.selectOption('#look', second);
    await named(page);
    const opened = new URL(await page.locator('#study iframe').getAttribute('src')).searchParams.get('page');
    if (opened !== 'settings' || !await there()) wrong(`${second} opens on ${opened}`);
  },

  'its drawer on a phone': async (page, wrong) => {
    await named(page);
    const at = () => page.evaluate(() => [document.querySelector('#settings').classList.contains('open') ? 'open' : 'shut',
      document.querySelector('#settings').contains(document.activeElement) ? 'in it' : document.activeElement.id].join(', '));
    await page.click('#customise');
    await note(page, wrong, true);
    for (let i = 0; i < 16; i++) await page.keyboard.press('Tab');
    if (await at() !== 'open, in it') wrong('after sixteen presses of Tab it is ' + await at());
    for (const [how, shut] of [['Escape', () => page.keyboard.press('Escape')], ['a press beside it', () => page.mouse.click(10, 400)],
      ['Close', () => page.click('#settings .drawer-close')]]) {
      if ((await at()).startsWith('shut')) await page.click('#customise');
      await shut();
      await page.waitForFunction(() => !document.querySelector('#settings').classList.contains('open') && document.activeElement.id === 'customise').catch(() => {});
      if (await at() !== 'shut, customise') wrong(`after ${how} it is ${await at()}`);
    }
  },
};

await each(Object.entries(parts), async ([name, part]) => {
  const phone = name.endsWith('phone');
  const context = await browser.newContext(phone ? {viewport: {width: 390, height: 844}, hasTouch: true, isMobile: true} : {viewport: {width: 1440, height: 960}});
  // An iPhone, which the app draws a finger's sizes for.
  if (phone) {
    await context.addInitScript(() => {
      Object.defineProperty(navigator, 'platform', {get: () => 'iPhone'});
      Object.defineProperty(navigator, 'maxTouchPoints', {get: () => 5});
    });
  }
  const page = await context.newPage();
  const wrong = what => fault(name, what);
  try {
    await page.goto(`${base}stint/?look=${first}&a11y=1`, {waitUntil: 'domcontentloaded'});
    await part(page, wrong);
  } catch (error) {
    wrong('the check broke: ' + error.message.split('\n')[0]);
  }
  await context.close();
});
await end(`the Stint page in ${first} and ${second}`);
