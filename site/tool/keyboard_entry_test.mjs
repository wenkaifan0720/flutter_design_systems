// Checks site/examples/web/keyboard_entry.js against a stand-in page: a Tab that comes up here without having gone
// down here (it was pressed in the page around the preview) tells Flutter a Shift, and nothing else does.
//
//   node site/tool/keyboard_entry_test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../examples/web/keyboard_entry.js', import.meta.url), 'utf8');

function page() {
  const listeners = [];
  const told = [];
  class KeyboardEvent {
    constructor(type, init) {
      Object.assign(this, {type, isTrusted: false, altKey: false, metaKey: false, ctrlKey: false}, init);
    }
  }
  const window = {
    addEventListener: (type, listener, capture) => listeners.push({type, listener, capture}),
    // What the page tells itself reaches its own listeners too, as in a browser.
    dispatchEvent(event) {
      told.push(`${event.type} ${event.key} shift=${event.shiftKey}`);
      send(event);
    },
  };
  const send = event => {
    for (const entry of listeners) if (entry.type === event.type) entry.listener(event);
  };
  vm.runInNewContext(source, {window, KeyboardEvent, Set});
  const key = (type, key, more = {}) =>
    send({type, key, code: key, isTrusted: true, altKey: false, metaKey: false, ctrlKey: false, ...more});
  return {listeners, told, key};
}

const told = ['keydown Shift shift=true', 'keyup Shift shift=false'];

{
  const {listeners} = page();
  assert.deepEqual(
    listeners.map(entry => [entry.type, entry.capture]),
    [['keydown', true], ['keyup', true]],
    'it hears the keys as they come down from the window, before anything stops them',
  );
}
{
  const p = page();
  p.key('keydown', 'Tab');
  p.key('keyup', 'Tab');
  assert.deepEqual(p.told, [], 'a Tab pressed here is Flutter\'s already');
}
{
  const p = page();
  p.key('keyup', 'Tab');
  assert.deepEqual(p.told, told, 'a Tab that only comes up here was pressed outside: Flutter is told a key');
  p.key('keydown', 'Tab');
  p.key('keyup', 'Tab');
  assert.deepEqual(p.told, told, 'and the next Tab, pressed here, tells nothing more');
  p.key('keyup', 'Tab');
  assert.deepEqual(p.told, [...told, ...told], 'each Tab from outside tells again');
}
{
  const p = page();
  p.key('keyup', 'Tab', {shiftKey: true});
  assert.deepEqual(p.told, told, 'Shift+Tab from outside counts too');
}
for (const held of ['altKey', 'metaKey', 'ctrlKey']) {
  const p = page();
  p.key('keyup', 'Tab', {[held]: true});
  assert.deepEqual(p.told, [], `a Tab that switched windows (${held}) is no walk into the page`);
}
{
  const p = page();
  p.key('keyup', 'Enter');
  p.key('keyup', 'Shift');
  assert.deepEqual(p.told, [], 'no other key that comes up alone tells anything');
}
{
  const p = page();
  p.key('keyup', 'Tab', {isTrusted: false});
  assert.deepEqual(p.told, [], 'only a key the browser sent counts');
}
console.log('keyboard_entry.js: 9 checks passed');
