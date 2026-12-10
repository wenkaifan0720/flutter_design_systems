// Checks site/examples/web/page_focus.js: a preview takes no focus while the page around it has it.
//
// Flutter focuses the first control of an accessibility tree it builds, as a screen reader moves into a new page; in
// a frame that took the focus from the page's own controls (the Screen reader mode button, Stint's overlay toggles).
//
//   node site/tool/page_focus_test.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../examples/web/page_focus.js', import.meta.url), 'utf8');

// A frame's window, with the page's focus on the frame when [framed] says so; [top] runs it as the page itself.
function frame({framed = false, top = false, crossOrigin = false, hasFocus = false} = {}) {
  const focused = [];
  class HTMLElement {
    focus(options) {
      focused.push({element: this, options});
    }
  }
  const frameElement = {};
  const parentDocument = {activeElement: framed ? frameElement : {}};
  const window = {frameElement};
  window.parent = top
    ? window
    : crossOrigin
      ? {get document() { throw new Error('cross-origin'); }}
      : {document: parentDocument};
  const document = {hasFocus: () => hasFocus};
  vm.runInNewContext(source, {window, document, HTMLElement});
  return {element: new HTMLElement(), focused, parentDocument, frameElement};
}

const checks = {
  'no focus taken while the page has it': () => {
    const {element, focused} = frame();
    element.focus({preventScroll: true});
    assert.equal(focused.length, 0);
  },
  'focus moves inside once a Tab or a click gave the frame the focus': () => {
    const {element, focused} = frame({framed: true});
    element.focus({preventScroll: true});
    assert.deepEqual(focused, [{element, options: {preventScroll: true}}]);
  },
  'follows the page as its focus comes and goes': () => {
    const {element, focused, parentDocument, frameElement} = frame();
    element.focus();
    parentDocument.activeElement = frameElement;
    element.focus();
    parentDocument.activeElement = {};
    element.focus();
    assert.equal(focused.length, 1);
  },
  'the app on its own page focuses as it always does': () => {
    const {element, focused} = frame({top: true});
    element.focus();
    assert.equal(focused.length, 1);
  },
  'a frame of another origin asks its own document': () => {
    const away = frame({crossOrigin: true});
    away.element.focus();
    assert.equal(away.focused.length, 0);
    const here = frame({crossOrigin: true, hasFocus: true});
    here.element.focus();
    assert.equal(here.focused.length, 1);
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
