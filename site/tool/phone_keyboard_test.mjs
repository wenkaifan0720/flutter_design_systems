// Checks what a phone's keyboard does to Stint opened by itself: the app hears of it and moves its field over it, and the
// browser has no reason to push the page. The browser is Chromium as a phone; no keyboard comes in one without a screen,
// so the page is told of it as a phone's browser tells it: the part that can be seen is lower than the page.
//
// - Without a width in its address the app fills the page, with one it has an element that wide.
// - As the keyboard comes, a message's field stands whole over it. As it goes, the field is back in its place.
// - The page behind the app has the app's own colour, light and dark.
//
// Without --looks it takes three design systems. How to run it is in browser_check.mjs.
import {devices} from 'playwright-core';
import {buildOf, start} from './browser_check.mjs';

const {args, base, browser, each, end, fault, looks} = await start();
const KEYBOARD = 330;

const context = await browser.newContext({...devices['Pixel 7'], viewport: {width: 402, height: 780}, deviceScaleFactor: 1});
await context.addInitScript(() => {
  let keyboard = 0;
  const own = Object.getOwnPropertyDescriptor(VisualViewport.prototype, 'height').get;
  Object.defineProperty(visualViewport, 'height', {get: () => own.call(visualViewport) - keyboard});
  window.keyboard = height => {
    keyboard = height;
    visualViewport.dispatchEvent(new Event('resize'));
  };
});

async function open(look, address) {
  const page = await context.newPage();
  await page.goto(base + buildOf(look) + '?stint=' + look + '&a11y=1&page=chat&' + address);
  await page.locator('textarea, input').first().waitFor({state: 'attached'});
  await page.waitForTimeout(1500);
  return page;
}
const filled = page => page.evaluate(() => document.body.getAttribute('flt-embedding') === 'full-page');

await each(args.looks ? looks : ['liquid_glass', 'frosted', 'material'], async look => {
  const wrong = what => fault(look, what);

  for (const theme of ['light', 'dark']) {
    const page = await open(look, 'theme=' + theme);
    if (!await filled(page)) wrong('the app does not fill the page');
    const field = page.locator('textarea, input').last();
    const box = async () => {
      const {y, height} = await field.boundingBox();
      return {top: Math.round(y), foot: Math.round(y + height)};
    };
    // Where the field stands once it is [right], or after ten seconds.
    const stands = async right => {
      await page.waitForTimeout(900);
      for (let i = 0; i < 90 && !right(await box()); i++) await page.waitForTimeout(100);
      return box();
    };
    const over = ({top, foot}) => foot <= 780 - KEYBOARD && top >= 0;
    const rest = await box();
    await field.tap();
    await page.evaluate(height => window.keyboard(height), KEYBOARD);
    const typing = await stands(over);
    if (!over(typing)) {
      wrong(theme + ': under the keyboard, which begins at ' + (780 - KEYBOARD) + ': the field is ' + typing.top + ' to ' + typing.foot);
    }
    await page.evaluate(() => {
      document.activeElement.blur();
      window.keyboard(0);
    });
    const back = ({top}) => Math.abs(top - rest.top) <= 1;
    const after = await stands(back);
    if (!back(after)) wrong(theme + ': the keyboard gone, the field is at ' + after.top + ', not at ' + rest.top);

    const [ground, scheme] = await page.evaluate(() => [getComputedStyle(document.documentElement).backgroundColor,
      document.documentElement.style.colorScheme]);
    const light = ground.match(/^rgb\((\d+), (\d+), (\d+)\)$/)?.slice(1).reduce((sum, part) => sum + Number(part), 0) > 384;
    if (!ground.startsWith('rgb(') || light !== (theme === 'light') || scheme !== theme) wrong(theme + ': the page is ' + ground + ', ' + scheme);
    await page.close();
  }

  const page = await open(look, 'theme=light#/?width=390');
  const width = await page.evaluate(() => document.querySelector('#preview')?.getBoundingClientRect().width);
  if (await filled(page) || width !== 390) wrong('asked for a width of 390 the app has ' + width);
  await page.close();
});
await end('a phone\'s keyboard');
