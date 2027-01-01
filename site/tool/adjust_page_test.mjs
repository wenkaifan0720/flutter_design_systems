// Adjust in a browser, on the built site: a slider starts from its style's own value, reaches the running app in place, stands
// in the address, and is there again after a reload and after another look. What a preset's page says it changes is what
// Adjust shows on it. How to run it is in browser_check.mjs; with --looks it checks the presets' pages of these alone.
import {strict as assert} from 'node:assert';
import {lookData, start} from './browser_check.mjs';

const {args, base, browser, each, end, fault, looks} = await start();
const checks = [];
const check = (...what) => { if (!args.looks) checks.push(what); };

async function run([name, url, options, act]) {
  const context = await browser.newContext({viewport: {width: 1440, height: 1000}, ...options});
  const page = await context.newPage();
  page.on('pageerror', error => fault(name, error.message));
  // What the app in the page has answered last.
  await page.addInitScript(() => {
    addEventListener('message', event => {
      if (event.data?.type === 'stint-settings') window.told = event.data.params;
    });
  });
  try {
    await page.goto(base + url);
    await act(page);
  } catch (error) {
    fault(name, error.message.split('\n').slice(0, 6).join(' '));
  }
  await context.close();
}
const slider = (page, id) => page.locator('#adjust [data-setting="' + id + '"]');
const words = async (page, id) => await slider(page, id).getAttribute('aria-valuetext');
const adjusted = page => new URL(page.url()).searchParams.get('adjust');
const told = (page, text) => page.waitForFunction(text => window.told?.adjust === text, text);
async function press(page, id, key, times = 1) {
  await slider(page, id).focus();
  for (let i = 0; i < times; i++) await page.keyboard.press(key);
}

check('Stint: a slider changes the running app', 'stint/?look=sketch&preset=marker', {}, async page => {
  await told(page, '');
  assert.equal(await words(page, 'wobble'), '60%', 'Marker’s own value');
  const app = page.frameLocator('iframe').locator('body');
  await app.evaluate(body => { body.dataset.kept = 'yes'; });
  await press(page, 'wobble', 'ArrowRight', 3);
  await press(page, 'line', 'Home');
  await told(page, 'wobble-90_line-60');
  assert.equal(await app.getAttribute('data-kept'), 'yes', 'the app was loaded again');
  assert.equal(adjusted(page), 'wobble-90_line-60');
  await page.reload();
  await told(page, 'wobble-90_line-60');
  assert.equal(await words(page, 'wobble'), '90%', 'after a reload');
  await page.click('.adjust-reset');
  await told(page, '');
  assert.equal(await words(page, 'wobble'), '60%', 'after Reset');
  assert.equal(adjusted(page), null);
  assert.equal(await page.locator('.adjust-reset').isVisible(), false);
});

check('Stint: a style brings its own, another look its own, and the first comes back', 'stint/?look=sketch&preset=default', {}, async page => {
  await told(page, '');
  await press(page, 'curve', 'End');
  await told(page, 'curve-100');
  await page.selectOption('#look', 'minimal');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="border"]'));
  assert.equal(adjusted(page), null, 'Minimal takes over what was changed in Sketch');
  assert.equal(await words(page, 'corner'), '8 px');
  await page.selectOption('#look', 'sketch');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="curve"]'));
  assert.equal(await words(page, 'curve'), '100%', 'Sketch as it was left');
  await told(page, 'curve-100');
  await page.click('[data-set="preset"] [data-value="print_hand"]');
  await told(page, '');
  assert.equal(await words(page, 'curve'), '60%', 'Print hand’s own');
  assert.equal(await words(page, 'line'), '85%');
});

check('Stint: a setting goes away with the value that leaves it nothing to do', 'stint/?look=northern_lights', {}, async page => {
  await told(page, '');
  assert.equal(await slider(page, 'height').isVisible(), true);
  await press(page, 'light', 'Home');
  await told(page, 'light-0');
  assert.equal(await slider(page, 'height').isVisible(), false, 'no light has no height');
  await press(page, 'light', 'ArrowRight');
  assert.equal(await slider(page, 'height').isVisible(), true);
});

