// Clicks every control on every Stint screen in the built site and checks that each one responds.
//
// A control is any node the app's semantics tree offers for activation: buttons, segments, chips,
// checks, switches, steppers, fields, pickers and menu triggers. Each is clicked with a mouse at
// 1440 px and tapped with a finger at 390 px, at its centre, the way a person would. It passes when
// something in the app changes: its own state (checked, selected, pressed, expanded, value), the
// screen, a menu, sheet or dialog that opens, or focus moving into a text field; or the browser's
// file chooser opens. When it opens a
// menu, sheet or dialog, one control inside it is clicked too and must respond in turn. A choice
// that is already selected may stay as it is.
//
// The screen is restored after each click (Escape, or a fresh load when Escape is not enough).
// Long lists are sampled: when a screen repeats one control six or more times (task rows, row
// menus, time entries), the first two are clicked.
//
// A group of choices that reaches the semantics tree as one control (its options merged into one
// label) fails as well: neither a pointer nor a screen reader can pick one option.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/stint_click_test.mjs [--base URL] [--editions a,b] [--screens today,tasks]
//                                       [--widths 1440,390] [--jobs 4] [--out report.json]
//                                       [--browser path/to/chrome] [--shots dir] [--page 0]
//
// First it checks the Stint page around the app (--page 0 skips it): its palette row stays hidden
// until the running edition names its palettes, lists six with the look's own chosen, keeps a
// choice across a reload and is rebuilt for another look; its tap-target note names the floor of
// what reaches the app (a pointer's on a desktop, a finger's on a phone). Each row of choices is
// one radiogroup: one tab stop, at the chosen option, and arrow keys, Home and End choose.
//
// With --shots, the screen as each failing control left it is saved there.
//
// The headless shell draws in software, too slowly for Liquid Glass: check that look with --browser and a full Chrome,
// which draws with the graphics card.
//
// ui_core's "Show menu" for a screen reader on the web (the semantics identifier
// RawContextMenu.showMenu) is the size of its region and lies under the region's own controls. Where
// controls inside its own box cover it wholly, it is a screen reader's way in, reached in reading
// order, and no pointer's target: it is recorded as reader only. Every other control must be reached
// at its centre. Each run first checks that rule on three small pages: covered by its own region's
// controls (reader only), covered by a control reaching past its box, and the same cover without the
// identifier (both failed).
//
// A control that shows a state of its own (a segment, a chip, a check, a switch, a row that can
// be current) must change that state, not something else: a group merged into one node turns a
// click on its third option into a change of its first.
//
// It exits with 1 when any control fails, and prints each failure as edition, width, screen and
// control.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/examples/'},
    editions: {type: 'string'},
    screens: {type: 'string', default: 'today,tasks,detail,comments,projects,project,team,time,report,settings'},
    widths: {type: 'string', default: '1440,390'},
    jobs: {type: 'string', default: '4'},
    out: {type: 'string'},
    shots: {type: 'string'},
    browser: {type: 'string'},
    page: {type: 'string', default: '1'},
  },
});

// Every Stint edition: one per look in site/looks.json, Flutter's own Material and Cupertino included.
const lookData = JSON.parse(fs.readFileSync(new URL('../looks.json', import.meta.url)));
const looks = Object.keys(lookData);
const editions = args.editions ? args.editions.split(',') : looks;
const screens = args.screens.split(',');
const widths = args.widths.split(',').map(Number);

// How long a control has to respond, and how long the app gets to settle after it does. Both count
// frames as well as time: the app shows its answer in a frame, and a loaded machine can go a
// second or more without one while the page itself still answers. A control is pressed once. Pressed
// again before the first answer showed, a toggle would be back where it was.
const RESPONSE_MS = 1500;
const RESPONSE_FRAMES = 30;
const SETTLE_MS = 450;
const PAUSE_FRAMES = 3;
// An answer that lasts a moment (a refresh's loading state) is never drawn when the frames stop for
// longer than it lasts. Only after such a gap, and only once the frames are back and show nothing
// changed, is the control pressed again, one time; the end of the run names every one.
const HELD_MS = 200;
// How long the app has to load a screen, with the page drawing; and how long the page may go
// without drawing at all, which is the machine's doing and not the app's.
const LOAD_MS = 90000;
const STALL_MS = 300000;
// A screen that repeats one control this often is a list; its first [SAMPLE] are clicked.
const LIST_AT = 6;
const SAMPLE = 2;
// Stint's choice groups (stint_core's words): two or more of one group's options in one control's
// label mean the group was merged into one node.
const CHOICE_GROUPS = [
  ['Low', 'Normal', 'High'],
  ['Planning', 'Review', 'Fieldwork'],
  ['System', 'Light', 'Dark'],
  ['100%', '150%', '200%'],
  ['Standard', 'Compact'],
  ['All', 'Open', 'Done'],
];
// States a control shows of itself; one that has any must change its own when it is clicked.
const OWN_STATES = ['aria-checked', 'aria-selected', 'aria-pressed', 'aria-current', 'aria-expanded', 'aria-valuenow'];
// Controls in an opened menu, sheet or dialog that only close it.
const CLOSE = /^(cancel|close|dismiss|back|done|ok|not now|keep editing|clear)$/i;

