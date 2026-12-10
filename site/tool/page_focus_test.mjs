// Checks site/examples/web/page_focus.js: a preview gives the page back a focus it took unasked.
//
// A preview asks for the focus as it starts, and Flutter focuses the first control of an accessibility tree it builds,
// as a screen reader moves into a new page; in a frame that took the focus from the page's own controls (the Screen
// reader mode button, Stint's overlay toggles). Flutter must still hear the focus come and go, so the script lets the
// focus land and hands it back at once, rather than refusing it.
//
//   node site/tool/page_focus_test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../examples/web/page_focus.js', import.meta.url), 'utf8');

// A frame in a page whose focus is on [onPage] ('frame', 'button' or 'body'); [top] runs it as the page itself.
function frame({onPage = 'button', top = false, crossOrigin = false} = {}) {
  const log = [];
  const listeners = {};
  class HTMLElement {
    focus(options) {
      log.push(['focus', this.name ?? 'control', options]);
    }
  }
  const frameElement = {name: 'frame'};
  const body = {name: 'body'};
  const button = {name: 'button', focus: () => log.push(['page', 'button'])};
  const page = {body, activeElement: {frame: frameElement, button, body}[onPage]};
  page.activeElement.blur = () => log.push(['page blur']);
  const window = {
    frameElement,
    addEventListener: (type, listener) => (listeners[type] ??= []).push(listener),
  };
  window.parent = top
    ? window
    : crossOrigin
      ? {get document() { throw new Error('cross-origin'); }}
      : {document: page, focus: () => log.push(['page window'])};
  vm.runInNewContext(source, {window, HTMLElement});
  const fire = (type, isTrusted = true) => (listeners[type] ?? []).forEach(l => l({isTrusted}));
  return {control: new HTMLElement(), log, fire};
}

const checks = {
  'a focus taken while the page has it goes back to the page at once': () => {
    const {control, log} = frame();
    control.focus({preventScroll: true});
    assert.deepEqual(log, [['focus', 'control', {preventScroll: true}], ['page', 'button']]);
  },
  'with nothing focused on the page, the page window takes it back': () => {
    const {control, log} = frame({onPage: 'body'});
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus', 'page window', 'page blur']);
  },
  'the focus moves inside once a Tab gave the frame the focus': () => {
    const {control, log} = frame({onPage: 'frame'});
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus']);
  },
  'a press or a key in the frame lets it keep the focus, until the focus leaves': () => {
    const {control, log, fire} = frame();
    fire('pointerdown');
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus']);
    fire('blur');
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus', 'focus', 'page']);
  },
  'an event a script made is not a press': () => {
    const {control, log, fire} = frame();
    fire('keydown', false);
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus', 'page']);
  },
  'the app on its own page focuses as it always does': () => {
    const {control, log} = frame({top: true});
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus']);
  },
  'a frame of another origin focuses as it always does': () => {
    const {control, log} = frame({crossOrigin: true});
    control.focus();
    assert.deepEqual(log.map(e => e[0]), ['focus']);
  },
};

let failed = 0;
for (const [name, check] of Object.entries(checks)) {
  try {
    check();
    console.log('ok   ' + name);
  } catch (error) {
    failed++;
    console.log('FAIL ' + name + '\n     ' + error.message);
  }
}
console.log(failed ? failed + ' failed' : Object.keys(checks).length + ' checks passed');
process.exitCode = failed ? 1 : 0;