check('Stint: what goes from less to more by name stands on a slider', 'stint/?look=gloss', {}, async page => {
  await told(page, '');
  assert.equal(await slider(page, 'shine').getAttribute('type'), 'range');
  assert.equal(await words(page, 'shine'), 'Glossy');
  await press(page, 'shine', 'Home');
  assert.equal(await page.locator('#adjust .adjust-row:has([data-setting="shine"]) .adjust-value').textContent(), 'Matte');
  await press(page, 'shine', 'ArrowRight');
  assert.equal(await words(page, 'shine'), 'Satin');
  await told(page, 'shine-satin');
});

check('Stint: in Liquid Glass one sets how tinted the glass is, and nothing else', 'stint/?look=liquid_glass&preset=ice&adjust=bend-200_tint-20_behind-photo', {}, async page => {
  await told(page, 'tint-20');
  assert.equal(adjusted(page), 'tint-20', 'the settings it doesn’t have are dropped');
  const rows = page.locator('#adjust .adjust-row');
  assert.deepEqual(await rows.evaluateAll(all => all.map(row => row.innerText.trim().split(/\s+/).join(' '))), ['Tint 20%']);
  assert.equal(await slider(page, 'tint').getAttribute('aria-label'), 'Tint');
  await press(page, 'tint', 'End');
  assert.equal(await words(page, 'tint'), 'Tinted');
  await press(page, 'tint', 'Home');
  assert.equal(await words(page, 'tint'), 'Clear');
  await told(page, 'tint-0');
  await page.click('.adjust-reset');
  assert.equal(await words(page, 'tint'), '50%');
  assert.equal(adjusted(page), null);
});

check('Stint: Density is the app’s, and no setting under Adjust', 'stint/?look=gloss&density=compact', {}, async page => {
  await told(page, '');
  const density = page.locator('#settings [data-set="density"]');
  assert.equal(await density.locator('[aria-checked="true"]').textContent(), 'Compact');
  assert.equal(await page.locator('#adjust [data-set="density"]').count(), 0);
  assert.equal(await page.locator('.adjust-reset').isVisible(), false);
  // Flutter's own libraries have no settings here, and a density all the same.
  await page.selectOption('#look', 'material');
  await page.waitForFunction(() => document.querySelector('#adjust').hidden);
  assert.equal(await density.isVisible(), true);
});

check('Stint: Fluent’s designs for a computer stand among the devices', 'stint/?look=fluent2', {}, async page => {
  const device = name => page.click('#settings [data-set="width"] [data-value="' + name + '"]');
  const devices = group => page.locator(group + ' [data-set="width"] .opt').allTextContents();
  const chosen = async group => (await page.locator(group + ' [data-set="width"] [aria-checked="true"]').allTextContents()).join();
  await told(page, '');
  assert.deepEqual(await devices('#settings'), ['Web', 'Windows', 'Tablet', 'Phone']);
  assert.equal(await chosen('#settings'), 'Web');
  // No word touches its frame, in bold either.
  for (const name of ['1440-windows', '390', '1440']) {
    await device(name);
    const room = await page.locator('#settings [data-set="width"] [aria-checked="true"]').evaluate(option => {
      const words = document.createRange();
      words.selectNodeContents(option);
      return option.getBoundingClientRect().width - words.getBoundingClientRect().width;
    });
    assert.ok(room >= 10, name + ' has ' + room + ' px beside its word');
  }
  await device('1440-windows');
  await told(page, 'device-windows');
  assert.equal(adjusted(page), 'device-windows');
  assert.equal(await page.locator('.adjust-reset').isVisible(), false, 'a device is nothing to reset');
  // It stays with another style, beside a setting and after Reset, on a phone, which has its own design, and after a reload.
  await press(page, 'corner', 'Home');
  await told(page, 'device-windows_corner-0');
  await page.click('.adjust-reset');
  await told(page, 'device-windows');
  await page.click('[data-set="preset"] [data-value="square"]');
  await told(page, 'device-windows');
  await device('390');
  assert.equal(await chosen('#settings'), 'Phone');
  await page.reload();
  await told(page, 'device-windows');
  await device('1440-windows');
  assert.equal(await chosen('#settings'), 'Windows');
  // A style made for Windows begins there, and a reader can see it as on the web.
  await device('1440');
  await told(page, '');
  await page.click('[data-set="preset"] [data-value="desktop"]');
  // The settings show a style once the app has it.
  await page.waitForFunction(() => window.told?.preset === 'desktop');
  assert.equal(await chosen('#settings'), 'Windows');
  assert.equal(adjusted(page), null);
  await device('1440');
  await told(page, 'device-web');
  await page.selectOption('#look', 'minimal');
  await told(page, '');
  assert.deepEqual(await devices('#settings'), ['Desktop', 'Tablet', 'Phone']);
});

