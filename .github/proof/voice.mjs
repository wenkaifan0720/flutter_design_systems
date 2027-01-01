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
// VoiceOver's own next part, into a group, and press; to, tabto: as many of its own steps, or Tabs, as it takes to a part; ax: what macOS gives a screen reader of each text field, and given of each other part; cost: what finding the keyboard's place costs; rush: a key and letters at once; away: to another app and back; voice: the reader comes only now; tree: the app's own semantics; wait:
// milliseconds. After a + the app tells macOS where the keyboard goes, which Flutter doesn't; see mac_focus.dart for the ways.
const STEPS = {
  buttons: ['walk 3', 'act', 'key space', 'fast 5', 'next 2', 'walk 1', 'act'],
  toggles: ['walk 3', 'key space', 'act', 'next 1', 'walk 1', 'act'],
  fields: ['walk 4', 'type a', 'walk 3', 'type li', 'key left', 'key escape', 'walk 2', 'key shift+tab', 'tree'],
  menus: ['walk 1', 'key enter', 'keys', 'key down', 'keys', 'act', 'wait 800', 'keys', 'key enter', 'key escape', 'wait 800'],
  alert: ['walk 1', 'key enter', 'wait 2500', 'keys', 'walk 2', 'keys', 'act', 'wait 800', 'keys'],
  sheet: ['walk 1', 'key enter', 'wait 1500', 'keys', 'act', 'wait 800', 'keys'],
  palette: ['walk 1', 'key enter', 'wait 1000', 'key down', 'type res', 'key escape', 'wait 800'],
  lists: ['walk 3', 'key down', 'next 1', 'walk 1'],
  tables: ['walk 4', 'act', 'next 1'],
  segments: ['walk 1', 'key right', 'act'],
  toasts: ['walk 2', 'pair enter 700 tab', 'wait 2500'],
  many: ['cost', 'walk 1', 'cost'],
  typed: ['walk 1', 'type plum pie', 'key left', 'key left', 'key option+left', 'key shift+right', 'key shift+right', 'key option+shift+right', 'key command+a', 'key right', 'key back', 'walk 2', 'type plum pie', 'key left', 'key left', 'key option+left', 'key shift+right', 'key shift+right', 'key option+shift+right', 'key command+a', 'key right', 'key back'],
  secret: ['walk 1', 'type plum', 'key left', 'key command+a', 'walk 1', 'key shift+tab', 'away', 'type s', 'key command+z', 'walk 1', 'next 2', 'act'],
  shown: ['walk 1', 'type plum', 'walk 1', 'key space', 'key shift+tab', 'key left', 'type x', 'walk 1', 'key space', 'key shift+tab', 'key right', 'type y', 'key left', 'tree'],
  panel: ['walk 1', 'keys', 'key space', 'wait 2500', 'keys', 'walk 3', 'keys', 'key escape', 'wait 800', 'keys', 'walk 2', 'keys'],
  window: ['walk 1', 'key space', 'wait 1500', 'keys', 'type plum', 'walk 1', 'keys', 'type fig', 'wait 26000', 'keys', 'walk 2', 'keys'],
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
  // The keyboard goes into the menu bar and comes back.
  plain_menu: ['walk 2', 'type elm', 'keys', 'key control+option+m', 'keys', 'key right', 'keys', 'key down', 'keys', 'key down', 'keys', 'key escape', 'key escape', 'wait 800', 'keys', 'type s', 'key control+f2', 'keys', 'key right', 'key down', 'keys', 'key escape', 'key escape', 'wait 800', 'keys', 'walk 1', 'keys', 'away'],
  // Into the password and out of it, twice, with the keyboard; then VoiceOver goes through all of it by itself.
  plain_secret: ['walk 1', 'type fig', 'walk 1', 'type elm', 'walk 3', 'type plum', 'key left', 'key shift+tab', 'key shift+tab', 'key shift+tab', 'key shift+tab', 'walk 4', 'type s', 'key back', 'key command+a', 'key shift+tab', 'key shift+tab', 'key shift+tab', 'type s', 'key shift+tab', 'next 4', 'back 2', 'away'],
  filled: ['next 2', 'act', 'next 1', 'tree'],
  states: ['walk 1', 'next 1', 'act', 'next 1', 'act', 'next 1', 'act', 'act', 'next 6', 'given', 'tree'],
  values: ['walk 1', 'next 4', 'given', 'tree'],
  worth: ['walk 2', 'keys', 'key right', 'keys', 'walk 1', 'keys', 'key right', 'keys', 'walk 1', 'keys', 'given', 'tree'],
  systembar: ['walk 1', 'keys', 'type fig', 'key control+option+m', 'keys', 'key right', 'key down', 'keys', 'key escape', 'key escape', 'wait 800', 'keys', 'type s', 'walk 1', 'keys', 'tree'],
  mixed_box: ['walk 1', 'next 1', 'act', 'act', 'next 1', 'given', 'tree'],
  mixed_button: ['walk 1', 'next 1', 'act', 'act', 'next 1', 'given', 'tree'],
  code: ['walk 1', 'type 42', 'key left'],
  own: ['next 6', 'walk 3', 'act', 'walk 1', 'type fig', 'next 2', 'act', 'walk 1', 'tree'],
  buttoned: ['next 6', 'walk 3', 'act', 'walk 1', 'type fig', 'next 2', 'act', 'walk 1', 'tree'],
};
// What opens over the page, by VoiceOver's own press and then by Return: what is said, where the keyboard is, where VoiceOver goes from there, and
// what Escape gives back.
// The unfolding button has the name of what it opens, also while it is closed.
const OPENS = ['to Open|Delivery.note', 'keys', 'act', 'wait 2000', 'keys', 'next 1', 'tree', 'key escape', 'wait 1200', 'keys', 'tabto Open|Delivery.note', 'key enter', 'wait 2000', 'keys', 'next 1', 'tree', 'key escape', 'wait 1200', 'keys'];
for (const what of ['sheet', 'answered', 'popover', 'unfold', 'choice', 'alert']) for (const size of ['desktop', 'mobile']) STEPS[`opens_${what}_${size}`] = OPENS;
// What has to be heard of a page, in this order.
const WORDS = {
  worth: [/City.*Berlin|Berlin.*City/, /Volume.*40|40.*Volume/, /4[1-9]|50/, /Today.*3 questions/, /Title.*fig|fig.*Title/],
};
const KEYS = { f2: 120, m: 46, tab: 48, space: 49, enter: 36, escape: 53, left: 123, right: 124, down: 125, up: 126, back: 51, a: 0, z: 6 };