// Runs in the page: the semantics tree as controls (with their state) and a fingerprint of all of
// it. Positions are left out of the fingerprint, so scrolling alone is not a response.
function readTree() {
  // RawContextMenu.readerButtonIdentifier in ui_core.
  const readerButton = 'RawContextMenu.showMenu';
  // Whether controls that lie inside [e]'s box [r] cover all of it: no point of it reaches [e].
  const underOwnControls = (e, r) => {
    for (let i = 0; i < 9; i++) {
      for (let j = 0; j < 5; j++) {
        const top = document.elementFromPoint(r.x + r.width * (i + 0.5) / 9, r.y + r.height * (j + 0.5) / 5)
          ?.closest('[flt-tappable], input, textarea');
        if (!top || top === e || e.contains(top) || top.contains(e)) return false;
        const t = top.getBoundingClientRect();
        if (t.x < r.x - 0.5 || t.y < r.y - 0.5 || t.right > r.right + 0.5 || t.bottom > r.bottom + 0.5) return false;
      }
    }
    return true;
  };
  const roles = new Set(['button', 'checkbox', 'switch', 'radio', 'tab', 'slider', 'menuitem',
    'menuitemcheckbox', 'menuitemradio', 'link', 'combobox', 'textbox', 'spinbutton', 'option']);
  const states = ['aria-checked', 'aria-selected', 'aria-pressed', 'aria-expanded', 'aria-valuenow',
    'aria-valuetext', 'aria-current', 'aria-description', 'aria-disabled'];
  const text = e => (e.getAttribute('aria-label') ||
    [...e.childNodes].filter(n => n.nodeType === 3 || n.localName === 'span' ||
      n.localName === 'flt-semantics-label').map(n => n.textContent).join(' ') ||
    (e.localName !== 'flt-semantics' ? e.getAttribute('placeholder') || '' : '') ||
    (!e.querySelector('flt-semantics') ? e.textContent : '') || '').replace(/[ \t]+/g, ' ').trim();
  const nodes = [...document.querySelectorAll('flt-semantics, input, textarea')];
  const print = [];
  const controls = [];
  const overlays = [];
  for (const e of nodes) {
    // A running timer ticks without a click. It cannot prove that a control responded.
    if (e.closest('[flt-semantics-identifier="stint-elapsed"]')) continue;
    const role = e.getAttribute('role') || (e.localName === 'flt-semantics' ? '' : 'textbox');
    const label = text(e);
    const state = Object.fromEntries(states.filter(s => e.hasAttribute(s)).map(s => [s, e.getAttribute(s)]));
    if (e.localName !== 'flt-semantics') state.value = e.value;
    print.push(role + '|' + label + '|' + JSON.stringify(state));
    if (['dialog', 'alertdialog', 'menu', 'listbox'].includes(role) || e.getAttribute('aria-modal') === 'true') overlays.push(role);
    const actionable = e.localName !== 'flt-semantics' || e.hasAttribute('flt-tappable') ||
      (roles.has(role) && role !== 'textbox');
    // A field's semantics node holds its <input>: the input is the control.
    if (!actionable || (e.localName === 'flt-semantics' && e.querySelector(':scope > input, :scope > textarea'))) continue;
    const r = e.getBoundingClientRect();
    if (r.width < 2 || r.height < 2) continue;
    // Whether another control lies over its centre (a sticky bar, a pane's edge).
    const top = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2)?.closest('flt-semantics, input, textarea');
    // Only a node whose own box holds the point covers it (a node's child can reach past it).
    const tr = top?.getBoundingClientRect();
    const holds = !!tr && tr.x <= r.x + r.width / 2 && r.x + r.width / 2 <= tr.x + tr.width &&
      tr.y <= r.y + r.height / 2 && r.y + r.height / 2 <= tr.y + tr.height;
    const over = !!top && holds && top !== e && !e.contains(top) && !top.contains(e);
    // A field's own input drawn over a key in it (a picker's glyph) lets a press through to the
    // key; another control over it (a sticky bar's) takes the press.
    const underInput = over && top.localName !== 'flt-semantics';
    const readerOnly = over && e.getAttribute('flt-semantics-identifier') === readerButton && underOwnControls(e, r);
    const covered = over && !underInput && top.hasAttribute('flt-tappable') && !readerOnly;
    controls.push({role: role || 'button', label, state, x: r.x, y: r.y, w: r.width, h: r.height, covered, underInput,
      readerOnly,
      over: over ? (top.getAttribute('role') || top.localName) + ' ' + text(top).split('\n')[0] : '',
      disabled: state['aria-disabled'] === 'true' || e.disabled === true, focused: e === document.activeElement});
  }
  const active = document.activeElement;
  return {
    print: print.join('\n') + '\n@' + location.href,
    controls,
    overlays,
    typing: !!active && (active.localName === 'input' || active.localName === 'textarea'),
    w: innerWidth,
    h: innerHeight,
  };
}

// Runs in the page: the fingerprint alone, cheap enough to read in every frame, so a response that
// lasts a moment (a refresh's loading state) is still seen.
function readPrint() {
  const states = ['aria-checked', 'aria-selected', 'aria-pressed', 'aria-expanded', 'aria-valuenow',
    'aria-valuetext', 'aria-current', 'aria-description', 'aria-disabled'];
  const nodes = document.querySelectorAll('flt-semantics, input, textarea');
  let print = '';
  for (const e of nodes) {
    // A running timer ticks without a click. It cannot prove that a control responded.
    if (e.closest('[flt-semantics-identifier="stint-elapsed"]')) continue;
    print += (e.getAttribute('role') || '') + '|' + (e.getAttribute('aria-label') || '') + '|' +
      // A leaf's words in full (a stepper's figure keeps its length: 45 to 50); a parent's length.
      (e.querySelector('flt-semantics') ? e.textContent.length : e.textContent) + '|' + states.map(s => e.getAttribute(s) ?? '').join(',') +
      (e.localName === 'flt-semantics' ? '' : '|' + e.value) + '\n';
  }
  const active = document.activeElement;
  return {print: print + '@' + location.href,
    typing: !!active && (active.localName === 'input' || active.localName === 'textarea')};
}