check('A component’s page shows Fluent on the web, on Windows and on a phone', 'button/fluent2/', {}, async page => {
  const bar = page.locator('.frame-options').first();
  const pressed = () => bar.locator('[aria-pressed="true"]').allTextContents();
  const shown = text => page.waitForFunction(text => document.querySelector('iframe').src.includes(text), text);
  await shown('/fluent2/button/');
  assert.deepEqual(await bar.locator('button').allTextContents(), ['Web', 'Windows', 'Phone']);
  assert.deepEqual(await pressed(), ['Web']);
  await bar.locator('text=Windows').click();
  await shown('adjust=device-windows');
  assert.deepEqual(await pressed(), ['Windows']);
  await page.click('[data-set="preset"] >> text=Square');
  assert.deepEqual(await pressed(), ['Windows'], 'with another style');
  await bar.locator('text=Phone').click();
  assert.deepEqual(await pressed(), ['Phone']);
  // The next page goes on with it, and another design system has one for a computer.
  await page.goto(base + 'switch/fluent2/');
  await shown('adjust=device-windows');
  await bar.locator('text=Windows').click();
  assert.deepEqual(await pressed(), ['Windows']);
  await page.goto(base + 'button/minimal/');
  assert.deepEqual(await bar.locator('button').allTextContents(), ['Desktop', 'Phone']);
});

check('Stint on a phone: the drawer steps aside for the slider', 'stint/?look=sketch', {viewport: {width: 402, height: 874}, hasTouch: true, isMobile: true}, async page => {
  await told(page, '');
  await page.click('#customise');
  await slider(page, 'wobble').scrollIntoViewIfNeeded();
  await page.waitForTimeout(400);
  const {x, y, width, height} = await slider(page, 'wobble').boundingBox();
  const finger = await page.context().newCDPSession(page);
  const touch = (type, at) => finger.send('Input.dispatchTouchEvent', {type, touchPoints: type === 'touchEnd' ? [] : [{x: at, y: y + height / 2}]});
  await touch('touchStart', x + width / 2);
  for (let i = 1; i <= 8; i++) await touch('touchMove', x + width / 2 + i * width / 20);
  assert.equal(await page.locator('#settings-title').isVisible(), false, 'the drawer still covers the app');
  assert.equal(await slider(page, 'wobble').isVisible(), true);
  await touch('touchEnd');
  assert.equal(await page.locator('#settings-title').isVisible(), true, 'the drawer is gone');
  assert.notEqual(adjusted(page), null);
});

