// Checks that no documentation page, and no preview in it, logs an error as a reader opens it: every component's page, and
// Stint in every design system.
//
// A component's page is opened in one design system, the next page in the next one, so that each has three or four.
// preview_fit_test.mjs listens to every example of every one. --every opens all pages in all of them, some 3,700, and
// watches each for a shorter while: before the docs go live, for it takes 40 minutes. --share 1/4 takes a part of them.
// --presets opens Stint in every preset, too; with --jobs 2, for more apps of glass side by side leave a computer without a
// graphics card no time to start any.
//
// The window is 1440 × 900. The previews load as they come into sight, so each is scrolled to and waited for until its app is
// there, and then watched until all of them are at rest, or for a while where one moves on: the errors looked for come as an
// app starts, takes the focus and builds its first frames. A page also fails
//
// - with a preview that has the browser build more than MOST_PROGRAMS shader programs as it starts: a first visit waits for
//   each, with the page held, up to a tenth of a second at a time;
// - when it needs more than MOST_FILES files from the site, its previews' included: GitHub Pages turns a reader away who asks
//   for too many. Stint in an old desktop needs the most: its letters are drawn for each size, in some 20 small files.
//
// How to run it is in browser_check.mjs. The page called stint is Stint.
import {countFrames, errorsOf, examplesOf, giveFinger, lookData, manifests, start} from './browser_check.mjs';

const {args, asked, base, browser, each, end, fault, looks, takes, wanted} = await start({
  every: {type: 'boolean', default: false},
  presets: {type: 'boolean', default: false},
});
const LOAD_MS = 60000;
// How long a started preview that doesn't come to rest is watched: its first frames, and the focus it asks for as it starts. One is at
// rest that has drawn nothing for so many of the browser's frames, with no file on its way: the longest that any on 113 pages of Frosted
// drew nothing and then went on was 18, as it waited for the preview before it to load the design system.
const SETTLE_MS = args.every ? 700 : 2500;
const REST_FRAMES = 30;
const MOST_PROGRAMS = 60;
const MOST_FILES = 66;

// The page of each component moves on by a look whatever --share takes of them.
const work = Object.keys(manifests).filter(asked).flatMap((page, i) => {
  const here = [...wanted.slice(i % wanted.length), ...wanted.slice(0, i % wanted.length)].filter(look => examplesOf(page, look).length);
  return (args.every ? here : here.slice(0, 1)).map(look => ({look, page}));
}).filter(({look, page}) => takes(look, page));
if (asked('stint')) work.push(...looks.map(look => ({look, page: 'stint'})));
if (asked('stint') && args.presets) {
  // One preset of every design system after the other.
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
  const loading = new Set();
  tab.on('request', request => {
    loading.add(request);
    const {origin, pathname} = new URL(request.url());
    if (origin === new URL(base).origin) files.add(pathname);
  });
  for (const over of ['requestfinished', 'requestfailed']) tab.on(over, request => loading.delete(request));
  await countFrames(tab);
  // How many programs are drawn ahead by the end depends on the machine: a finger holds them off. The design system comes after
  // the first frame, and knows of the fingers alone that come down after it.
  await giveFinger(tab);
  await tab.addInitScript(() => {
    window.programsBuilt = 0;
    const link = WebGL2RenderingContext.prototype.linkProgram;
    WebGL2RenderingContext.prototype.linkProgram = function (program) {
      window.programsBuilt++;
      return link.call(this, program);
    };
    window.firstFrame = new Promise(done => addEventListener('flutter-first-frame', () => done()));
    addEventListener('flutter-first-frame', () => {
      // Another one after every fourth frame: each has the app draw one more, and then it can rest.
      let touched = -4;
      const next = () => {
        if (flutterFrames.drawn - touched >= 4) {
          touched = flutterFrames.drawn;
          restFinger();
        }
        checkFrame(next);
      };
      next();
    });
  });
  try {
    const [address, apps] = page === 'stint'
      ? [`stint/?look=${look}${preset ? `&preset=${preset}` : ''}`, '#study iframe']
      : [`${page}/${look}/`, '.example iframe'];
    await tab.goto(base + address);
    await tab.waitForSelector(apps, {state: 'attached', timeout: LOAD_MS});
    const previews = await tab.locator(apps).all();
    for (const preview of previews) {
      // By script: the browser's own call waits until the frame stands still, which without a graphics card can take long.
      await preview.evaluate(frame => frame.scrollIntoView({block: 'center'}));
      await preview.contentFrame().locator('flutter-view').waitFor({state: 'attached', timeout: LOAD_MS});
    }
    const inEach = (ask, value) => Promise.all(previews.map(preview => preview.contentFrame().locator('html').evaluate(ask, value)));
    await inEach(async (_, ms) => {
      const late = new Promise((_, fail) => setTimeout(() => fail(new Error('no first frame')), ms));
      await Promise.race([firstFrame, late]);
    }, LOAD_MS);
    // Whether none draws anything for REST_FRAMES of the browser's frames.
    const rest = async () => (await inEach((_, left) => new Promise(done => {
      const {drawn} = flutterFrames;
      const next = () => {
        if (flutterFrames.drawn !== drawn) done(false);
        else if (left--) checkFrame(next);
        else done(!flutterFrames.waiting);
      };
      next();
    }), REST_FRAMES)).every(Boolean);
    for (const until = Date.now() + SETTLE_MS; Date.now() < until;) {
      if (await rest() && !loading.size) break;
    }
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
  for (const what of logged) fault([look, page, preset].filter(Boolean).join(' '), what);
});
await end(`${work.length} pages, ${most} files at most`);