const script = (text, limit = 15000) => run('/usr/bin/osascript', ['-e', text], { timeout: limit }).then((o) => o.stdout.trim());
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
const fieldsOf = (pid, what = FIELD, roles = ['AXText'], from = 'app_', limit = 15000) => script(`on told(one_)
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
tell application "System Events" to set from_ to ${from}
set all_ to my walk(from_, 0)
try
  tell application "System Events" to set on_ to value of attribute "AXFocusedUIElement" of app_
  set all_ to all_ & "with the keys: " & my told(on_)
on error fault_
  set all_ to all_ & "with the keys: " & fault_
end try
return all_`, limit).catch((fault) => `NOT ANSWERED ${fault.message.split('\n').slice(-3).join(' ')}`);

// What the app says has the keyboard, to any program that asks.
const keysOf = (pid) => script(`tell application "System Events"
  set line_ to ""
  try
    set on_ to value of attribute "AXFocusedUIElement" of (first process whose unix id is ${pid})
    repeat with what_ in {"AXRole", "AXSubrole", "AXDescription", "AXTitle", "AXValue"}
      try
        set is_ to value of attribute what_ of on_
        if is_ is not missing value then set line_ to line_ & what_ & " " & (is_ as text) & ", "
      end try
    end repeat
  on error fault_
    set line_ to "NOWHERE " & fault_
  end try
  return line_
end tell`).catch((fault) => `NOT ANSWERED ${fault.message.split('\n').slice(-3).join(' ')}`);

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
    for (const until = Date.now() + 20000; (await events(`count of windows of (first process whose unix id is ${program.pid})`).catch(() => '0')) === '0' && Date.now() < until; ) await pause(300);
    const [x, y, , high] = (await events(`get {position, size} of window 1 of (first process whose unix id is ${program.pid})`)).split(',').map(Number);
    await picture(path.join(folder, `${name}_1.jpg`));
    let last = '';
    for (const step of STEPS[name.split('+')[0]]) {
      const verb = step.split(' ')[0];
      const what = step.slice(verb.length + 1);
      if (verb === 'tree') {
        say(`\n----- the app's own\n${await own()}`);
        continue;
      }
      if (verb === 'keys') {
        const keys = await keysOf(program.pid);
        say(`  with the keys: ${keys}`);
        if (!keys.startsWith('AXRole')) faults.push(`${name}: the app says that the keyboard is nowhere, after "${last}"`);
        continue;
      }
      last = step;
      if (verb === 'to' || verb === 'tabto') {
        // VoiceOver's own next part, or Tab, until it is on [what].
        const wanted = new RegExp(what);
        for (let turn = 0; turn < 8; turn++) {
          const from = heard.length;
          if (verb === 'tabto' && wanted.test(await keysOf(program.pid))) break;
          say(`\n> ${verb} ${what}, ${turn + 1}`);
          await events(verb === 'to' ? 'key code 124 using {control down, option down}' : `key code ${KEYS.tab}`);
          await listened(from);
          if (verb === 'to' && heard.slice(from).some((one) => wanted.test(one.words))) break;
        }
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
          say(`  with the keys, while another app is in front: ${await keysOf(program.pid)}`);
          await events(`set frontmost of (first process whose unix id is ${program.pid}) to true`);
          await pause(1500);
          say(`  with the keys, back in front: ${await keysOf(program.pid)}`);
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
    let at = before;
    for (const words of WORDS[name] ?? []) {
      const found = heard.findIndex((one, i) => i >= at && words.test(one.words));
      if (found < 0) faults.push(`${name}: ${words} was not heard`), say(`FAULT ${words} was not heard`);
      else at = found + 1;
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

// What the system says itself, asked by another program; whether the program is there; and the setting behind it.
const runs = async () => {
  const says = await run('/usr/bin/osascript', ['-l', 'JavaScript', '-e', "ObjC.import('AppKit'); $.NSWorkspace.sharedWorkspace.isVoiceOverEnabled"], { timeout: 15000 }).then((o) => o.stdout.trim(), () => 'NOT ANSWERED');
  const there = await run('/usr/bin/pgrep', ['-x', 'VoiceOver']).then(() => 'is there', () => 'is not there');
  const setting = await run('/usr/bin/defaults', ['read', 'com.apple.universalaccess', 'voiceOverOnOffKey']).then((o) => o.stdout.trim(), () => 'none');
  return `${says}, the program ${there}, the setting ${setting}`;
};
// Guidepup quits the program and leaves the setting on; the user's own switch takes it back.
const switchedOff = () => run('/usr/bin/defaults', ['write', 'com.apple.universalaccess', 'voiceOverOnOffKey', '-bool', 'false']).then(() => 'set to off', (fault) => `NOT SET ${fault.message}`);

// A scene with an app of its own: what it did, was given and was heard, in a file. Each field's text for AppKit is laid beside the app's own, and
// one that differs is a fault, which the run ends with.
const faults = [];
class Scene {
  constructor(app, page, folder, name, counts = true) {
    Object.assign(this, { name, folder, counts, lines: [], began: Date.now(), ask: path.join(folder, `ask_${name}.txt`), from: heard.length });
    this.program = spawn(app, [], { env: { ...process.env, READER_PAGE: page, READER_ASK: this.ask }, stdio: 'ignore' });
    this.one = `(first process whose unix id is ${this.program.pid})`;
  }
  say(line) { this.lines.push(`${String(Date.now() - this.began).padStart(6)}  ${line}`); }
  fault(line) { this.say(`FAULT ${line}`); if (this.counts) faults.push(`${this.name}: ${line}`); }
  log() { return fs.existsSync(this.ask + '.log') ? fs.readFileSync(this.ask + '.log', 'utf8') : ''; }
  async open() {
    for (const until = Date.now() + 40000; !/READY/.test(this.log()) && Date.now() < until; ) await pause(200);
    for (const until = Date.now() + 20000; (await events(`count of windows of ${this.one}`).catch(() => '0')) === '0' && Date.now() < until; ) await pause(300);
    await this.front();
  }
  async front() { await events(`set frontmost of ${this.one} to true`); await pause(1500); }
  async key(code, held = '') { await events(`key code ${KEYS[code]}${held}`); await pause(900); }
  async type(letters) { for (const letter of letters) await events(`keystroke "${letter}"`), await pause(350); await pause(600); }
  async own() {
    const answer = path.join(this.folder, 'own.txt');
    fs.rmSync(answer, { force: true });
    fs.writeFileSync(this.ask + '.new', `${answer}\ntexts`);
    fs.renameSync(this.ask + '.new', this.ask);
    for (const until = Date.now() + 5000; fs.existsSync(this.ask) && Date.now() < until; ) await pause(30);
    return JSON.parse(fs.readFileSync(answer, 'utf8'));
  }
  // The fields in the order in which they are read, in both. [expected]: what the app's own texts have to be by now.
  async compared(when, expected, on) {
    const given = await fieldsOf(this.program.pid, ['AXRole', 'AXSubrole', 'AXDescription', 'AXValue'], ['AXTextField'], 'window 1 of app_', 60000);
    const [all, keys = ''] = given.split('with the keys: ');
    const own = await this.own();
    this.say(`${when}: isVoiceOverEnabled ${await runs()}; in front ${await events('get name of first process whose frontmost is true')}`);
    const values = all.split('\n').filter((line) => line.startsWith('AXRole')).map((line) => line.match(/AXValue (.*?), *$/)?.[1] ?? '');
    this.lines.push(`          AppKit: ${all.trim().replaceAll('\n', '\n                  ')}`, `          with the keys: ${keys.trim()}`, `          own: ${JSON.stringify(own)}`);
    if (on && !keys.includes(on)) this.fault(`${when}: the app says that the keyboard is in "${keys.trim()}", not in ${on}`);
    if (values.length !== own.length) return this.fault(`${when}: ${values.length} fields for AppKit, ${own.length} of the app`);
    own.forEach(([label, text], i) => {
      if (expected && expected[i] !== undefined && expected[i] !== text) this.fault(`${when}: the app's own text of "${label}" is "${text}", not "${expected[i]}": the scene didn't type as it should`);
      if (values[i] === text) return;
      // While the keys are in it that is Flutter's own doing.
      if (/^•+$/.test(text) && values[i].length === text.length && keys.includes(`AXValue ${values[i]},`)) return this.say(`IN PLAIN: ${when}: AppKit gives "${values[i]}" of the password`);
      this.fault(`${when}: AppKit has "${values[i]}" of "${label}", and its own text is "${text}"`);
    });
  }
  words() { return heard.slice(this.from).map((one) => one.words.replaceAll(/[\r\n]+/g, ' / ')); }
  async end() {
    await picture(path.join(this.folder, `${this.name}.jpg`));
    for (const one of heard.slice(this.from)) this.lines.push(`${String(one.at - this.began).padStart(6)}  (( ${one.words.replaceAll(/[\r\n]+/g, ' / ')}`);
    fs.writeFileSync(path.join(this.folder, `said_${this.name}.txt`), `${this.lines.join('\n')}\n----- log\n${this.log().replaceAll(/\b1\d{12}\b/g, (at) => String(Number(at) - this.began).padStart(6))}`);
    this.program.kill('SIGKILL');
    await pause(600);
  }
}
async function scene(made, play) {
  try {
    await made.open();
    await play(made);
  } catch (fault) {
    made.fault(fault.stack);
  } finally {
    await made.end();
    console.log(made.name, 'ended');
  }
}
const BACK = ' using {shift down}';
const asks = (made) => events(`set value of attribute "AXEnhancedUserInterface" of ${made.one} to true`).then(() => pause(1500));

// The reader is off, and another program has the semantics on: what it gets of the fields, and of a password.
const unread = async (made) => {
  await asks(made);
  await made.key('tab');
  await made.type('fig');
  for (let i = 0; i < 4; i++) await made.key('tab');
  await made.type('plum');
  await made.compared('in the password', ['fig', '', '', '••••']);
  await made.key('tab', BACK);
  await made.compared('after it', ['fig', '', '', '••••']);
};

// The reader begins while the keyboard is in a password with a text: no letter of it may be heard, and none be lost.
const begins = async (made) => {
  await asks(made);
  await made.key('tab');
  await made.type('fig');
  await made.key('tab');
  await made.type('plum');
  await made.compared('before', ['fig', '••••', '']);
  made.say('NOW');
  await voiceOver.start({ capture: false, restoreUserScreenReader: false });
  listen();
  // It takes its time, longer on a slow Mac. Then it has to be on the password.
  for (const until = Date.now() + 40000; !made.words().some((words) => /Password/.test(words)) && Date.now() < until; ) await pause(200);
  if (!made.words().some((words) => /Password.*secure text field.*••••/.test(words))) made.fault('the password was never heard as the reader began');
  await pause(2000);
  await made.type('s');
  await made.compared('with s', ['fig', '']);
  await made.key('tab', BACK);
  await pause(2000);
  await made.compared('back on Name', ['fig', '']);
  const letters = made.words().filter((words) => /(^|[^a-z'])(p|l|u|m|s|pl|plu|plum|plums|lu|um|lum|ms|ums)($|[^a-z'])/i.test(words));
  if (letters.length) made.fault(`letters of the password were heard: ${letters.join(' | ')}`);
  if (!made.words().some((words) => words === '•••••')) made.fault('the letter typed after the reader began was not heard as a bullet');
  if (!made.words().some((words) => /fig.*Name|Name.*fig/.test(words))) made.fault('Name was never heard with its own text');
};

// The keyboard goes back into a password with a text, and on from it: the field it leaves may never have a letter of it, and has its own text again at once.
const into = (isOn) => async (made) => {
  const texts = isOn ? ['fig', 'elm'] : ['fig', '••••', 'elm'];
  if (!isOn) await asks(made); else await pause(2500);
  await made.key('tab');
  await made.type('fig');
  await made.key('tab');
  await made.type('plum');
  for (let i = 0; i < 2; i++) await made.key('tab');
  await made.type('elm');
  await made.compared('in City', texts);
  // Right after each move, and once more as all has come to rest.
  for (const [to, count, held] of [['the password', 2, BACK], ['Name', 1, BACK], ['the password', 1, ''], ['City', 2, ''], ['the password', 2, BACK], ['City', 2, '']]) {
    for (let i = 0; i < count; i++) await events(`key code ${KEYS.tab}${held}`);
    made.say(`-> ${to}`);
    await made.compared(`on ${to}, at once`, texts, isOn && to.replace('the password', 'Password'));
    await pause(1200);
    await made.compared(`on ${to}, at rest`, texts, isOn && to.replace('the password', 'Password'));
  }
  // Each letter of it that stood in a field of another name, from the app's own log, and for how long.
  const states = [...made.log().matchAll(/(\d{13}) SYSTEM \{(.*)\}/g)].map(([, at, all]) => [Number(at), all]);
  const strayed = states.flatMap(([at, all], i) =>
    all.split(', ').filter((one) => /^(Name|City): (p|pl|plu|plum)$/.test(one)).map((one) => `"${one}" for ${(states[i + 1]?.[0] ?? Date.now()) - at} ms at ${at - made.began}`),
  );
  made.say(`STRAYED: ${strayed.join(' | ') || 'never'}`);
  if (isOn && strayed.length) made.fault(`a letter of the password was in another field: ${strayed.join(' | ')}`);
  if (strayed.some((one) => Number(one.match(/for (\d+) ms/)[1]) > 200)) made.fault('a letter of the password stayed in another field');
  const letters = made.words().filter((words) => /(^|[^a-z'])(p|pl|plu|plum|lu|um|lum)($|[^a-z'])/i.test(words));
  if (letters.length) made.fault(`letters of the password were heard: ${letters.join(' | ')}`);
  const wrong = made.words().filter((words) => /(^| )(f|fi|fig) [^|]*City|(^| )(e|el|elm) [^|]*Name/.test(words));
  if (wrong.length) made.fault(`a field was heard with another one's text: ${wrong.join(' | ')}`);
};

// From one field to the next and back: the one before has to have its own text.
const back = async (made) => {
  await pause(2500);
  await made.key('tab');
  await made.type('pear');
  await made.key('tab');
  await made.type('elm');
  await made.compared('in City', ['pear', 'elm']);
  made.say('BACK');
  await made.key('tab', BACK);
  await pause(2000);
  await made.compared('back on Name', ['pear', 'elm']);
  made.say('ON');
  await made.key('tab');
  await pause(2000);
  await made.compared('on City again', ['pear', 'elm']);
  const wrong = made.words().filter((words) => /(^| )(e|el|elm) [^|]*Name|(^| )(p|pe|pear) [^|]*City/.test(words));
  if (wrong.length) made.fault(`a field was heard with another one's text: ${wrong.join(' | ')}`);
};

// Every window on the screen that lies over the app's, twice a second, each time it is another list.
function windowsOver(made) {
  const one = spawn('/usr/bin/osascript', ['-l', 'JavaScript', '-e', `ObjC.import('CoreGraphics');
let had = '';
while (true) {
  const over = [];
  for (const one of ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo(1, 0)))) {
    if (one.kCGWindowOwnerPID === ${made.program.pid}) { over.push('the app'); break; }
    over.push(one.kCGWindowOwnerName + ' ' + one.kCGWindowNumber + ' on ' + one.kCGWindowLayer);
  }
  const now = over.join(', ');
  if (now !== had) console.log(had = now);
  delay(.5);
}`]);
  one.stderr.setEncoding('utf8');
  one.stderr.on('data', (text) => text.trim().split('\n').forEach((line) => made.say(`OVER IT ${line}`)));
  return one;
}

// The same plain fields with both versions: the reader begins while the keyboard is in a password with a text.
const table = [];
const begun = (isOurs, to) => async (made) => {
  await asks(made);
  await made.key('tab');
  await made.type('fig');
  for (let i = 0; i < 4; i++) await made.key('tab');
  await made.type('plum');
  await made.compared('before', ['fig', '', '', '••••']);
  const over = windowsOver(made), began = Date.now(), from = heard.length;
  made.say('NOW');
  const since = () => heard.slice(from).map((one) => ({ at: one.at - began, words: one.words.replaceAll(/[\r\n]+/g, ' / ') }));
  const windows = () => [...made.log().matchAll(/(\d{13}) KEY WINDOW (.*)/g)].map(([, at, what]) => ({ at: Number(at) - began, what })).filter(({ at }) => at > 0);
  try {
    await voiceOver.start({ capture: false, restoreUserScreenReader: false });
    made.say('STARTED');
    listen();
    for (const until = Date.now() + 25000; !since().some(({ words }) => /edit text|Password|plum|not responding/.test(words)) && Date.now() < until; ) await pause(200);
    await pause(3000);
    made.say(`with the keys: ${await keysOf(made.program.pid)}`);
    const window = made.log().match(/KEY WINDOW .*/g)?.at(-1) ?? 'KEY WINDOW never said';
    const isLost = !/Flutter.*in front$/.test(window) || /not in front/.test(window);
    if (isLost) {
      made.say(`LOST: ${window}`);
      const answer = path.join(made.folder, 'own.txt');
      fs.rmSync(answer, { force: true });
      fs.writeFileSync(made.ask + '.new', `${answer}\nwhere`);
      fs.renameSync(made.ask + '.new', made.ask);
      for (const until = Date.now() + 5000; fs.existsSync(made.ask) && Date.now() < until; ) await pause(30);
      const [left, top, view] = fs.readFileSync(answer, 'utf8').split(' ').map(Number);
      const [x, y, , high] = (await events(`get {position, size} of window 1 of ${made.one}`)).split(',').map(Number);
      await mouse(Math.round(x + left), Math.round(y + high - view + top));
      await pause(2500);
    }
    made.say('S');
    const typed = heard.length;
    await made.type('s');
    await pause(1000);
    const afterS = heard.slice(typed).map((one) => one.words);
    await made.compared('with s', ['fig', '', '']);
    await made.key('tab', BACK);
    await pause(1500);
    made.say(`with the keys: ${await keysOf(made.program.pid)}`);
    const still = [...made.log().matchAll(/(\d{13}) STOOD STILL (\d+)/g)].filter(([, at]) => Number(at) > began).map(([, , ms]) => Number(ms));
    const first = since().find(({ words }) => /edit text|Password|plum/.test(words));
    table.push([
      to,
      `the password first heard ${first ? `after ${first.at} ms: "${first.words}"` : 'never'}`,
      `"not responding" ${since().filter(({ words }) => /not responding/.test(words)).length} times`,
      `window ${isLost ? 'LOST' : 'kept'}, ${windows().length} changes`,
      `stood still ${still.join(' + ') || '0'} ms`,
      `"s": ${afterS.join(' | ') || 'nothing'}`,
    ].join('; '));
    const letters = since().filter(({ words }) => /(^|[^a-z'])(p|l|u|m|s|pl|plu|plum|plums|lu|um|lum|ms|ums)($|[^a-z'])/i.test(words)).map(({ words }) => words);
    if (letters.length) made.fault(`letters of the password were heard: ${letters.join(' | ')}`);
    if (!first) made.fault('the password was never heard as the reader began');
    if (isLost) made.fault(`the window lost the keyboard: ${window}`);
  } finally {
    over.kill();
    asking?.kill();
    asking = undefined;
    await voiceOver.stop().catch(() => {});
    await switchedOff();
    await pause(3000);
  }
};

const [app, folder, names, ...others] = process.argv.slice(2);
if (names.startsWith('begins')) {
  const where = path.resolve(folder), to = Object.fromEntries(others.map((one) => one.split('=')));
  fs.mkdirSync(where, { recursive: true });
  const told = () => {
    fs.writeFileSync(path.join(where, 'TABLE.txt'), table.join('\n'));
    fs.writeFileSync(path.join(where, 'FAULTS.txt'), faults.join('\n') || 'none');
  };
  for (const turn of [1, 2, 3]) {
    for (const which of ['before', 'after']) {
      const name = `begins_${which}_${turn}`;
      await scene(new Scene(path.resolve(to[which]), 'plain_secret', where, name, which === 'after'), begun(which === 'after', name));
      told();
    }
  }
  await voiceOver.start({ capture: false, restoreUserScreenReader: false });
  listen();
  await scene(new Scene(path.resolve(app), 'stands', where, 'into_on'), into(true));
  told();
  for (const name of names.split(',').slice(1)) {
    await page(path.resolve(app), name, where);
    console.log(name, 'ended');
    told();
  }
  asking?.kill();
  await voiceOver.stop().catch(() => {});
  console.log(table.join('\n'), faults.length ? `\nFAULTS\n${faults.join('\n')}` : '\nno fault');
  process.exit(faults.length ? 1 : 0);
}
// The same plain fields three times: as published, with the names alone, and with all of it. And what the app does while nobody does anything.
if (names === 'three') {
  const where = path.resolve(folder), to = Object.fromEntries(others.map((one) => one.split('=')));
  const spent = async (pid) => {
    const { stdout } = await run('/bin/ps', ['-o', 'time=', '-p', String(pid)]);
    return stdout.trim().split(':').map(Number).reduce((all, part) => all * 60 + part, 0);
  };
  await voiceOver.start({ capture: false, restoreUserScreenReader: false });
  listen();
  const told = () => fs.writeFileSync(path.join(where, 'TABLE.txt'), table.join('\n'));
  // What the system says by itself under an open menu and behind another app is what the app has to say.
  const places = {};
  for (const which of Object.keys(to)) fs.mkdirSync(path.join(where, which), { recursive: true });
  for (const turn of [1, 2]) {
    for (const which of Object.keys(to)) {
      await scene(new Scene(path.resolve(to[which]), 'plain', path.join(where, which), `rest_${turn}`, false), async (made) => {
        for (let i = 0; i < 4; i++) await made.key('tab');
        await pause(4000);
        made.say(`with the keys: ${await keysOf(made.program.pid)}`);
        const before = await spent(made.program.pid), began = Date.now();
        await pause(20000);
        const all = ((await spent(made.program.pid)) - before) * 1000, time = Date.now() - began;
        table.push(`${which} ${turn}: ${all.toFixed(0)} ms of the processor in ${time} ms at rest, ${((all / time) * 100).toFixed(2)} %`);
        made.say(table.at(-1));
        // What of it is ours, and what is VoiceOver asking.
        if (turn === 1) await run('/usr/bin/sample', [String(made.program.pid), '5', '-file', path.join(where, which, 'sample.txt')], { timeout: 60000 }).catch((fault) => made.say(`no sample: ${fault.message}`));
      });
      told();
    }
  }
  for (const name of ['plain_secret', 'plain_menu']) {
    for (const which of Object.keys(to)) {
      await page(path.resolve(to[which]), name, path.join(where, which));
      const text = fs.readFileSync(path.join(where, which, `said_${name}.txt`), 'utf8').split('-----')[0];
      places[`${which} ${name}`] = [...text.matchAll(/^ {2}with the keys(.*?): (.*)$/gm)].map(([, when, keys]) => `${when} ${keys}`.trim());
      console.log(which, name, 'ended');
    }
    const all = Object.keys(to).map((which) => places[`${which} ${name}`]);
    for (let i = 0; i < Math.max(...all.map((one) => one.length)); i++) table.push('', ...Object.keys(to).map((which, k) => `${name} ${i + 1} ${which.padEnd(6)} ${all[k][i]}`));
    told();
  }
  // Nowhere is a fault only where the system says something by itself.
  faults.splice(0, faults.length, ...faults.filter((one) => !one.includes('nowhere')));
  for (const [name, now] of Object.entries(places)) {
    const was = places[name.replace(/^\S+/, 'before')];
    now.forEach((one, i) => { if (/AXRole/.test(was[i] ?? '') && !/AXRole/.test(one)) faults.push(`${name} ${i + 1}: "${one}", where the system says "${was[i]}"`); });
  }
  asking?.kill();
  await voiceOver.stop().catch(() => {});
  // And with the reader off: the texts that other programs get.
  await switchedOff();
  await pause(3000);
  for (const which of Object.keys(to)) await scene(new Scene(path.resolve(to[which]), 'plain_secret', path.join(where, which), 'unread', which !== 'before'), unread);
  fs.writeFileSync(path.join(where, 'FAULTS.txt'), faults.join('\n') || 'none');
  console.log(table.join('\n'), faults.length ? `\nFAULTS\n${faults.join('\n')}` : '\nno fault');
  process.exit(faults.length ? 1 : 0);
}
await voiceOver.start({ capture: false, restoreUserScreenReader: false });
listen();
hear();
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
  await voiceOver.stop().catch(() => {});
}
process.exit(0);