check('A component’s page: in place, without a step in the history', 'button/sketch/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
  assert.equal(await page.locator('#adjust .adjust-rows').isVisible(), false, 'folded at first');
  assert.match(await page.locator('.adjust-count').textContent(), /^Line wobble, Line curve/);
  await page.click('#adjust summary');
  const [frame, steps] = [await page.locator('iframe').first().elementHandle(), await page.evaluate(() => history.length)];
  await (await frame.contentFrame()).evaluate(() => { document.body.dataset.kept = 'yes'; });
  const box = await slider(page, 'line').boundingBox();
  await page.mouse.move(box.x + 8, box.y + box.height / 2);
  await page.mouse.down();
  for (let i = 1; i <= 20; i++) await page.mouse.move(box.x + 8 + i * (box.width - 16) / 20, box.y + box.height / 2);
  await page.mouse.up();
  const example = await frame.contentFrame();
  await page.waitForFunction(() => new URL(location).searchParams.get('adjust') === 'line-200').catch(() => {});
  await example.waitForFunction(() => /adjust=line-200/.test(location.hash)).catch(() => {});
  const at = await example.evaluate(() => [location.hash, document.body.dataset.kept]);
  assert.match(at[0], /adjust=line-200/);
  assert.equal(at[1], 'yes', 'the example was loaded again');
  assert.equal(await page.evaluate(() => history.length), steps, 'steps in the history');
  assert.equal(adjusted(page), 'line-200');
  assert.equal(await page.locator('.adjust-count').textContent(), '1 changed');
  assert.match(await page.locator('a[href*="stint/"][data-follow-look]').first().getAttribute('href'), /adjust=line-200/);
});

check('What an address names and the look doesn’t have is dropped', 'stint/?look=minimal&adjust=corners-24_corner-999_border-2', {}, async page => {
  await page.waitForFunction(() => new URL(location).searchParams.get('adjust') === 'border-2');
  await told(page, 'border-2');
  assert.equal(await words(page, 'border'), '2 px');
  for (const address of ['stint/?look=minimal&adjust=corners-24', 'stint/?look=ledger&adjust=corner-4', 'card/minimal/?adjust=corners-24', 'presets/minimal/bento/?adjust=corners-24']) {
    await page.goto(base + address);
    await page.waitForFunction(() => !new URL(location).searchParams.has('adjust')).catch(() => { throw new Error(address + ' keeps it'); });
    assert.equal(await page.locator('.adjust-reset').isVisible(), false, address);
  }
  // With a style that the look doesn't have, the app has its default one.
  await page.goto(base + 'stint/?look=minimal&preset=nothing');
  await told(page, '');
  assert.equal(await words(page, 'corner'), '8 px');
});

check('A component’s page shows only the settings that are seen there', 'button/minimal/', {}, async page => {
  const shown = () => page.locator('#adjust .adjust-row:visible [data-setting]').evaluateAll(all => all.map(one => one.dataset.setting));
  const under = id => page.locator('#adjust .adjust-row:has([data-setting="' + id + '"]) small');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="corner"]'));
  assert.equal(await page.locator('.adjust-count').textContent(), 'Corner radius, Border thickness');
  await page.click('#adjust summary');
  assert.deepEqual(await shown(), ['corner', 'border']);
  // What is changed elsewhere stays, to be taken back.
  await page.goto(base + 'button/minimal/?adjust=shadow-off');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shadow"]'));
  await page.click('#adjust summary');
  assert.deepEqual(await shown(), ['corner', 'border', 'shadow']);
  assert.equal(await under('shadow').textContent(), 'Not seen on this page');
  await page.click('.adjust-reset');
  assert.deepEqual(await shown(), ['corner', 'border']);
  // A toast's shadow is seen once it is open, and in the light alone.
  await page.goto(base + 'toast/minimal/');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shadow"]'));
  await page.click('#adjust summary');
  assert.equal(await under('shadow').textContent(), 'Once it is open');
  await page.click('.example [data-setting="theme"]');
  assert.equal(await slider(page, 'shadow').isVisible(), false, 'nobody sees a shadow in the dark');
});

check('Liquid Glass’s Tint stands where glass is seen, and Adjust is away where none is', 'button/liquid_glass/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="tint"]'));
  assert.equal(await page.locator('.adjust-count').textContent(), 'Tint');
  await page.goto(base + 'accordion/liquid_glass/');
  await page.waitForTimeout(1500);
  assert.equal(await page.locator('#adjust').isVisible(), false);
});

