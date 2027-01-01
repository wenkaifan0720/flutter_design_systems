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
// VoiceOver's own next part, into a group, and press; ax: what macOS gives a screen reader of each text field, and given of each other part; cost: what finding the keyboard's place costs; rush: a key and letters at once; away: to another app and back; voice: the reader comes only now; tree: the app's own semantics; wait:
// milliseconds. After a + the app tells macOS where the keyboard goes, which Flutter doesn't; see mac_focus.dart for the ways.
const STEPS = {
  buttons: ['walk 3', 'act', 'key space', 'fast 5', 'next 2', 'walk 1', 'act'],
  toggles: ['walk 3', 'key space', 'act', 'next 1', 'walk 1', 'act'],
  fields: ['walk 4', 'type a', 'walk 3', 'type li', 'key left', 'key escape', 'walk 2', 'key shift+tab', 'tree'],
  menus: ['walk 1', 'key enter', 'key down', 'act', 'wait 800', 'key enter', 'key escape', 'wait 800'],
  alert: ['walk 1', 'key enter', 'wait 2500', 'walk 2', 'act', 'wait 800'],
  sheet: ['walk 1', 'key enter', 'wait 1500', 'act', 'wait 800'],
  palette: ['walk 1', 'key enter', 'wait 1000', 'key down', 'type res', 'key escape', 'wait 800'],
  lists: ['walk 3', 'key down', 'next 1', 'walk 1'],
  tables: ['walk 4', 'act', 'next 1'],
  segments: ['walk 1', 'key right', 'act'],
  toasts: ['walk 2', 'pair enter 700 tab', 'wait 2500'],
  many: ['cost', 'walk 1', 'cost'],
  typed: ['walk 1', 'type plum pie', 'key left', 'key left', 'key option+left', 'key shift+right', 'key shift+right', 'key option+shift+right', 'key command+a', 'key right', 'key back', 'walk 2', 'type plum pie', 'key left', 'key left', 'key option+left', 'key shift+right', 'key shift+right', 'key option+shift+right', 'key command+a', 'key right', 'key back'],
  secret: ['walk 1', 'type plum', 'key left', 'key command+a', 'walk 1', 'key shift+tab', 'away', 'type s', 'key command+z', 'walk 1', 'next 2', 'act'],
  shown: ['walk 1', 'type plum', 'walk 1', 'key space', 'key shift+tab', 'key left', 'type x', 'walk 1', 'key space', 'key shift+tab', 'key right', 'type y', 'key left', 'tree'],
  panel: ['walk 1', 'key space', 'wait 2500', 'walk 3', 'key escape', 'wait 800', 'walk 2'],
  window: ['walk 1', 'key space', 'wait 1500', 'type plum', 'key left', 'key command+a', 'key right', 'key back', 'walk 1', 'type fig', 'key shift+tab', 'wait 20000', 'walk 2'],
  second: ['walk 1', 'key space', 'wait 2500', 'walk 3', 'wait 9000', 'walk 2'],
  ready: ['key left', 'key command+a', 'type s', 'tree'],
  raw: ['walk 1', 'type plum', 'key back', 'key command+a', 'walk 1', 'key shift+tab', 'next 1', 'act', 'tree'],
  beside: ['walk 1', 'type fig', 'walk 1', 'type plum', 'key left', 'key command+a', 'key right', 'walk 2', 'type elm', 'key left', 'key shift+tab', 'key shift+tab', 'key left', 'type s', 'key shift+tab', 'tree'],
  late: ['type s', 'voice', 'wait 12000', 'type t', 'key left', 'walk 1', 'key shift+tab', 'type u', 'tree'],
  cost: [],
  rush: ['walk 1', 'type fig', 'rush tab pl', 'type um', 'rush tab', 'rush tab el', 'type m', 'rush shift+tab', 'rush shift+tab xy', 'tree'],
  stands: ['next 1', 'back 1', 'type fig', 'walk 1', 'type plum', 'key left', 'key shift+tab', 'next 1', 'type s', 'back 1', 'tree'],
  repeat: ['walk 1', 'type fig', 'walk 1', 'type plum', 'walk 2', 'type pear', 'key left', 'key shift+tab', 'key shift+tab', 'type s', 'tree'],
  cleared: ['walk 1', 'type fig', 'walk 2', 'key space', 'walk 1', 'key shift+tab', 'key shift+tab', 'key space', 'walk 1', 'key space', 'walk 1', 'tree'],
  plain: ['walk 1', 'type fig pie', 'key left', 'key shift+left', 'key option+left', 'key command+a', 'key back', 'type pear', 'walk 1', 'type elm', 'key shift+tab', 'walk 2', 'type one', 'key enter', 'type two', 'key up', 'key down', 'walk 1', 'key shift+tab', 'next 1', 'next 1', 'back 1', 'back 1', 'away'],
  plain_secret: ['walk 1', 'type fig pie', 'key left', 'key shift+left', 'key option+left', 'key command+a', 'key back', 'type pear', 'walk 1', 'type elm', 'key shift+tab', 'walk 2', 'type one', 'key enter', 'type two', 'key up', 'key down', 'walk 1', 'key shift+tab', 'next 1', 'next 1', 'back 1', 'back 1', 'away'],
  filled: ['next 2', 'act', 'next 1', 'tree'],
  states: ['walk 1', 'next 1', 'act', 'next 1', 'act', 'next 1', 'act', 'act', 'next 6', 'given', 'tree'],
  values: ['walk 1', 'next 4', 'given', 'tree'],
  mixed_box: ['walk 1', 'next 1', 'act', 'act', 'next 1', 'given', 'tree'],
  mixed_button: ['walk 1', 'next 1', 'act', 'act', 'next 1', 'given', 'tree'],
  code: ['walk 1', 'type 42', 'key left'],
  own: ['next 6', 'walk 3', 'act', 'walk 1', 'type fig', 'next 2', 'act', 'walk 1', 'tree'],
  buttoned: ['next 6', 'walk 3', 'act', 'walk 1', 'type fig', 'next 2', 'act', 'walk 1', 'tree'],
};
const KEYS = { tab: 48, space: 49, enter: 36, escape: 53, left: 123, right: 124, down: 125, up: 126, back: 51, a: 0, z: 6 };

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

