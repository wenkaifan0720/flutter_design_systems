// Checks that Liquid Glass's browser warm-up makes the programs its parts draw with.
//
// A browser compiles a program (a pair of shaders) when something is first drawn with it, and nothing moves while it
// does: a tenth of a second or two on an iPhone. So the package draws a little of everything unseen in the first quiet
// moments (packages/liquid_glass_design_ui/lib/src/warm_up.dart). This opens every example of the look and every screen
// of Stint as a phone does, by day and by night, waits until that is done, and taps, holds, drags and scrolls what is
// there. A program the page has to make after that is one the list lacks. It is printed with the places that draw with
// it and what its text reads. So is one the list makes that nothing here draws with.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   python3 site/tool/serve.py &
//   node site/tool/warm_up_test.mjs --browser path/to/chrome [--app URL] [--pages p,q] [--screens a,b]
//                                   [--themes day,night] [--ratio 3] [--jobs 4] [--out report.json]
//
// --browser is a full Chrome, which draws with the graphics card. The headless shell draws in software, too slowly for
// Liquid Glass. --pages and --screens "" leave out the examples or Stint. --ratio is how many pixels a point has: 3 on
// most iPhones, 2 on an iPad and an iPhone SE. --out keeps the programs' texts.
//
// It exits with 1 when three components or more draw with a program the list lacks. One that fewer draw with is printed
// only: each program in the list is time that every app spends, on the phone too. A blur or a soft shadow has a program of
// its own while it fills its picture from side to side or from top to bottom, and the examples come to such a size by
// chance only. So blurs and shadows of ten thousand sizes are drawn as well, and it exits with 1, too, when one in a
// thousand takes a program the list lacks.
//
// Everything is done with a finger: a keyboard's focus rings are drawn with programs of their own, which the list
// leaves out.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    app: {type: 'string', default: 'http://127.0.0.1:8000/docs/examples-wasm/'},
    pages: {type: 'string'},
    screens: {type: 'string', default: 'today,tasks,detail,projects,project,team,time,report,chats,chat,settings'},
    themes: {type: 'string', default: 'day,night'},
    ratio: {type: 'string', default: '3'},
    jobs: {type: 'string', default: '4'},
    out: {type: 'string'},
    browser: {type: 'string'},
  },
});

const LOOK = 'liquid_glass';
const components = new URL('../examples/lib/components/', import.meta.url);
const examples = fs.readdirSync(components)
  .filter(page => fs.existsSync(new URL(`${page}/${LOOK}/`, components)))
  .filter(page => args.pages === undefined || args.pages.split(',').includes(page))
  .flatMap(page => Object.keys(JSON.parse(fs.readFileSync(new URL(`${page}/component.json`, components))).examples)
    .filter(example => fs.existsSync(new URL(`${page}/${LOOK}/${example.replaceAll('-', '_')}.dart`, components)))
    .map(example => `${page}/${example}`));
const themes = args.themes.split(',');
const LOAD_MS = 90000;
// The warm-up is done when no program has been made for this many ticks of a twentieth of a second. Its own pauses are of
// one second at most. It waits while something moves, so the examples start from one that rests.
const QUIET_TICKS = 50;
const RESTS = 'button/save-draft';
// How many controls are tapped in an example and in a screen of Stint, where a tap opens more of them, and which of them
// is dragged as well.
const TAPS = 6;
const SCREEN_TAPS = 18;
const DRAGGED = 2;
// How many sizes a blur and a shadow are drawn at, and which share of them has to take a program before the list needs it.
const SIZES = 10000;
const SHARE = 1 / 1000;