// Every slider in the dock, and the example above it.
const docked = async (page, picture) => {
  const at = await page.evaluate(picture => {
    const box = selector => document.querySelector(selector).getBoundingClientRect();
    const [dock, seen, bar] = [box('.docked'), box(picture), box('.docked .adjust-done')];
    return {over: Math.round(dock.top - Math.max(seen.top, 56)), of: Math.round(seen.height), foot: Math.round(innerHeight - dock.bottom), bar: bar.bottom <= innerHeight};
  }, picture);
  assert.ok(at.over >= Math.min(at.of, 220) && at.foot === 0 && at.bar, JSON.stringify(at));
};
for (const [where, viewport] of [['on a phone', {width: 402, height: 874}], ['in a low window', {width: 1366, height: 650}]]) {
  const touch = viewport.width < 500;
  await check('A component’s page ' + where + ': the sliders dock under the example', 'button/sketch/', {viewport, hasTouch: touch, isMobile: touch}, async page => {
    await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
    await page.click('#adjust summary');
    await page.waitForTimeout(300);
    await docked(page, '.viewport');
    assert.equal(await page.locator('.docked h2').textContent(), 'Adjust');
    await press(page, 'wobble', 'Home');
    assert.equal(await page.locator('.docked .sg-head .adjust-reset').isVisible(), true);
    await page.keyboard.press('Escape');
    assert.equal(await page.locator('.docked').count(), 0, 'Escape leaves the dock');
    assert.equal(await page.evaluate(() => document.activeElement.tagName), 'SUMMARY');
    assert.equal(await page.locator('.adjust-count').textContent(), '1 changed');
  });
}

check('A preset’s page on a phone: the sliders dock under the picture', 'presets/sketch/marker/', {viewport: {width: 402, height: 874}, hasTouch: true, isMobile: true}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
  assert.equal(await page.locator('#adjust').isVisible(), false, 'the sliders stand under the picture, out of sight');
  await page.click('.adjust-open');
  await page.waitForTimeout(300);
  await docked(page, '.preset-frame');
  await press(page, 'line', 'Home');
  await page.click('.adjust-done');
  assert.equal(await page.locator('#adjust').isVisible(), false);
  assert.equal(await page.locator('.adjust-open').textContent(), 'Adjust, 1 changed');
});

check('Stint’s devices and light and dark stand over a narrow window’s app, in step with the settings', 'stint/?look=sketch', {viewport: {width: 1000, height: 768}}, async page => {
  await told(page, '');
  await page.click('.stint-bar [data-set="theme"] [data-value="night"]');
  await page.waitForFunction(() => window.told.theme === 'night');
  await page.setViewportSize({width: 402, height: 874});
  assert.equal(await page.locator('.stint-bar [data-set="theme"] [aria-checked="true"]').textContent(), 'Dark');
  await page.click('#customise');
  assert.equal(await page.locator('#settings [data-set="theme"] [aria-checked="true"]').textContent(), 'Dark');
  await page.click('#settings [data-set="theme"] [data-value="day"]');
  await page.click('#settings [data-set="width"] [data-value="820"]');
  await page.selectOption('#language', 'es');
  await page.waitForFunction(() => window.told.theme === 'day' && window.told.lang === 'es');
  await page.keyboard.press('Escape');
  assert.equal(await page.locator('.stint-bar [data-set="theme"] [aria-checked="true"]').textContent(), 'Light');
  assert.equal(await page.locator('.stint-bar [data-set="width"] [aria-checked="true"]').textContent(), 'Tablet');
});

check('A preset’s page: what is changed goes along to Stint', 'presets/minimal/bento/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shadow"]'));
  await page.click('#adjust [data-setting="shadow"]');
  await page.waitForFunction(() => /adjust=shadow-off/.test(document.querySelector('a[data-stint]').href));
  assert.equal(adjusted(page), 'shadow-off');
  await page.click('.adjust-reset');
  await page.waitForFunction(() => !/adjust=/.test(document.querySelector('a[data-stint]').href));
  assert.equal(adjusted(page), null);
});

