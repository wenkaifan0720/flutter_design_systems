// Checks site/examples/web/modal_focus.js, the page's Tab wrap for an open dialog or sheet, against a stand-in page.
//
// Flutter must hear Tab before the page does: its listener runs as the event comes down from the window, and a key it
// never hears moves the focus without showing it (a dialog's one action took the focus with no focus drawn). So the
// script listens as the event comes back up, leaves a Tab that Flutter took alone, never stops the event, and wraps
// only a Tab Flutter left to the browser.
//
//   node site/tool/modal_focus_test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../examples/web/modal_focus.js', import.meta.url), 'utf8');

// A page with one dialog of [stops] focusable nodes, the focus on [focused] (an index, or null for outside it), and
// with no dialog element (semantics off) an app whose focus is in a dialog, a sheet or a menu when [inModal] says so.
function page(stops, focused, inModal) {
  const nodes = Array.from({length: stops}, (_, index) => ({
    index,
    tabIndex: 0,
    disabled: false,
    getAttribute: () => null,
    focus() {
      document.activeElement = this;
    },
  }));
  const modal = {querySelectorAll: () => nodes, contains: node => nodes.includes(node)};
  const listeners = [];
  const document = {
    activeElement: focused == null ? {outside: true} : nodes[focused],
    querySelectorAll: () => (stops ? [modal] : []),
  };
  const window = {addEventListener: (type, listener, options) => listeners.push({type, listener, options})};
  if (inModal != null) window.flutterFocusInModal = () => inModal;
  vm.runInNewContext(source, {window, document});
  return {nodes, document, listeners};
}

function tab({shiftKey = false, defaultPrevented = false} = {}) {
  const event = {
    key: 'Tab',
    shiftKey,
    altKey: false,
    metaKey: false,
    ctrlKey: false,
    defaultPrevented,
    stopped: false,
    preventDefault() {
      this.defaultPrevented = true;
    },
    stopPropagation() {
      this.stopped = true;
    },
    stopImmediatePropagation() {
      this.stopped = true;
    },
  };
  return event;
}

const checks = {
  'listens for keydown as the event comes back up, after Flutter': () => {
    const {listeners} = page(2, 0);
    assert.equal(listeners.length, 1);
    assert.equal(listeners[0].type, 'keydown');
    const options = listeners[0].options;
    assert.ok(!options || (options !== true && !options.capture), 'it must not listen in the capture phase');
  },
  'leaves a Tab that Flutter took alone': () => {
    const {document, nodes, listeners} = page(2, 1);
    const event = tab({defaultPrevented: true});
    listeners[0].listener(event);
    assert.equal(document.activeElement, nodes[1]);
    assert.equal(event.stopped, false);
  },
  'wraps a Tab Flutter left at the last stop to the first, and never stops the event': () => {
    const {document, nodes, listeners} = page(3, 2);
    const event = tab();
    listeners[0].listener(event);
    assert.equal(document.activeElement, nodes[0]);
    assert.equal(event.defaultPrevented, true);
    assert.equal(event.stopped, false);
  },
  'wraps Shift+Tab at the first stop to the last': () => {
    const {document, nodes, listeners} = page(3, 0);
    listeners[0].listener(tab({shiftKey: true}));
    assert.equal(document.activeElement, nodes[2]);
  },
  'brings a Tab from outside the dialog to its first stop': () => {
    const {document, nodes, listeners} = page(2, null);
    listeners[0].listener(tab());
    assert.equal(document.activeElement, nodes[0]);
  },
  'leaves a Tab between two stops to the browser': () => {
    const {document, nodes, listeners} = page(3, 1);
    const event = tab();
    listeners[0].listener(event);
    assert.equal(document.activeElement, nodes[1]);
    assert.equal(event.defaultPrevented, false);
  },
  'with semantics off, keeps a Tab Flutter left in the app while its focus is in a dialog, a sheet or a menu': () => {
    const {listeners} = page(0, null, true);
    const event = tab();
    listeners[0].listener(event);
    assert.equal(event.defaultPrevented, true);
    assert.equal(event.stopped, false);
  },
  'with semantics off, lets a Tab Flutter left go out of the app when its focus is on the page': () => {
    const {listeners} = page(0, null, false);
    const event = tab({shiftKey: true});
    listeners[0].listener(event);
    assert.equal(event.defaultPrevented, false);
  },
  'with semantics off, leaves a Tab Flutter took alone': () => {
    const {listeners} = page(0, null, true);
    const event = tab({defaultPrevented: true});
    listeners[0].listener(event);
    assert.equal(event.stopped, false);
  },
  'does nothing with no dialog open': () => {
    const {listeners} = page(0, null);
    const event = tab();
    listeners[0].listener(event);
    assert.equal(event.defaultPrevented, false);
  },
};

let failed = 0;
for (const [name, check] of Object.entries(checks)) {
  try {
    check();
    console.log(`ok    ${name}`);
  } catch (error) {
    failed++;
    console.log(`FAIL  ${name}\n      ${error.message}`);
  }
}
if (failed) process.exit(1);
