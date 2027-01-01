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

// The steps of each page, as on Windows. key: one; type: letters; click: the mouse on the named part; do: the reader's own press;
// walk: Tab so many times; next: VoiceOver's own next part; tree: the app's own semantics; wait: milliseconds.
const STEPS = {
  buttons: ['tree', 'walk 12', 'do Save draft', 'do Grid', 'click Save options', 'tree', 'key down', 'key enter'],
  toggles: ['tree', 'walk 8', 'do Reminders', 'do Email receipt', 'do All alerts', 'do Courier'],
  segments: ['tree', 'walk 6', 'do Month', 'do Activity', 'do Search', 'click Month', 'key left'],
  menus: ['tree', 'walk 1', 'key enter', 'tree', 'key down', 'key down', 'key enter', 'click Photo options', 'do Dates', 'key down', 'key down', 'key down', 'key down', 'key escape'],
  menubar: ['tree', 'click Edit', 'tree', 'key down', 'key down', 'key enter', 'key escape'],
  fields: ['tree', 'walk 10', 'click Draft title', 'type Ab', 'click Sample password', 'type xyz', 'click Search titles', 'type tra', 'click Copies', 'key up', 'click Project name', 'type a', 'tree', 'click Destination', 'type l', 'tree', 'key down', 'key enter', 'click Paper size', 'key down', 'key enter'],
  lists: ['tree', 'walk 10', 'do Post', 'do Trips', 'do Files', 'click Files', 'key right', 'key down'],
  messages: ['tree', 'do Edit', 'tree', 'do Ada', 'click Ben'],
  tables: ['tree', 'walk 8', 'do Units', 'do Item', 'click Pens', 'key down', 'do A-105'],
  sheet: ['tree', 'walk 1', 'key enter', 'wait 900', 'tree', 'walk 2', 'key escape', 'wait 700'],
  panels: ['tree', 'click Sharing details', 'wait 500', 'tree', 'key escape', 'wait 400', 'click File actions', 'wait 500', 'tree', 'key escape', 'wait 400', 'click File details', 'wait 500'],
  alert: ['tree', 'walk 1', 'key enter', 'wait 900', 'tree', 'walk 3', 'key escape', 'wait 700'],
  toasts: ['tree', 'do Save draft', 'wait 500', 'tree', 'wait 5500', 'do Go offline', 'wait 500', 'tree'],
  sliders: ['tree', 'walk 5', 'click Volume', 'key right', 'key right'],
  palette: ['tree', 'walk 1', 'key enter', 'wait 600', 'tree', 'key down', 'key down', 'key up', 'type res', 'key enter', 'wait 500'],
  off: ['tree', 'walk 6', 'do Guests', 'key right', 'key up', 'next 12'],
  sidebar: ['tree', 'walk 3', 'do Sent', 'click Drafts', 'key up'],
};
const KEYS = { tab: 48, enter: 36, escape: 53, left: 123, right: 124, down: 125, up: 126 };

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
  const program = spawn(app, [], { env: { ...process.env, READER_PAGE: name, READER_ASK: ask }, stdio: 'ignore' });

  // The app answers in a file: its semantics, where a part is, or that it was pressed.
  async function own(question) {
    fs.rmSync(answer, { force: true });
    fs.writeFileSync(ask + '.new', question ? `${answer}\n${question}` : answer);
    fs.renameSync(ask + '.new', ask);
    for (const until = Date.now() + 5000; fs.existsSync(ask) && Date.now() < until; ) await pause(30);
    return fs.existsSync(answer) ? fs.readFileSync(answer, 'utf8') : 'NO ANSWER';
  }

  // What is said from now on, until it is quiet for a while.
  async function listened(from, quiet = 1300, most = 7000) {
    const start = Date.now();
    await pause(quiet);
    while (Date.now() - start < most && heard.length && Date.now() - heard.at(-1).at < quiet) await pause(60);
    for (const one of heard.slice(from)) say(`  ${String(one.at - start).padStart(5)}  ${one.words.replaceAll(/[\r\n]+/g, ' / ')}`);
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
        if (verb === 'walk') await events(`key code ${KEYS.tab}`);
        else if (verb === 'next') await events('key code 124 using {control down, option down}');
        else if (verb === 'key') await events(`key code ${KEYS[what]}`);
        else if (verb === 'type') for (const letter of what) await events(`keystroke "${letter}"`), await pause(350);
        else if (verb === 'wait') await pause(Number(what));
        else if (verb === 'do') say(`  ${(await own(`press ${what}`)).trim()}`);
        else {
          const [left, top, view] = (await own(`where ${what}`)).split(' ').map(Number);
          if (Number.isNaN(left)) say('  NOT FOUND');
          else await mouse(Math.round(x + left), Math.round(y + high - view + top));
        }
        await listened(from);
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
if (!app) {
  // Only whether it can be steered here.
  await pause(3000);
  await events('key code 124 using {control down, option down}');
  await pause(3000);
  console.log(heard.map((one) => one.words).join('\n') || 'NOTHING HEARD');
  asking.kill();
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