check('What a style alone has is said, and nothing is marked until a reader chooses', 'presets/appliance/toy/', {}, async page => {
  const own = id => page.locator('#adjust .adjust-row:has([data-setting="' + id + '"]) .adjust-value').textContent();
  const marked = page.locator('#adjust [data-setting="surface"] [aria-checked="true"]');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="surface"]'));
  assert.equal(await own('surface'), 'Stippled');
  assert.equal(await marked.count(), 0);
  await page.click('#adjust [data-value="grain"]');
  assert.equal(await marked.textContent(), 'Grain');
  assert.equal(await own('surface'), '');
  await page.waitForFunction(() => new URLSearchParams(location.search).get('adjust') === 'surface-grain');
  await page.click('.adjust-reset');
  assert.equal(await own('surface'), 'Stippled');
  assert.equal(await marked.count(), 0);
  // On a slider it lies between two stops, and an arrow leads to the next.
  await page.goto(base + 'presets/gloss/grand_piano/');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shine"]'));
  for (const [key, to] of [['ArrowRight', 'Candy'], ['ArrowLeft', 'Glossy']]) {
    assert.deepEqual([await words(page, 'shine'), await slider(page, 'shine').inputValue()], ['Lacquer', '2.5']);
    await press(page, 'shine', key);
    assert.equal(await words(page, 'shine'), to);
    await page.click('.adjust-reset');
  }
});

// The rows of a preset's table that Adjust has a setting for: [name, what the table says, what Adjust shows].
const compared = page => page.evaluate(() => {
  const said = new Map([...document.querySelectorAll('.preset-about dl > div')]
    .map(row => [row.querySelector('dt').textContent.toLowerCase(), row.querySelector('dd').lastChild.textContent.trim()]));
  return [...document.querySelectorAll('#adjust .adjust-row')].filter(row => !row.hidden).map(row => {
    const name = row.querySelector('span').textContent;
    const pressed = row.querySelector('.toggle')?.getAttribute('aria-pressed');
    const shown = pressed ? (pressed === 'true' ? 'On' : 'Off') :
      [row.querySelector('.adjust-value')?.textContent, row.querySelector('[aria-checked=true]')?.textContent].filter(Boolean).join(' and ');
    return [name, said.get(name.toLowerCase()), shown];
  }).filter(([, table]) => table !== undefined);
});
let rows = 0;
for (const look of looks) {
  const presets = Object.keys(lookData[look].styles ?? {}).map(style => 'presets/' + look + '/' + style + '/');
  checks.push(['A preset’s page of ' + look + ': what it changes is what Adjust shows', 'presets/', {}, async page => {
    await page.route(/\/examples(-wasm)?\//, route => route.abort());
    const wrong = [];
    for (const preset of presets) {
      await page.goto(base + preset);
      if (!await page.locator('#adjust').count()) continue;
      await page.waitForFunction(() => document.querySelector('#adjust [data-setting]'));
      for (const mode of ['day', 'night']) {
        const light = page.locator('.light-switch [data-value="' + mode + '"]');
        if (await light.count()) await light.click();
        const read = await compared(page);
        rows += read.length;
        for (const [name, table, shown] of read) {
          // What is so in dark mode alone, as a tube's glow, isn't compared in light mode.
          if (table.endsWith(' in dark mode') && mode === 'day') continue;
          if (table.replace(/ in dark mode$/, '') !== shown) wrong.push(preset + ' ' + mode + ', ' + name + ': "' + table + '", under Adjust "' + shown + '"');
        }
      }
    }
    for (const one of wrong) fault(look, one);
  }]);
}

await each(checks, run);
if (!args.looks && rows <= 200) fault('presets', 'only ' + rows + ' rows to compare');
await end(`${checks.length} checks, ${rows} rows of presets`);
