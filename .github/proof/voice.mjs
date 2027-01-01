// What VoiceOver says of an app, page by page. Only for GitHub's Mac: it takes the keyboard, the mouse and the sound.
//
//   node voice.mjs <the app's program> <folder for the texts> page,page
//   node voice.mjs                       whether VoiceOver starts and can be steered
import { execFile, spawn } from 'node:child_process';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { promisify } from 'node:util';

if (!process.env.GITHUB_ACTIONS) throw new Error("Only on GitHub's machine");
const { voiceOver } = createRequire(import.meta.url)('@guidepup/guidepup');
const run = promisify(execFile);
const pause = (ms) => new Promise((done) => setTimeout(done, ms));

// The steps of each page. key: one; type: letters; click: the mouse on the named part; do: pressed through the app's semantics; walk: Tab so
// many times, each heard to its end; fast: as many one right after the other; pair: a key, so many milliseconds, a key; next, in, act:
// VoiceOver's own next part, into a group, and press; tell: two announcements of the app, so many milliseconds apart; tree: the app's own
// semantics; wait: milliseconds. With a + the app itself says what the keyboard goes to, which Flutter doesn't tell a Mac: an experiment of
// this page alone.
const LONG = 'It stays in Recently Deleted for thirty days, where you can bring it back whenever you like, from this Mac or from another one';
const STEPS = {
  'buttons+told': [`tell 0|${LONG}`, 'wait 6000', `tell 400|${LONG}|Zoom in`, 'wait 6000', `tell 4000|${LONG}|Zoom in`, 'wait 6000', 'tell 0|Zoom in', 'wait 3000'],
  'buttons+': ['walk 2', 'fast 5', 'wait 1500', 'next 3', 'walk 1', 'act', 'tree', 'next 2'],
  'toggles+': ['next 2', 'act', 'walk 2', 'next 1', 'key tab', 'key space', 'tree'],
  'fields+': ['next 2', 'walk 2', 'next 1', 'walk 1', 'fast 3'],
  'lists+': ['next 3', 'walk 3', 'next 2', 'key down'],
  'tables+': ['walk 4', 'next 2'],
  'segments+': ['walk 1', 'key right', 'in', 'next 1'],
  'alert+': ['walk 1', 'key enter', 'wait 3000', 'walk 2', 'key escape', 'wait 2000', 'pair enter 900 tab', 'wait 3000', 'in', 'next 3'],
  'sheet+': ['walk 1', 'key enter', 'wait 1500', 'in', 'next 3', 'key escape', 'wait 1500'],
  'palette+': ['walk 1', 'key enter', 'wait 1000', 'key down', 'type res', 'key escape', 'wait 1500'],
  'menus+': ['walk 1', 'key enter', 'in', 'next 2', 'key escape', 'wait 1000', 'pair enter 250 down', 'wait 1500'],
  'toasts+': ['walk 1', 'key enter', 'wait 6500', 'pair enter 700 tab', 'wait 3000'],
};
const KEYS = { tab: 48, space: 49, enter: 36, escape: 53, left: 123, right: 124, down: 125, up: 126 };

const script = (text) => run('/usr/bin/osascript', ['-e', text], { timeout: 15000 }).then((o) => o.stdout.trim());
const events = (text) => script(`tell application "System Events" to ${text}`);

// VoiceOver tells its last words alone, so they are asked for all the time, and each that differs from the one before is kept.
const heard = [];
let rest = '';
let asking;
function listen() {
  asking = spawn('/usr/bin/osascript', ['-e', `set last_ to ""
repeat
  try
    with timeout of 2 seconds
      tell application "VoiceOver" to set now_ to content of last phrase
    end timeout
    considering case
      if now_ is not last_ then
        log "[[" & now_ & "]]"
        set last_ to now_
      end if
    end considering
  end try
  delay 0.03
end repeat`]);
  asking.stderr.setEncoding('utf8');
  asking.stderr.on('data', (words) => {
    rest += words;
    for (let end; (end = rest.indexOf(']]')) >= 0; rest = rest.slice(end + 2)) {
      heard.push({ at: Date.now(), words: rest.slice(rest.indexOf('[[') + 2, end).trim() });
    }
  });
}

// Whether anything sounds: the system keeps itself awake for as long as it does. It shows whether words were cut off.
const sounds = [];
let sounding = false;
let watching = true;
async function hear() {
  while (watching) {
    const { stdout } = await run('/usr/bin/pmset', ['-g', 'assertions']).catch(() => ({ stdout: '' }));
    const now = /audio/i.test(stdout);
    if (now !== sounding) sounds.push({ at: Date.now(), words: now ? '(( sound' : '(( still' });
    sounding = now;
    await pause(40);
  }
}

async function mouse(x, y) {
  await run('/usr/bin/osascript', ['-l', 'JavaScript', '-e', `ObjC.import('CoreGraphics');
const to = { x: ${x}, y: ${y} };
for (const kind of [$.kCGEventMouseMoved, $.kCGEventLeftMouseDown, $.kCGEventLeftMouseUp]) {
  $.CGEventPost($.kCGHIDEventTap, $.CGEventCreateMouseEvent($(), kind, to, $.kCGMouseButtonLeft));
  delay(.06);
}`], { timeout: 15000 });
}

const picture = (to) => run('/usr/sbin/screencapture', ['-x', '-t', 'jpg', to], { timeout: 15000 }).catch((e) => console.log('no picture:', e.message));