// Runs in the page before all else: keeps the programs by their text, when each was made and what drew with it.
function watch() {
  // Flutter takes a Mac with more than two touch points for an iPhone or iPad.
  Object.defineProperty(Navigator.prototype, 'maxTouchPoints', {get: () => 5});
  // The place that is open, or null while the page starts, and when it was opened: the one before may be drawn once more.
  window.place = null;
  let opened = 0;
  window.open = (place, route) => {
    window.place = place;
    opened = performance.now();
    if (route) location.hash = route;
  };
  const programs = window.programs = {};
  // In ticks, not in seconds: they come later on a busy computer, as the warm-up's own steps do.
  let ticks = 0, made = Infinity, frames = 0;
  setInterval(() => { ticks++; }, 50);
  addEventListener('flutter-first-frame', () => { made = ticks; });
  window.quiet = () => ticks - made;
  const next = window.requestAnimationFrame;
  window.requestAnimationFrame = act => {
    frames++;
    return next.call(window, act);
  };
  // Whether hardly a frame has been drawn since the last program was made.
  window.rests = () => frames < quiet();
  const texts = new WeakMap(), shaders = new WeakMap(), names = new WeakMap(), current = new WeakMap();
  const name = text => {
    let hash = 5381;
    for (let i = 0; i < text.length; i++) hash = (hash * 33 ^ text.charCodeAt(i)) >>> 0;
    return hash.toString(36);
  };
  const gl = WebGL2RenderingContext.prototype;
  const before = (method, act) => {
    const real = gl[method];
    gl[method] = function (...given) {
      act(this, ...given);
      return real.apply(this, given);
    };
  };
  before('shaderSource', (_, shader, text) => texts.set(shader, text));
  before('attachShader', (_, program, shader) => shaders.set(program, [...shaders.get(program) ?? [], texts.get(shader)]));
  before('linkProgram', (_, program) => {
    const text = shaders.get(program).join('\n');
    names.set(program, name(text));
    programs[name(text)] ??= {text, late: window.place, by: window.place ? {[window.place]: true} : {}};
    if (made !== Infinity) made = ticks;
    frames = 0;
  });
  before('useProgram', (context, program) => current.set(context, program && programs[names.get(program)]));
  for (const method of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements']) {
    before(method, context => {
      const program = current.get(context);
      if (program && window.place && performance.now() - opened > 300) program.by[window.place] = true;
    });
  }
}

// Runs in the page: what can be tapped, as [what it is and says, x, y].
function controls() {
  const roles = /^(button|tab|checkbox|switch|menuitem|menuitemradio|menuitemcheckbox|radio|option|link|combobox|slider)$/;
  return [...document.querySelectorAll('flt-semantics, input, textarea')].flatMap(node => {
    const role = node.getAttribute('role') ?? node.localName;
    if (!node.matches('input, textarea') && !node.hasAttribute('flt-tappable') && !roles.test(role)) return [];
    const box = node.getBoundingClientRect(), x = box.x + box.width / 2, y = box.y + box.height / 2;
    if (box.width < 4 || box.height < 4 || x < 0 || y < 0 || x > innerWidth || y > innerHeight) return [];
    return [[`${role} ${(node.getAttribute('aria-label') || node.textContent || '').slice(0, 24)}`, x, y]];
  });
}

// A finger: down at [x, y], still for [hold] ms, then to [to] within [ms], and up.
function finger(tab, x, y, {hold = 90, to, ms = 350} = {}) {
  return tab.evaluate(async ([x, y, hold, to, ms]) => {
    const send = (type, x, y) => document.querySelector('flutter-view').dispatchEvent(new PointerEvent(type, {
      bubbles: true, composed: true, cancelable: true, pointerId: 7, pointerType: 'touch', isPrimary: true, width: 20,
      height: 20, clientX: x, clientY: y, button: type === 'pointermove' ? -1 : 0, buttons: type === 'pointerup' ? 0 : 1,
    }));
    send('pointerdown', x, y);
    await new Promise(done => setTimeout(done, hold));
    const start = performance.now();
    for (let part = 0; to && part < 1;) {
      part = Math.min(1, (performance.now() - start) / ms);
      send('pointermove', x + (to[0] - x) * part, y + (to[1] - y) * part);
      await new Promise(requestAnimationFrame);
    }
    send('pointerup', ...to ?? [x, y]);
  }, [x, y, hold, to, ms]);
}

// Opens [place], at [route] of the app if that isn't where it is, and taps [taps] of the controls there, drags, holds and
// scrolls.
async function use(tab, place, {route, taps = TAPS} = {}) {
  await tab.evaluate(([place, route]) => open(place, route), [place, route]);
  await tab.waitForTimeout(900);
  const {width, height} = tab.viewportSize(), seen = new Set();
  const aside = ([, x, y], by) => [Math.min(width - 8, x + 100), Math.max(8, y - by)];
  for (let i = 0; i < taps; i++) {
    const control = (await tab.evaluate(controls)).find(([what]) => !seen.has(what));
    if (!control) break;
    seen.add(control[0]);
    await finger(tab, control[1], control[2]);
    await tab.waitForTimeout(950);
    if (i !== DRAGGED) continue;
    await finger(tab, control[1], control[2], {to: aside(control, 60)});
    await tab.waitForTimeout(700);
  }
  // A tap beside what stands open closes it.
  await finger(tab, 3, 3);
  await tab.waitForTimeout(700);
  const [first] = await tab.evaluate(controls);
  if (first) {
    await finger(tab, first[1], first[2], {to: aside(first, 0)});
    await tab.waitForTimeout(800);
    await finger(tab, first[1], first[2], {hold: 800});
    await tab.waitForTimeout(900);
  }
  await finger(tab, width / 2, height * .65, {hold: 0, to: [width / 2, height * .25], ms: 250});
  await tab.waitForTimeout(800);
}