// Runs in the page before the app: `stintWatch`, what the test waits on there.
function installWatch(readPrint, stallMs) {
  let frames = 0;
  let last = performance.now();
  let armed = null;
  const tick = () => {
    frames++;
    const time = performance.now();
    if (armed) armed.held = Math.max(armed.held, time - last);
    last = time;
    if (armed && !armed.change) {
      const now = readPrint();
      if (now.print !== armed.from.print || (now.typing && !armed.from.typing)) armed.change = now;
    }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
  // Resolves once [ms] have passed and [count] frames were drawn, or [early] says so.
  const passed = (ms, count, early = () => false) => new Promise((resolve, reject) => {
    const from = performance.now();
    const first = frames;
    const timer = setInterval(() => {
      const time = performance.now() - from;
      const drawn = frames - first;
      if (early() || (time >= ms && drawn >= count)) {
        clearInterval(timer);
        resolve();
      } else if (time > ms + stallMs) {
        clearInterval(timer);
        reject(new Error('the page drew ' + drawn + ' frames in ' + Math.round(time / 1000) + ' s'));
      }
    }, 15);
  });
  window.stintWatch = {
    passed,
    // Before a press: what the screen reads now.
    arm() {
      armed = {from: readPrint(), held: 0};
    },
    // After it: the first change since, if one came in that time and those frames, and the longest
    // the page went without a frame.
    async answer(ms, count) {
      const mine = armed;
      await passed(ms, count, () => !!mine.change);
      return {change: mine.change ? {typing: mine.change.typing} : null, held: Math.round(mine.held)};
    },
  };
}

// A control's name across reads: role, label and its place among controls of that role and label.
function keyed(tree) {
  const seen = new Map();
  for (const c of tree.controls) {
    const base = c.role + '|' + c.label;
    const n = seen.get(base) ?? 0;
    seen.set(base, n + 1);
    c.key = base + '#' + n;
    c.shape = c.label.replace(/\d+/g, '#');
    // Controls of one size and column are one list's rows, whatever their labels.
    c.family = [c.role, Math.round(c.x), Math.round(c.w), Math.round(c.h), Object.keys(c.state).sort().join()].join('|');
  }
  return tree;
}

const selected = c => c.state['aria-selected'] === 'true' || c.state['aria-current'] === 'true' ||
  c.state['aria-current'] === 'page' || c.state['aria-pressed'] === 'true' ||
  (['radio', 'tab', 'option', 'menuitemradio'].includes(c.role) && c.state['aria-checked'] === 'true') ||
  // A text field that has the focus already: a press puts the caret where it is.
  (c.role === 'textbox' && c.focused);

const describe = c => (c.label.split('\n')[0] || '(unlabelled)') + ' [' + c.role + ']';

async function run(browser, edition, width) {
  const phone = width <= 390;
  const context = await browser.newContext({
    viewport: {width, height: phone ? 844 : 960},
    hasTouch: phone,
    isMobile: phone,
    deviceScaleFactor: 1,
  });
  await context.addInitScript(`(${installWatch})(${readPrint}, ${STALL_MS})`);
  const page = await context.newPage();
  page.setDefaultTimeout(STALL_MS);
  // A key that opens the device's file chooser responds, though nothing in the page changes: the
  // chooser is the browser's own. Listening takes it from the browser, so none is left open.
  let choosers = 0;
  page.on('filechooser', () => choosers++);
  const results = [];
  const tested = new Set();
  const screensRead = new Set();
  const read = async () => keyed(await page.evaluate(readTree));
  // At least [ms], and enough frames for what is moving to have moved.
  const pause = ms => page.evaluate(([ms, count]) => stintWatch.passed(ms, count), [ms, PAUSE_FRAMES]);

  // Asks [ready] until it says so, for [LOAD_MS] with the page drawing.
  async function until(problem, ready) {
    for (let waited = 0; !await ready(); waited += 250) {
      if (waited >= LOAD_MS) throw new Error(problem);
      await pause(250);
    }
  }

  async function open(screen) {
    const q = new URLSearchParams({stint: edition, page: screen, theme: 'day', dir: 'ltr', a11y: '1'});
    // A look that needs WebAssembly has a build of its own beside the others'.
    const app = lookData[edition].wasm ? new URL('../examples-wasm/', args.base).href : args.base;
    await page.goto(app + '?' + q, {waitUntil: 'domcontentloaded'});
    await until('the screen did not load', () => page.evaluate(() => {
      const labels = [...document.querySelectorAll('flt-semantics')].map(e => e.getAttribute('aria-label') || '');
      return labels.length > 10 && !labels.some(l => /^Loading/.test(l));
    }));
    // The task list can settle before its editor opens. Every English edition
    // exposes the editor's Title field once the requested record is present.
    if (screen === 'detail') {
      const title = page.getByRole('textbox', {name: 'Title', exact: true});
      await until('the task did not open', () => title.count());
    }
    // Wait for the route and any controls beneath it to finish moving.
    return settle(6);
  }

  // Waits until [calm] + 1 reads in a row agree, the controls' places too, so loads and animations
  // (a route still sliding over the one it covers) have finished.
  async function settle(calm = 2) {
    const places = t => t.controls.map(c => `${Math.round(c.x)},${Math.round(c.y)}`).join(' ');
    let last = await read();
    let same = 0;
    for (let i = 0; i < 40 && same < calm; i++) {
      await pause(150);
      const next = await read();
      same = next.print === last.print && places(next) === places(last) ? same + 1 : 0;
      last = next;
    }
    return last;
  }

  async function press(c) {
    // A check row (its box and its words one target, a node far wider than tall) is pressed on
    // its words, just past a box at its start, as a person reaches for the word. Stint runs
    // left to right here.
    const row = c.role === 'checkbox' && c.w > 3 * c.h;
    const x = row ? c.x + Math.min(c.h + 8, c.w / 2) : c.x + c.w / 2;
    const y = c.y + c.h / 2;
    if (phone) {
      await page.touchscreen.tap(x, y);
    } else {
      await page.mouse.move(x, y);
      await page.mouse.down();
      await page.mouse.up();
    }
  }

  // [want] in [tree]: by name, or, when its label carries a value that has changed since (a
  // stepper's figure, a picker's date), by its label with the figures left out.
  const find = (tree, want) => tree.controls.find(v => v.key === want.key) ??
    tree.controls.find(v => v.role === want.role && v.shape === want.shape);

  // Brings [want] to the middle band of the screen, clear of sticky bars (which the semantics
  // tree does not show), scrolling the pane under it; where the pane can scroll no further, as
  // close as it goes. Inside an open overlay ([stay]) a control in view is taken where it is: a
  // scroll would close a dropdown. Returns the control at rest, or why it cannot be reached.
  async function reveal(want, stay = false) {
    let last = 'it is gone';
    let previous = null;
    let searched = 0;
    for (let i = 0; i < 12; i++) {
      const tree = await read();
      const c = find(tree, want);
      if (!c) {
        // A lazy list builds only the rows near its view: look for it further along, then back.
        if (searched >= 16) return {why: last};
        await page.mouse.move(Math.min(Math.max(want.x + 12, 4), tree.w - 4), tree.h / 2);
        await page.mouse.wheel(0, searched < 6 ? 500 : -500);
        await pause(250);
        searched++;
        i--;
        continue;
      }
      const inside = c.y >= 0 && c.y + c.h <= tree.h && c.x >= 0 && c.x + c.w <= tree.w;
      const middle = stay ? inside : c.y >= tree.h * 0.2 && c.y + c.h <= tree.h * 0.75;
      last = c.covered ? 'covered by ' + c.over : 'out of view at ' + [c.x, c.y].map(Math.round);
      const resting = previous && previous.x === c.x && previous.y === c.y;
      // In the band and at rest, or as far as the pane goes and in view.
      if (resting && inside && !c.covered && (middle || i > 0)) return c;
      if (c.x < 0 || c.x + c.w > tree.w) return {why: last};
      if (!middle && !(resting && i > 1)) {
        const delta = c.y + c.h / 2 - tree.h / 2;
        // Over its own pane, mid-screen, clear of sticky bars that do not scroll.
        await page.mouse.move(c.x + Math.min(12, c.w / 2), tree.h / 2);
        await page.mouse.wheel(0, Math.max(-600, Math.min(600, delta)));
      }
      previous = c;
      await pause(200);
    }
    return {why: last};
  }

  // A slider moves under a drag or its keys, not a tap: step it the way a screen reader does,
  // through the value of the node the platform sees.
  async function nudge(c) {
    await page.evaluate(({x, y, w, h}) => {
      // The slider's own node: the one at its place, not a field drawn over it (a stepper's figure).
      const e = [...document.querySelectorAll('[role=slider]')].find(n => {
        const r = n.getBoundingClientRect();
        return Math.abs(r.x - x) < 2 && Math.abs(r.y - y) < 2 && Math.abs(r.width - w) < 2 && Math.abs(r.height - h) < 2;
      });
      if (!e) return;
      if (e.localName === 'input') {
        e.value = String(Math.min(Number(e.max || 100), Number(e.value) + 1));
        e.dispatchEvent(new Event('input', {bubbles: true}));
        e.dispatchEvent(new Event('change', {bubbles: true}));
      } else {
        e.focus();
        e.dispatchEvent(new KeyboardEvent('keydown', {key: 'ArrowRight', bubbles: true}));
      }
    }, {x: c.x, y: c.y, w: c.w, h: c.h});
  }

  // Clicks [c] and waits for any change; returns the tree after it, or null when nothing changed.
  async function respond(c, before, entry) {
    held = 0;
    const after = await clicked(c, before);
    if (after || held < HELD_MS || selected(c)) return after;
    entry.again = held;
    return clicked(c, await read());
  }

  async function clicked(c, before) {
    await arm();
    const chose = choosers;
    // A slider under its own field's input is reached the way a screen reader reaches it.
    if (!(c.role === 'slider' && c.underInput)) await press(c);
    let after = await changed(before, c.role === 'slider' ? 600 : RESPONSE_MS);
    if (!after && choosers > chose) return {...before, change: ['the file chooser opened']};
    // A press that left the slider's value as it was (it reached the stepper's figure under it):
    // step it the way a screen reader does.
    const own = a => a && find(a, c);
    if (c.role === 'slider' && !(own(after) && JSON.stringify(own(after).state) !== JSON.stringify(c.state))) {
      await arm();
      await nudge(c);
      after = await changed(before, RESPONSE_MS) ?? after;
    }
    // A wide row's node can reach past what it draws (a check and its label at the start of a
    // full-width row): try its start, where the pointer target is.
    if (!after && c.role !== 'slider' && c.w > 160) {
      await arm();
      await press({...c, x: c.x + 4, w: 24});
      after = await changed(before, RESPONSE_MS);
    }
    return after;
  }

  // The longest the page went without a frame after the last control was pressed.
  let held = 0;
  const arm = () => page.evaluate(() => stintWatch.arm());

  async function changed(before, wait) {
    const answer = await page.evaluate(([ms, count]) => stintWatch.answer(ms, count), [wait, RESPONSE_FRAMES]);
    held = Math.max(held, answer.held);
    const change = answer.change;
    if (!change) return null;
    await pause(SETTLE_MS);
    const after = await settle();
    const was = new Set(before.print.split('\n'));
    after.change = change.typing && !before.typing ? ['focus in a text field']
      : after.print.split('\n').filter(line => !was.has(line)).slice(0, 3);
    return after;
  }

  async function shoot(entry) {
    if (!args.shots) return;
    entry.shot = `${args.shots}/${edition}-${width}-${entry.screen}-${results.length}.png`;
    await page.screenshot({path: entry.shot}).catch(() => {});
  }

  const sameScreen = (a, b) => {
    const names = t => t.controls.map(c => c.role + '|' + c.label).sort().join('\n');
    return names(a) === names(b) && a.overlays.length === b.overlays.length;
  };

  for (const screen of screens) {
    // Flutter's own Material and Cupertino have no report: its address opens the timesheet.
    if (screen === 'report' && lookData[edition]?.reference) continue;
    let base;
    try {
      base = await open(screen);
    } catch (error) {
      results.push({edition, width, screen, control: '(screen)', result: 'failed', detail: 'did not open: ' + error.message.split('\n')[0]});
      continue;
    }
    // Every screen has controls: one that shows none has not drawn.
    if (!base.controls.length) {
      results.push({edition, width, screen, control: '(screen)', result: 'failed', detail: 'showed no controls'});
      continue;
    }
    // A screen may share every control with one already tested (a report under the timesheet's
    // tabs), but not all its words: one that reads the same is that screen, opened in its place.
    const shown = base.print.slice(0, base.print.lastIndexOf('\n@'));
    if (screensRead.has(shown)) {
      results.push({edition, width, screen, control: '(screen)', result: 'failed', detail: 'showed a screen already tested'});
      continue;
    }
    screensRead.add(shown);
    for (const c of base.controls) {
      const groups = CHOICE_GROUPS.filter(g => g.filter(word => c.label.split('\n').includes(word)).length >= 2);
      for (const g of groups) {
        results.push({edition, width, screen, control: describe(c), result: 'failed',
          detail: 'its options (' + g.join(', ') + ') are one control, so none can be picked'});
      }
    }
    // Which controls to click: each once per edition and width, lists sampled.
    const families = new Map();
    for (const c of base.controls) families.set(c.family, (families.get(c.family) ?? 0) + 1);
    const taken = new Map();
    const queue = [];
    for (const c of base.controls) {
      const name = c.role + '|' + c.label;
      if (tested.has(name)) continue;
      if (families.get(c.family) >= LIST_AT) {
        const n = taken.get(c.family) ?? 0;
        if (n >= SAMPLE) continue;
        taken.set(c.family, n + 1);
      }
      tested.add(name);
      queue.push(c);
    }
    for (const want of queue) {
      const entry = {edition, width, screen, control: describe(want)};
      if (process.env.STINT_CLICK_DEBUG) console.error(edition, width, screen, describe(want), base.controls.length);
      results.push(entry);
      if (want.disabled) {
        entry.result = 'disabled';
        continue;
      }
      if (want.readerOnly) {
        entry.result = 'reader only';
        continue;
      }
      try {
        const c = await reveal(want);
        if (c.why) {
          entry.result = 'failed';
          entry.detail = 'could not be reached: ' + c.why;
          await shoot(entry);
          base = await open(screen);
          continue;
        }
        // Brought into view, it lies wholly under its own region's controls.
        if (c.readerOnly) {
          entry.result = 'reader only';
          continue;
        }
        // A Search button submits its field: give the field a word first.
        if (c.role === 'button' && /^search/i.test(c.label)) {
          const field = (await read()).controls.find(v => v.role === 'textbox' && /search/i.test(v.label));
          if (field) {
            await page.mouse.click(field.x + field.w / 2, field.y + field.h / 2);
            await page.keyboard.type('print');
            await pause(RESPONSE_MS);
          }
        }
        const before = await read();
        const after = await respond(c, before, entry);
        if (!after) {
          entry.result = selected(c) ? 'already selected' : 'failed';
          if (entry.result === 'failed') entry.detail = 'nothing changed when it was ' + (phone ? 'tapped' : 'clicked');
        } else {
          entry.result = 'responded';
          entry.change = after.change;
          const own = find(after, c);
          // Where you are (aria-current) marks a place; a press need not move it.
          const stateful = OWN_STATES.some(k => k !== 'aria-current' && k in c.state) ||
            ['checkbox', 'switch', 'radio', 'tab', 'slider'].includes(c.role);
          if (own && stateful && !selected(c) && own.label === c.label &&
              JSON.stringify(own.state) === JSON.stringify(c.state)) {
            entry.result = 'failed';
            entry.detail = 'its own state did not change; something else did: ' + (after.change[0] ?? '');
          }
          // A menu, sheet or dialog opened: one control inside it must respond too.
          const now = new Set(after.controls.map(v => v.role + '|' + v.label));
          const gone = before.controls.filter(v => !now.has(v.role + '|' + v.label)).length;
          const tabs = t => t.controls.filter(v => v.role === 'tab').map(v => v.label + v.state['aria-selected']).join();
          const moved = tabs(after) !== tabs(before) && tabs(after) !== '';
          const opened = after.overlays.length > before.overlays.length ||
            (c.state['aria-expanded'] === 'false' && find(after, c)?.state['aria-expanded'] === 'true') ||
            // A modal barrier hides what lies under it; a move to another screen keeps the tabs.
            (gone >= before.controls.length * 0.6 && !moved);
          if (opened) {
            const old = new Set(before.controls.map(v => v.role + '|' + v.label));
            const fresh = after.controls.filter(v => !old.has(v.role + '|' + v.label) && !v.disabled &&
              !selected(v) && !CLOSE.test(v.label.split('\n')[0]) && v.label);
            // A choice in it rather than its search field, which already has focus.
            const inner = fresh.find(v => v.role !== 'textbox') ?? fresh[0];
            if (inner) {
              const target = await reveal(inner, true);
              const inside = !target.why && await respond(target, await read(), entry);
              entry.inner = describe(inner);
              if (!inside) {
                entry.result = 'failed';
                entry.detail = 'opened, but ' + describe(inner) + ' inside it ' +
                  (target.why ? 'could not be reached: ' + target.why : 'did not respond');
                // As it stands, before it is closed again.
                await shoot(entry);
              }
            }
          }
        }
        // Back to the screen as it was: Escape closes what opened, else load it again.
        let now = await read();
        if (!sameScreen(now, base)) {
          await page.keyboard.press('Escape');
          now = await settle();
        }
        base = sameScreen(now, base) ? now : await open(screen);
      } catch (error) {
        entry.result = 'failed';
        entry.detail = 'error: ' + error.message.split('\n')[0];
        base = await open(screen).catch(() => base);
      }
      if (entry.result === 'failed' && !entry.shot) await shoot(entry);
    }
  }
  await context.close();
  return results;
}

// The Stint page: its palette and style rows, their keys and the tap-target note, on a desktop and
// on a phone.
// With the overlay on, the note names the floor the look declares: its pointer's on a desktop, a finger's on a
// phone. A look whose floor under a finger is below 40 has it raised to 40 by 40 there, as an app would; the rest
// say 40 by 40 under a finger and 24 by 24 for a pointer. [desktop, phone].
const tapNotes = {
  fluent2: ['Larger tap targets: 40 by 40 under a finger, raised from Fluent’s own 24 × 24. A pointer reaches the controls here: green meets the 24 × 24 pointer minimum',
    'Larger tap targets: 40 by 40 under a finger, raised from Fluent’s own 24 × 24. Green meets it'],
  carbon: ['Larger tap targets: 40 by 40 under a finger; Carbon sets no minimum of its own. A pointer reaches the controls here, at Carbon’s own sizes.',
    'Larger tap targets: 40 by 40 under a finger; Carbon sets no minimum of its own. Green meets it'],
  liquid_glass: ['Larger tap targets: 40 by 40 under a finger, raised from 28 × 28. A pointer reaches the controls here: green meets the 24 × 24 pointer minimum',
    'Larger tap targets: 40 by 40 under a finger, raised from 28 × 28. Green meets it'],
  material_expressive: ['the 48 × 48 pointer minimum (48 × 48 on touch, Compose’s minimum)', 'the 48 × 48 touch minimum (Compose’s minimum)'],
};

async function checkPage(browser) {
  const results = [];
  const record = (width, control, problem) => results.push({edition: '(page)', width, screen: 'stint page',
    control, result: problem ? 'failed' : 'passed', ...(problem ? {detail: problem} : {})});
  const address = look => new URL('../stint/?look=' + look, args.base).href;
  const menu = page => page.evaluate(() => {
    const group = document.querySelector('[data-set="accent"]');
    return {hidden: group.closest('.prow, .sgroup').hidden, options: [...group.querySelectorAll('[role="radio"]')].map(b =>
      ({id: b.dataset.value, name: b.textContent.trim(), pressed: b.getAttribute('aria-checked') === 'true',
        tabbable: b.tabIndex === 0}))};
  });
  const listed = page => page.waitForFunction(() => {
    const group = document.querySelector('[data-set="accent"]');
    return !group.closest('.prow, .sgroup').hidden && group.querySelector('[role="radio"]');
  }, null, {timeout: 90000});
  const [first, second] = editions.length > 1 ? editions : [editions[0], looks.find(l => l !== editions[0])];

  for (const phone of [false, true]) {
    const width = phone ? 390 : 1440;
    const context = await browser.newContext(phone
      ? {viewport: {width, height: 844}, hasTouch: true, isMobile: true, deviceScaleFactor: 1,
          userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1'}
      : {viewport: {width, height: 960}, deviceScaleFactor: 1});
    // A phone's browser says so in its platform too, which Flutter reads (with touch points).
    if (phone) {
      await context.addInitScript(() => {
        Object.defineProperty(navigator, 'platform', {get: () => 'iPhone'});
        Object.defineProperty(navigator, 'maxTouchPoints', {get: () => 5});
      });
    }
    const page = await context.newPage();
    try {
      await page.goto(address(first), {waitUntil: 'domcontentloaded'});
      if (!phone) {
        const start = await menu(page);
        record(width, 'Accent before the app names its palettes',
          start.hidden && start.options.length === 0 ? null : 'shown before the app named its palettes');
      }
      await listed(page);
      const own = await menu(page);
      const names = own.options.map(o => o.name);
      record(width, 'Accent lists the look\'s six palettes',
        own.options.length !== 6 ? 'lists ' + own.options.length + ': ' + names.join(', ')
          : new Set(names).size !== 6 || names.some(n => !n) ? 'names repeat or are empty: ' + names.join(', ')
          : !own.options[0].pressed || own.options.slice(1).some(o => o.pressed) ? 'the look\'s own is not the one chosen'
          : own.options.filter(o => o.tabbable).length !== 1 || !own.options[0].tabbable ? 'not one tab stop at the chosen palette'
          : null);
      // Beside a wide window the settings sit in a column and the whole app shows; on a phone they
      // open from Customise.
      if (!phone) {
        const fit = await page.evaluate(() => {
          const settings = document.querySelector('#settings').getBoundingClientRect();
          const app = document.querySelector('#study .viewport').getBoundingClientRect();
          return {beside: !document.querySelector('#settings').hasAttribute('role') && settings.left >= app.right,
            fits: app.bottom <= innerHeight + 1, across: document.documentElement.scrollWidth <= innerWidth};
        });
        record(width, 'Settings beside the app; the whole app in the window',
          fit.beside && fit.fits && fit.across ? null : JSON.stringify(fit));
      } else {
        await page.click('#customise');
      }
      // The note names the floor of what reaches the app here.
      await page.click('[data-toggle="targets"]');
      // The note follows the app's answer.
      await page.waitForFunction(() => /tap targets/i.test(document.querySelector('#quick-note').textContent),
        null, {timeout: STALL_MS}).catch(() => {});
      const note = await page.textContent('#quick-note');
      const want = (tapNotes[first] ?? ['the 24 × 24 pointer minimum (40 × 40 on touch)', 'the 40 × 40 touch minimum'])[phone ? 1 : 0];
      record(width, 'Tap targets note', note.includes(want) ? null : 'says "' + note + '", not "' + want + '"');
      if (phone) {
        // The drawer keeps Tab inside; Esc, the scrim and Close shut it and give focus back.
        const drawer = () => page.evaluate(() => ({open: document.querySelector('#settings').classList.contains('open'),
          inside: document.querySelector('#settings').contains(document.activeElement),
          focus: document.activeElement?.id, expanded: document.querySelector('#customise').getAttribute('aria-expanded')}));
        const returned = () => page.waitForFunction(() => !document.querySelector('#settings').classList.contains('open') &&
          document.activeElement?.id === 'customise', null, {timeout: STALL_MS / 4}).catch(() => {});
        for (let i = 0; i < 16; i++) await page.keyboard.press('Tab');
        const tabbed = await drawer();
        await page.keyboard.press('Escape');
        await returned();
        const shut = [await drawer()];
        await page.click('#customise');
        await page.mouse.click(10, 400);
        await returned();
        shut.push(await drawer());
        await page.click('#customise');
        await page.click('#settings .drawer-close');
        await returned();
        shut.push(await drawer());
        record(width, 'Customise drawer: Tab stays inside; Esc, scrim and Close return focus',
          !tabbed.open || !tabbed.inside ? 'Tab left the drawer' :
          shut.every(s => !s.open && s.focus === 'customise' && s.expanded === 'false') ? null : JSON.stringify(shut));
        continue;
      }

      // A choice is kept across a reload, as every other setting is.
      // Keys: from the chosen palette, ArrowRight twice chooses the third, End the last, Home the
      // first; then a click chooses the third again.
      const pick = own.options[2];
      const keys = [];
      await page.focus('[data-set="accent"] [aria-checked="true"]');
      for (const key of ['ArrowRight', 'ArrowRight', 'End', 'Home', 'ArrowLeft']) {
        await page.keyboard.press(key);
        // The row shows what the app has in effect: wait for its answer.
        await page.waitForFunction(() => document.activeElement?.getAttribute('aria-checked') === 'true',
          null, {timeout: STALL_MS}).catch(() => {});
        keys.push(await page.evaluate(() => {
          const a = document.activeElement;
          return a.getAttribute('aria-checked') === 'true' && a.tabIndex === 0 ? a.dataset.value : 'off:' + a.dataset.value;
        }));
      }
      const ids = own.options.map(o => o.id);
      const order = [ids[1], ids[2], ids.at(-1), ids[0], ids.at(-1)];
      record(width, 'Palette row keys (arrows, Home, End, wrap)',
        keys.join() === order.join() ? null : 'went ' + keys.join(' ') + ', not ' + order.join(' '));
      await page.click('[data-set="accent"] [data-value="' + pick.id + '"]');
      await page.waitForFunction(id => new URL(location.href).searchParams.get('palette') === id, pick.id);
      await page.reload({waitUntil: 'domcontentloaded'});
      await listed(page);
      const kept = await menu(page);
      record(width, 'Accent kept across a reload',
        kept.options.find(o => o.pressed)?.id === pick.id ? null : 'chose ' + pick.id + ', reloaded to ' +
          (kept.options.find(o => o.pressed)?.id ?? 'none'));

      // Flutter's own libraries have no style presets of ours, and one style is no choice: no Style menu.
      const reference = Object.keys(lookData[first]?.styles ?? {}).length < 2;
      const styleHidden = await page.locator('.sgroup:has([data-set="preset"])').isHidden();
      if (reference || styleHidden) {
        record(width, 'Style row only for a look with presets', reference && styleHidden ? null
          : reference ? 'shows a Style row with nothing to choose' : 'hides the Style row');
      } else {
      const style = page.locator('[data-set="preset"] [role="radio"]').nth(1);
      const preset = await style.getAttribute('data-value');
      await style.click();
      await page.waitForFunction(id => document.querySelector('[data-set="preset"] [aria-checked="true"]')?.dataset.value === id, preset);
      await page.reload({waitUntil: 'domcontentloaded'});
      await listed(page);
      const saved = new URL(page.url()).searchParams;
      const activeStyle = await page.locator('[data-set="preset"] [aria-checked="true"]').getAttribute('data-value');
      record(width, 'Style and palette kept together across a reload',
        saved.get('preset') === preset && activeStyle === preset && saved.get('palette') === pick.id &&
        saved.has('brightness') && (await menu(page)).options.find(o => o.pressed)?.id === pick.id
          ? null : 'the reloaded address and active controls disagree');
      }

      // Another look opens in its own palettes: the old list goes at once, the new one comes with it.
      await page.selectOption('#look', second);
      const between = await menu(page);
      const dropped = !new URL(page.url()).searchParams.has('palette');
      record(width, 'Accent emptied while another look loads',
        between.hidden && between.options.length === 0 && dropped ? null
          : 'still lists ' + between.options.map(o => o.id).join(', ') + (dropped ? '' : ', and the address keeps accent'));
      await listed(page);
      const next = await menu(page);
      record(width, 'Accent rebuilt for another look',
        next.options.length === 6 && next.options[0].pressed ? null
          : 'lists ' + next.options.map(o => o.id + (o.pressed ? '*' : '')).join(', '));
    } catch (error) {
      record(width, '(page)', 'the check broke: ' + error.message.split('\n')[0]);
    } finally {
      await context.close();
    }
  }
  return results;
}

// The reader-only rule on three small pages: a region's "Show menu" covered by the region's own two
// controls is reader only; covered by a bar reaching past its box, or without ui_core's identifier,
// it fails as any covered control does.
async function checkReaderRule(browser) {
  const node = (attributes, [x, y, w, h]) => `<flt-semantics ${attributes} style="position: absolute; ` +
    `display: block; left: ${x}px; top: ${y}px; width: ${w}px; height: ${h}px"></flt-semantics>`;
  const identifier = ' flt-semantics-identifier="RawContextMenu.showMenu"';
  const menu = id => node(`role="button" flt-tappable aria-label="Show menu"${id ? identifier : ''}`,
    [20, 100, 300, 60]);
  const row = node('role="button" flt-tappable aria-label="Open the task"', [20, 100, 250, 60]) +
    node('role="button" flt-tappable aria-label="Task actions"', [270, 100, 50, 60]);
  const bar = node('role="button" flt-tappable aria-label="Bar"', [0, 90, 400, 80]);
  const cases = [
    ['under its own region\'s controls', menu(true) + row, true],
    ['under a bar reaching past its box', menu(true) + bar, false],
    ['without the identifier', menu(false) + row, false],
  ];
  const page = await browser.newPage({viewport: {width: 400, height: 300}});
  const results = [];
  for (const [name, html, readerOnly] of cases) {
    await page.setContent(`<!doctype html><body style="margin: 0">${html}</body>`);
    const c = (await page.evaluate(readTree)).controls.find(v => v.label === 'Show menu');
    const right = c.readerOnly === readerOnly && c.covered === !readerOnly;
    results.push({edition: '(rule)', width: 400, screen: 'reader-only rule', control: '"Show menu" ' + name,
      result: right ? 'passed' : 'failed',
      ...(right ? {} : {detail: `read as readerOnly ${c.readerOnly}, covered ${c.covered}`})});
  }
  await page.close();
  return results;
}

const browser = await chromium.launch({
  ...(args.browser ? {executablePath: args.browser} : {}),
  args: [...(args.browser ? [] : ['--use-angle=swiftshader']), '--enable-unsafe-swiftshader'],
});
const jobs = editions.flatMap(edition => widths.map(width => [edition, width]));
const all = [];
{
  const results = await checkReaderRule(browser);
  const failed = results.filter(r => r.result === 'failed');
  console.log(`Reader-only rule: ${results.length} checks, ${failed.length} failed`);
  for (const f of failed) console.log(`  ${f.control}: ${f.detail}`);
  all.push(...results);
}
if (args.page !== '0') {
  const results = await checkPage(browser);
  const failed = results.filter(r => r.result === 'failed');
  console.log(`Stint page: ${results.length} checks, ${failed.length} failed`);
  for (const f of failed) console.log(`  ${f.width}: ${f.control}: ${f.detail}`);
  all.push(...results);
}
let next = 0;
await Promise.all(Array.from({length: Math.min(Number(args.jobs), jobs.length)}, async () => {
  while (next < jobs.length) {
    const [edition, width] = jobs[next++];
    // A job that breaks (its page crashed) fails alone; the others go on.
    const results = await run(browser, edition, width).catch(error => [{edition, width, screen: '(all)',
      control: '(run)', result: 'failed', detail: 'the run broke: ' + error.message.split('\n')[0]}]);
    const failed = results.filter(r => r.result === 'failed');
    console.log(`${edition} ${width}: ${results.length} controls, ${failed.length} failed`);
    for (const f of failed) console.log(`  ${f.screen}: ${f.control}: ${f.detail}`);
    all.push(...results);
  }
}));
await browser.close();
if (args.out) fs.writeFileSync(args.out, JSON.stringify(all, null, 1));
const failures = all.filter(r => r.result === 'failed');
const again = all.filter(r => r.again);
if (again.length) {
  console.log(`${again.length} pressed again, the frames having stopped when they were first pressed:`);
  for (const r of again) console.log(`  ${r.edition} ${r.width} ${r.screen}: ${r.inner ?? r.control} (${r.again} ms, ${r.result})`);
}
console.log(`${all.length} controls, ${failures.length} failed`);
process.exit(failures.length ? 1 : 0);