// Every element that holds a text one can write, and the one with the keyboard. The value is what any program with the user's leave gets.
const FIELD = ['AXRole', 'AXSubrole', 'AXDescription', 'AXValue', 'AXProtectedContent', 'AXContainsProtectedContent'];
const PART = ['AXRole', 'AXDescription', 'AXTitle', 'AXValue', 'AXValueDescription', 'AXSelected', 'AXExpanded', 'AXEnabled'];
const fieldsOf = (pid, what = FIELD, roles = ['AXText']) => script(`on told(one_)
  tell application "System Events"
    set line_ to ""
    repeat with what_ in {${what.map((one) => `"${one}"`).join(', ')}}
      try
        set is_ to value of attribute what_ of one_
        if is_ is not missing value then set line_ to line_ & what_ & " " & (is_ as text) & ", "
      end try
    end repeat
  end tell
  return line_ & linefeed
end told
on walk(one_, deep_)
  set all_ to ""
  tell application "System Events"
    try
      set role_ to role of one_
      if ${roles.map((role) => `role_ starts with "${role}"`).join(' or ')} then set all_ to all_ & my told(one_)
    end try
    if deep_ < 12 then
      try
        repeat with part_ in (UI elements of one_)
          set all_ to all_ & my walk(contents of part_, deep_ + 1)
        end repeat
      end try
    end if
  end tell
  return all_
end walk
tell application "System Events" to set app_ to (first process whose unix id is ${pid})
set all_ to my walk(app_, 0)
try
  tell application "System Events" to set on_ to value of attribute "AXFocusedUIElement" of app_
  set all_ to all_ & "with the keys: " & my told(on_)
on error fault_
  set all_ to all_ & "with the keys: " & fault_
end try
return all_`).catch((fault) => `NOT ANSWERED ${fault.message.split('\n').slice(-3).join(' ')}`);

const picture = (to) => run('/usr/sbin/screencapture', ['-x', '-t', 'jpg', to], { timeout: 15000 }).catch((e) => console.log('no picture:', e.message));