// What a program's text reads: Skia's names for what it draws and cuts with, or the values of a shader of the package.
const READS = {
  'what lies below': /uDstTextureSampler/,
  'words': /texColor[^]*vTexIndex|vTexIndex[^]*texColor/,
  'a drawn shape': /^(?![^]*texColor)[^]*vTexIndex/,
  'a circle': /vcircleEdge/,
  'an oval': /vEllipseOffsets/,
  'a curve': /vQuadEdge/,
  'a hairline': /vHairQuadEdge/,
  'round corners': /v[Aa]rc[Cc]oord/,
  'a gradient': /uthresholds|uleftBorderColor|ustart_S\d/,
  'a blur': /uoffsetsAndKernel|uoffsets_S\d/,
  'a colour matrix': /um_S\d/,
  'a round cut': /uinnerRect_S\d/,
  'large corners': /uscale_S\d/,
  'a circle\'s cut': /ucircle_S\d/,
  'an oval\'s cut': /uellipse_S\d/,
  'a square cut': /urectUniform_S\d/,
  'a cut with straight sides': /uedgeArray/,
};
function reads(text) {
  const own = [...text.matchAll(/uniform [^;]*\bu([A-Z]\w*?)_S\d\w*(\[\d+\]);/g)].map(([, value, many]) => `u${value}${many}`);
  const pictures = (text.match(/uniform (?:\w+ )?sampler2D/g) ?? []).length;
  const found = [...own, ...Object.keys(READS).filter(what => READS[what].test(text)),
    ...pictures ? [`${pictures} picture${pictures > 1 ? 's' : ''}`] : []];
  return found.join(', ') || 'a plain fill';
}

const browser = await chromium.launch({
  ...(args.browser ? {executablePath: args.browser} : {}),
  args: ['--enable-gpu', '--ignore-gpu-blocklist', ...(process.platform === 'darwin' ? ['--use-angle=metal'] : [])],
});
// Every program by name: its text, the place that made it first where a tab was done warming up without it, and the places
// that drew with it after that.
const found = {}, errors = [], restless = [];
// The folder of the app's drawing engine, once a tab has loaded it.
let engine;

// A tab as a phone's, with its programs watched.
async function phone() {
  const context = await browser.newContext({viewport: {width: 402, height: 780}, deviceScaleFactor: Number(args.ratio),
    isMobile: true, hasTouch: true, serviceWorkers: 'block'});
  const tab = await context.newPage();
  await tab.addInitScript(watch);
  return tab;
}

// Opens the app at [address] in a tab of its own, and hands it to [act] once it is warm.
async function warm(address, act) {
  const tab = await phone();
  tab.on('pageerror', error => errors.push(`${address}: ${error}`));
  tab.on('request', request => { engine ??= request.url().match(/^.*\/canvaskit\/([0-9a-f]{12}\/)?/)?.[0]; });
  try {
    await tab.goto(args.app + address);
    // Asked four times a second, as asking in every frame would draw them.
    await tab.waitForFunction(ticks => quiet() > ticks, QUIET_TICKS, {timeout: LOAD_MS, polling: 250});
    const rests = await tab.evaluate(() => rests());
    if (!rests) restless.push(address);
    await act(tab);
    for (const [name, {text, late, by}] of Object.entries(await tab.evaluate('programs'))) {
      const program = found[name] ??= {text, late: null, by: new Set()};
      if (rests) program.late ??= late;
      for (const place of Object.keys(by)) program.by.add(place);
    }
  } catch (error) {
    errors.push(`${address}: ${error}`);
  } finally {
    await tab.context().close();
  }
}

