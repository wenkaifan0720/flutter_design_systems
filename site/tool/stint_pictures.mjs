// Takes the home page's pictures of Stint, one in each look: site/assets/stint-<look>.webp. Run it on a build whose Stint
// has changed, then build the site again.
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/stint_pictures.mjs [--base URL] [--looks a,b]
//
// Each is the Today page in a 1200 × 800 window, by day, in the look's own style. It drives a full Chrome without a
// window: the headless shell draws in software, too slowly for Liquid Glass.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
  },
});

const site = new URL('../', import.meta.url);
const looks = Object.entries(JSON.parse(fs.readFileSync(new URL('looks.json', site))))
  .filter(([id, look]) => args.looks ? args.looks.split(',').includes(id) : !look.reference);
const [width, height] = [1200, 800];

const browser = await chromium.launch({channel: 'chromium', args: ['--enable-gpu', '--use-angle=default']});
const context = await browser.newContext({viewport: {width, height}, deviceScaleFactor: 2});
const canvas = await context.newPage();
for (const [id, look] of looks) {
  const page = await context.newPage();
  await page.goto(new URL(`${look.wasm ? 'examples-wasm' : 'examples'}/?stint=${id}&theme=day`, args.base).href);
  await page.locator('flutter-view').waitFor({state: 'attached', timeout: 60000});
  // Its fonts and entrance animations.
  await page.waitForTimeout(4000);
  const shot = (await page.screenshot()).toString('base64');
  await page.close();
  const webp = await canvas.evaluate(async ([shot, width, height]) => {
    const image = new Image();
    image.src = 'data:image/png;base64,' + shot;
    await image.decode();
    const sheet = Object.assign(document.createElement('canvas'), {width, height});
    const draw = sheet.getContext('2d');
    draw.imageSmoothingQuality = 'high';
    draw.drawImage(image, 0, 0, width, height);
    return sheet.toDataURL('image/webp', .8).split(',')[1];
  }, [shot, width, height]);
  const file = new URL(`assets/stint-${id}.webp`, site);
  fs.writeFileSync(file, Buffer.from(webp, 'base64'));
  console.log(`${id}: ${Math.round(fs.statSync(file).size / 1024)} KB`);
}
await browser.close();