async function page(app, name, folder) {
  const out = fs.createWriteStream(path.join(folder, `said_${name}.txt`));
  const say = (line = '') => out.write(line + '\n');
  const ask = path.join(folder, `ask_${name}.txt`);
  const answer = path.join(folder, 'own.txt');
  const before = heard.length;
  const program = spawn(app, [], { env: { ...process.env, READER_PAGE: name.split('+')[0], READER_ASK: ask, ...(name.includes('+') && { READER_FOLLOW: '1' }) }, stdio: 'ignore' });

  // The app answers in a file: its semantics, where a part is, or that it was pressed.
  async function own(question) {
    fs.rmSync(answer, { force: true });
    fs.writeFileSync(ask + '.new', question ? `${answer}\n${question}` : answer);
    fs.renameSync(ask + '.new', ask);
    for (const until = Date.now() + 5000; fs.existsSync(ask) && Date.now() < until; ) await pause(30);
    return fs.existsSync(answer) ? fs.readFileSync(answer, 'utf8') : 'NO ANSWER';
  }

  // What is said from now on, until it is quiet for a while.
  async function listened(from, quiet = 1300, most = 7000, sound = 0) {
    const start = Date.now();
    await pause(quiet);
    while (Date.now() - start < most && heard.length && Date.now() - heard.at(-1).at < quiet) await pause(60);
    for (const one of [...heard.slice(from), ...sounds.slice(sound)].sort((a, b) => a.at - b.at)) say(`  ${String(one.at - start).padStart(5)}  ${one.words.replaceAll(/[\r\n]+/g, ' / ')}`);
  }

  try {
    const log = () => (fs.existsSync(ask + '.log') ? fs.readFileSync(ask + '.log', 'utf8') : '');
    for (const until = Date.now() + 40000; !log().includes('READY') && Date.now() < until; ) await pause(200);
    await events(`set frontmost of (first process whose unix id is ${program.pid}) to true`);
    say('> opens');
    await listened(before, 2500, 9000);
    say(`in front: ${await events('get name of first process whose frontmost is true')}`);
    const [x, y, , high] = (await events(`get {position, size} of window 1 of (first process whose unix id is ${program.pid})`)).split(',').map(Number);
    await picture(path.join(folder, `${name}_1.jpg`));
    for (const step of STEPS[name]) {
      const verb = step.split(' ')[0];
      const what = step.slice(verb.length + 1);
      if (verb === 'tree') {
        say(`\n----- the app's own\n${await own()}`);
        continue;
      }
      const times = verb === 'walk' || verb === 'next' ? Number(what) : 1;
      for (let turn = 1; turn <= times; turn++) {
        say(`\n> ${verb === 'walk' ? `Tab ${turn}` : verb === 'next' ? `next ${turn}` : step}`);
        const from = heard.length;
        const sound = sounds.length;
        if (verb === 'walk') await events(`key code ${KEYS.tab}`);
        else if (verb === 'next') await events('key code 124 using {control down, option down}');
        else if (verb === 'in') await events('key code 125 using {control down, option down, shift down}');
        else if (verb === 'act') await events('key code 49 using {control down, option down}');
        else if (verb === 'fast') await script(`tell application "System Events"\nrepeat ${what} times\nkey code ${KEYS.tab}\ndelay 0.07\nend repeat\nend tell`);
        else if (verb === 'pair') {
          const [one, ms, two] = what.split(' ');
          await script(`tell application "System Events"\nkey code ${KEYS[one]}\ndelay ${ms / 1000}\nkey code ${KEYS[two]}\nend tell`);
        } else if (verb === 'tell') await own(step);
        else if (verb === 'key') await events(`key code ${KEYS[what]}`);
        else if (verb === 'type') for (const letter of what) await events(`keystroke "${letter}"`), await pause(350);
        else if (verb === 'wait') await pause(Number(what));
        else if (verb === 'do') say(`  ${(await own(`press ${what}`)).trim()}`);
        else {
          const [left, top, view] = (await own(`where ${what}`)).split(' ').map(Number);
          if (Number.isNaN(left)) say('  NOT FOUND');
          else await mouse(Math.round(x + left), Math.round(y + high - view + top));
        }
        await listened(from, 1300, 7000, sound);
      }
    }
    await picture(path.join(folder, `${name}_2.jpg`));
    say(`\n----- log\n${log()}`);
  } catch (fault) {
    say(`FAULT ${fault.stack}`);
    await picture(path.join(folder, `${name}_fault.jpg`));
  } finally {
    program.kill('SIGKILL');
    out.end();
    await pause(600);
  }
}

const [app, folder, names] = process.argv.slice(2);
await voiceOver.start({ capture: false, restoreUserScreenReader: false });
listen();
hear();
if (!app) {
  // Only whether it can be steered here.
  await pause(3000);
  await events('key code 124 using {control down, option down}');
  await pause(3000);
  console.log(heard.map((one) => one.words).join('\n') || 'NOTHING HEARD');
  asking.kill();
  watching = false;
  console.log('sound:', sounds.length, (await run('/usr/bin/pmset', ['-g', 'assertions'])).stdout);
  await voiceOver.stop();
  process.exit(heard.length ? 0 : 1);
}
fs.mkdirSync(folder, { recursive: true });
try {
  let pages = 0;
  for (const name of names.split(',')) {
    const clock = Date.now();
    const before = heard.length;
    await page(path.resolve(app), name, path.resolve(folder));
    console.log(name, heard.length - before, 'phrases,', Math.round((Date.now() - clock) / 1000), 's');
    if (++pages === 2 && heard.length === 0) throw new Error('VoiceOver said nothing on two pages');
  }
} finally {
  asking.kill();
  await voiceOver.stop();
}
process.exit(0);