// Draws a blur and a soft shadow at SIZES sizes, with the CanvasKit beside the app: the same Skia as in the app's own
// renderer, which makes the same programs. Tells for each program how many took it.
async function sizes() {
  const tab = await phone();
  await tab.route('**/sizes', route => route.fulfill({contentType: 'text/html', body: '<canvas></canvas>'}));
  await tab.goto(`${engine}sizes`);
  const taken = await tab.evaluate(async ([engine, many]) => {
    const {default: start} = await import(`${engine}canvaskit.js`);
    const kit = await start({locateFile: file => engine + file});
    const context = kit.MakeWebGLContext(kit.GetWebGLContext(document.querySelector('canvas')));
    const surface = kit.MakeRenderTarget(context, 1400, 800), canvas = surface.getCanvas();
    const fill = new kit.Paint(), layer = new kit.Paint(), shadow = new kit.Paint();
    for (const paint of [fill, shadow]) paint.setAntiAlias(true);
    for (let i = 1; i <= many; i++) {
      window.place = i;
      // Spread evenly over what the package draws, and the same each time.
      const [a, b, c, d] = [.8567, .7339, .6287, .5386].map(step => i * step % 1);
      const x = 40 + 20 * a, y = 40 + 20 * b, wide = 12 + 900 * c, high = 12 + 500 * d;
      const strong = 3.68 + 50 * ((a + b) % 1);
      layer.setImageFilter(kit.ImageFilter.MakeBlur(...Array(2).fill([1.02, 2.32, strong, strong][i % 4]), kit.TileMode.Decal, null));
      canvas.saveLayer(layer, kit.XYWHRect(x, y, wide, high));
      canvas.drawRect(kit.XYWHRect(x + 4, y + 4, wide - 8, high - 8), fill);
      canvas.drawCircle(x + wide / 2, y + high / 2, 3, fill);
      canvas.restore();
      const corner = Math.min(wide / 2, high / 2, [20, 78, 999][i % 3]);
      shadow.setMaskFilter(kit.MaskFilter.MakeBlur(kit.BlurStyle.Normal, i % 4 ? strong + .5 : 2, true));
      canvas.drawRRect(kit.RRectXY(kit.XYWHRect(x, y, wide, high), corner, corner), shadow);
      surface.flush();
    }
    return Object.entries(programs).map(([name, {text, by}]) => ({name, text, many: Object.keys(by).length}));
  }, [engine, SIZES]);
  await tab.context().close();
  return taken;
}

// A tab that is warm goes on from example to example; Stint starts anew for each screen.
const left = themes.flatMap(theme => examples.map(example => [example, theme]));
const screens = themes.flatMap(theme => args.screens.split(',').filter(Boolean).map(screen => [screen, theme]));
const route = ([example, theme]) => `#/${LOOK}/${example}?theme=${theme}&device=phone`;
await Promise.all(Array.from({length: Number(args.jobs)}, async () => {
  if (left.length) {
    await warm(`?a11y=1${route([RESTS, themes[0]])}`, async tab => {
      for (let next; (next = left.shift());) await use(tab, next.join(', '), {route: route(next)});
    });
  }
  for (let next; (next = screens.shift());) {
    const [screen, theme] = next;
    await warm(`?stint=${LOOK}&a11y=1&page=${screen}&theme=${theme}`,
      tab => use(tab, `Stint's ${screen}, ${theme}`, {taps: SCREEN_TAPS}));
  }
}));
const taken = engine ? await sizes() : [];
await browser.close();

// A place counts once, by day and by night.
const all = Object.entries(found).map(([name, {text, late, by}]) =>
  ({name, late, by: [...new Set([...by].map(place => place.split(', ')[0]))], reads: reads(text), text}));
const lacking = all.filter(program => program.late).sort((a, b) => b.by.length - a.by.length);
const vain = all.filter(program => !program.late && !program.by.length);
const say = ({name, late, by, reads}) => console.log(`  ${name.padEnd(8)}${String(by.length || '').padStart(4)}  ${reads}` +
  (late ? `  (${[late, ...by.filter(place => !late.startsWith(place))].slice(0, 3).join('; ')})` : ''));
console.log(`The list makes ${all.length - lacking.length} programs.`);
console.log(`${lacking.length} are lacking${lacking.length ? ', with how many examples and screens draw with each:' : '.'}`);
lacking.forEach(say);
console.log(`${vain.length} are drawn with by nothing here${vain.length ? ':' : '.'}`);
vain.forEach(say);
// The warm-up waits for good where something moves without end: what such a place needs counts only if another needs it.
if (restless.length) console.log(`The warm-up never came to its end at:\n  ${restless.join('\n  ')}`);
if (errors.length) console.log(`Errors:\n  ${errors.join('\n  ')}`);
const bySize = taken.filter(({name, many}) => many > SIZES * SHARE && !(name in found && !found[name].late));
console.log(`${bySize.length} are lacking for blurs and shadows of some sizes${bySize.length ? ':' : '.'}`);
for (const {name, text, many} of bySize) console.log(`  ${name.padEnd(8)}  ${reads(text)}  (one size in ${Math.round(SIZES / many)})`);
if (args.out) fs.writeFileSync(args.out, JSON.stringify({programs: all, taken, errors}, null, 1));
const shared = lacking.filter(({by}) => new Set(by.map(place => place.split('/')[0])).size > 2);
process.exit(errors.length || shared.length || bySize.length ? 1 : 0);
