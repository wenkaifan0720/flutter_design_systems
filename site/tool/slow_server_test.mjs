// Checks that a page's previews come from a slow server, too.
//
// Every preview is an app in a frame of its own and loads its look's code in some ten files: the large parts the
// compiler made, and the small ones joined (site/tool/join_parts.dart). The previews of a page load their look in turn
// (site/examples/lib/in_turn.dart), so that each file comes once and the preview in sight is first.
//
// The page with the most previews is opened
// - from a server that takes DELAY_MS for a file: at no time more files than MOST are asked for, none is refused, the
//   preview in sight is first, and every one shows its example;
// - with the first preview's file of joined parts never coming: the others show their examples all the same, and so does
//   the same page in another tab, which doesn't wait for this one;
// - with every file failing, and with only the joined parts failing: every preview says so, and shows its example after
//   Retry.
//
// The page is Clay's, or that of --look. How to run it is in browser_check.mjs.
import {examplesOf, manifests, start} from './browser_check.mjs';

const {args, base, browser, end, fault} = await start({look: {type: 'string', default: 'clay'}});
const DELAY_MS = 400;
// More than one look's files, some 16, less than two looks'.
const MOST = 20;
const SHOWN_MS = 90000;
// What a preview may wait for one that hangs (in_turn.dart: 10 s each), and its own start.
const PAST_A_HANG_MS = 40000;

const previews = page => examplesOf(page, args.look).length;
const page = Object.keys(manifests).sort((a, b) => previews(b) - previews(a))[0];

// The look's small parts, joined.
const isJoined = url => url.includes(`_${args.look}.part.js`);

// The page in a new tab of [context], its files of code answered by [answer].
async function open(context, answer) {
  const tab = await context.newPage();
  await tab.route(/\.part\.js/, answer);
  await tab.goto(`${base}${page}/${args.look}/?a11y=1`);
  await tab.waitForSelector('.example iframe', {state: 'attached'});
  const frames = tab.locator('.example iframe');
  const count = await frames.count();
  return {tab, count, frame: i => frames.nth(i).contentFrame()};
}

// When preview [i] shows its example, in milliseconds from [since]; null when it doesn't in [within].
const shown = ({frame}, i, within, since = Date.now()) => frame(i).locator('[flt-semantics-identifier^="specimen-"]')
  .waitFor({state: 'attached', timeout: within}).then(() => Date.now() - since, () => null);

const context = () => browser.newContext({viewport: {width: 1440, height: 900}});
const slow = ms => new Promise(resolve => setTimeout(resolve, ms));

// Whether the preview in sight came first, on a page opened anew from a slow server.
async function inOrder() {
  const c = await context();
  let asked = 0, most = 0, refused = 0;
  c.on('request', request => {
    if (/\.part\.js/.test(request.url())) most = Math.max(most, ++asked);
  });
  c.on('requestfinished', request => {
    if (/\.part\.js/.test(request.url())) asked--;
  });
  c.on('requestfailed', () => refused++);
  const it = await open(c, async route => {
    await slow(DELAY_MS);
    await route.continue();
  });
  const since = Date.now();
  const at = await Promise.all(Array.from({length: it.count}, (_, i) => shown(it, i, SHOWN_MS, since)));
  if (most > MOST) fault('a slow server', `${most} files are asked for at once, at most ${MOST}`);
  if (refused) fault('a slow server', `${refused} requests are refused`);
  at.forEach((ms, i) => {
    if (ms === null) fault('a slow server', `preview ${i + 1} doesn't show its example`);
  });
  console.log(`a slow server: ${it.count} previews of ${page}, ${args.look}, ${most} files at once at most, shown after ${at.join(', ')} ms`);
  await c.close();
  return at.every(ms => ms >= at[0]);
}
// A preview out of sight waits a third of a second for the one in sight to ask (in_turn.dart). A busy machine now and
// then starts the one in sight later than that, so the order is wrong only when it is wrong each time.
if (!await inOrder() && !await inOrder() && !await inOrder()) {
  fault('a slow server', 'three times another preview comes before the one in sight');
}
{
  const c = await context();
  let first = true;
  const it = await open(c, async route => {
    // It never comes.
    if (first && isJoined(route.request().url())) first = false;
    else await route.continue();
  });
  const other = await open(c, route => route.continue());
  const [there, ...rest] = await Promise.all([
    shown(other, 0, 8000),
    ...Array.from({length: it.count - 1}, (_, i) => shown(it, i + 1, PAST_A_HANG_MS)),
  ]);
  if (first) fault('joined parts that never come', 'no file of them is asked for');
  if (there === null) fault('joined parts that never come', 'another tab waits for them');
  rest.forEach((ms, i) => {
    if (ms === null) fault('joined parts that never come', `preview ${i + 2} waits for them`);
  });
  console.log(`joined parts that never come: the other previews shown after ${rest.join(', ')} ms, another tab's after ${there} ms`);
  await c.close();
}
for (const [what, fails] of [['every file fails', () => true], ['the joined parts fail', isJoined]]) {
  const c = await context();
  let broken = true;
  const it = await open(c, async route => {
    if (broken && fails(route.request().url())) await route.abort();
    else await route.continue();
  });
  for (let i = 0; i < it.count; i++) {
    const retry = it.frame(i).getByText('Retry');
    if (!await retry.waitFor({state: 'attached', timeout: SHOWN_MS}).then(() => true, () => false)) {
      fault(what, `preview ${i + 1} doesn't offer Retry`);
    }
  }
  broken = false;
  for (let i = 0; i < it.count; i++) {
    // As a screen reader presses it.
    await it.frame(i).getByText('Retry').evaluate(button => button.click()).catch(() => {});
    if (await shown(it, i, SHOWN_MS) === null) fault(what, `preview ${i + 1} is still without its example after Retry`);
  }
  console.log(`${what}: ${it.count} previews tried again`);
  await c.close();
}
await end(`${page} in ${args.look}`);