async function page(app, name, folder) {
  // The reader comes only later.
  if (STEPS[name.split('+')[0]].includes('voice')) {
    asking.kill();
    await voiceOver.stop();
    await pause(3000);
  }
  const out = fs.createWriteStream(path.join(folder, `said_${name}.txt`));
  const say = (line = '') => out.write(line + '\n');
  const ask = path.join(folder, `ask_${name}.txt`);
  const answer = path.join(folder, 'own.txt');
  const before = heard.length;
  const program = spawn(app, [], { env: { ...process.env, READER_PAGE: name.split('+')[0], READER_ASK: ask, ...(name.includes('+') && { READER_FOLLOW: name.split('+')[1] }) }, stdio: 'ignore' });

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
    for (const until = Date.now() + (name === 'cost' ? 100000 : 40000); !/READY|END/.test(log()) && Date.now() < until; ) await pause(200);
    await events(`set frontmost of (first process whose unix id is ${program.pid}) to true`);
    say('> opens');
    await listened(before, 2500, 9000);
    say(`in front: ${await events('get name of first process whose frontmost is true')}`);
    const [x, y, , high] = (await events(`get {position, size} of window 1 of (first process whose unix id is ${program.pid})`)).split(',').map(Number);
    await picture(path.join(folder, `${name}_1.jpg`));
    for (const step of STEPS[name.split('+')[0]]) {
      const verb = step.split(' ')[0];
      const what = step.slice(verb.length + 1);
      if (verb === 'tree') {
        say(`\n----- the app's own\n${await own()}`);
        continue;
      }
      if (verb === 'ax') {
        say(`\n  ${(await fieldsOf(program.pid)).replaceAll('\n', '\n  ')}`);
        continue;
      }
      if (verb === 'given') {
        say(`\n  ${(await fieldsOf(program.pid, PART, ['AXButton', 'AXCheckBox', 'AXStaticText'])).replaceAll('\n', '\n  ')}`);
        continue;
      }
      const times = ['walk', 'next', 'back'].includes(verb) ? Number(what) : 1;
      for (let turn = 1; turn <= times; turn++) {
        say(`\n> ${verb === 'walk' ? `Tab ${turn}` : verb === 'next' || verb === 'back' ? `${verb} ${turn}` : step}`);
        const from = heard.length;
        const sound = sounds.length;
        if (verb === 'walk') await events(`key code ${KEYS.tab}`);
        else if (verb === 'next') await events('key code 124 using {control down, option down}');
        else if (verb === 'back') await events('key code 123 using {control down, option down}');
        else if (verb === 'in') await events('key code 125 using {control down, option down, shift down}');
        else if (verb === 'act') await events('key code 49 using {control down, option down}');
        else if (verb === 'fast') await script(`tell application "System Events"\nrepeat ${what} times\nkey code ${KEYS.tab}\ndelay 0.07\nend repeat\nend tell`);
        else if (verb === 'pair') {
          const [one, ms, two] = what.split(' ');
          await script(`tell application "System Events"\nkey code ${KEYS[one]}\ndelay ${ms / 1000}\nkey code ${KEYS[two]}\nend tell`);
        } else if (verb === 'cost') say(`  ${await own('cost now')}`);
        else if (verb === 'key') {
          const held = what.split('+'), key = held.pop();
          await events(`key code ${KEYS[key]}${held.length ? ` using {${held.map((one) => `${one} down`).join(', ')}}` : ''}`);
        }
        else if (verb === 'type') for (const letter of what) await events(`keystroke "${letter}"`), await pause(350);
        else if (verb === 'wait') await pause(Number(what));
        else if (verb === 'rush') {
          // A key, and letters as fast as a program types them.
          const [keys, letters = ''] = what.split(' ');
          const held = keys.split('+'), key = held.pop();
          await script(`tell application "System Events"\nkey code ${KEYS[key]}${held.length ? ` using {${held.map((one) => `${one} down`).join(', ')}}` : ''}\n${[...letters].map((one) => `keystroke "${one}"`).join('\n')}\nend tell`);
        } else if (verb === 'voice') {
          await voiceOver.start({ capture: false, restoreUserScreenReader: false });
          listen();
        } else if (verb === 'away') {
          await events('set frontmost of process "Finder" to true');
          await pause(1500);
          await events(`set frontmost of (first process whose unix id is ${program.pid}) to true`);
        }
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