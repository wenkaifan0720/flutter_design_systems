// Checks that no documentation page, and no preview in it, logs an error as a reader opens it: every component's page, and
// Stint in every design system.
//
// A component's page is opened in one design system, the next page in the next one, so that each has three or four.
// preview_fit_test.mjs listens to every example of every one. --every opens all pages in all of them, some 3,700, and
// watches each for a shorter while: before the docs go live, for it takes 40 minutes. --share 1/4 takes a part of them.
//
// The window is 1440 × 900. The previews load as they come into sight, so each is scrolled to and waited for until its app is
// there, and then watched for a while: the errors looked for come as an app starts, takes the focus and builds its first
// frames. A page also fails
//
// - with a preview that has the browser build more than MOST_PROGRAMS shader programs as it starts: a first visit waits for
//   each, with the page held, up to a tenth of a second at a time;
// - when it needs more than MOST_FILES files from the site, its previews' included: GitHub Pages turns a reader away who asks
//   for too many.
//
// How to run it is in browser_check.mjs. The page called stint is Stint; --presets opens it in every preset, too. Two pages at
// a time (--jobs 2) are enough then: more of those made of glass side by side leave a machine without a graphics card no time
// to start any.
import {errorsOf, examplesOf, lookData, manifests, start} from './browser_check.mjs';

const {args, asked, base, browser, each, end, fault, looks} = await start({
  every: {type: 'boolean', default: false},
  presets: {type: 'boolean', default: false},
});
const LOAD_MS = 60000;
// How long a started preview is watched: its first frames, and the focus it asks for as it starts.
const SETTLE_MS = args.every ? 700 : 2500;
const MOST_PROGRAMS = 60;
const MOST_FILES = 60;

// The page of each component moves on by a look whatever --share takes of them.
const all = args.looks ? looks : Object.keys(lookData);
const work = Object.keys(manifests).filter(asked).flatMap((page, i) => {
  const here = [...all.slice(i % all.length), ...all.slice(0, i % all.length)].filter(look => examplesOf(page, look).length);
  return (args.every ? here : here.slice(0, 1)).map(look => ({look, page}));
}).filter(({look}) => looks.includes(look));
if (asked('stint')) work.push(...looks.map(look => ({look, page: 'stint'})));
if (asked('stint') && args.presets) {
  // One preset of every look after the other.
  const presets = looks.map(look => Object.keys(lookData[look].styles ?? {}).filter(preset => preset !== 'default')
    .map(preset => ({look, page: 'stint', preset})));
  for (let i = 0; presets.some(some => some.length > i); i++) work.push(...presets.flatMap(some => some[i] ?? []));
}

// The most files a page needed.
let most = 0;
await each(work, async ({look, page, preset}) => {
  const tab = await browser.newPage({viewport: {width: 1440, height: 900}});
  const logged = errorsOf(tab);
  const files = new Set();
  tab.on('request', request => {
    const {origin, pathname} = new URL(request.url());
    if (origin === new URL(base).origin) files.add(pathname);
  });
  // From its first frame on a finger stirs in the app's corner, and while one does RawDrawAhead builds none of the
  // programs a reader's first touch would wait for. It does so one at a time while nothing moves, and how many it has
  // got to by the end depends on the machine.
  await tab.addInitScript(() => {
    window.programsBuilt = 0;
    const link = WebGL2RenderingContext.prototype.linkProgram;
    WebGL2RenderingContext.prototype.linkProgram = function (program) {
      window.programsBuilt++;
      return link.call(this, program);
    };
    addEventListener('flutter-first-frame', () => {
      let y = 1;
      const touch = type => (document.elementFromPoint(1, y) ?? document.body).dispatchEvent(new PointerEvent(type, {
        bubbles: true, cancelable: true, composed: true, clientX: 1, clientY: y,
        pointerId: 7, pointerType: 'touch', isPrimary: true, button: type === 'pointerdown' ? 0 : -1, buttons: 1,
      }));
      touch('pointerdown');
      // Every twentieth frame: it waits for forty after the last touch.
      let frames = 0;
      const next = () => {
        if (++frames % 20 === 0) {
          y = 3 - y;
          touch('pointermove');
        }
        requestAnimationFrame(next);
      };
      next();
    });
  });
  try {
    const [address, apps] = page === 'stint'
      ? [`stint/?look=${look}${preset ? `&preset=${preset}` : ''}`, '#study iframe'] : [`${page}/${look}/`, '.example iframe'];
    await tab.goto(base + address);
    await tab.waitForSelector(apps, {state: 'attached', timeout: LOAD_MS});
    const previews = await tab.locator(apps).all();
    for (const preview of previews) {
      // By script: the browser's own call waits until the frame stands still, which on a machine without a graphics card it
      // may not do for half a minute.
      await preview.evaluate(element => element.scrollIntoView({block: 'center'}));
      await preview.contentFrame().locator('flutter-view').waitFor({state: 'attached', timeout: LOAD_MS});
    }
    await tab.waitForTimeout(SETTLE_MS);
    for (const [i, preview] of previews.entries()) {
      const built = await preview.contentFrame().locator('html').evaluate(() => window.programsBuilt);
      if (built > MOST_PROGRAMS) logged.push(`preview ${i + 1} built ${built} shader programs as it started`);
    }
    if (files.size > MOST_FILES) logged.push(`needs ${files.size} files, at most ${MOST_FILES}`);
    most = Math.max(most, files.size);
  } catch (error) {
    logged.push(`did not start: ${error.message.split('\n')[0]}`);
  }
  await tab.close();
  for (const what of logged) fault(`${look} ${page}${preset ? ` ${preset}` : ''}`, what);
});
await end(`${work.length} pages, ${most} files at most`);
