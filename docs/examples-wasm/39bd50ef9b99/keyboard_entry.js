// Tells Flutter of a Tab that was pressed outside this page.
//
// A Tab pressed in the page around a preview, or in the browser's own bar, moves the browser's focus onto a control
// here, but the key went down elsewhere and Flutter never hears it. Flutter takes a focus that comes with no key for a
// touch, so no design system, Material's included, shows where the focus is until the next key. The key comes up here,
// though: a Tab that comes up without having gone down in this page is that Tab. Flutter is then told a Shift, which
// does nothing but say the keyboard is in use. A mouse sends no such Tab, so a click still shows no focus.
(() => {
  const down = new Set();
  window.addEventListener('keydown', event => down.add(event.code), true);
  window.addEventListener('keyup', event => {
    const wentDownHere = down.delete(event.code);
    if (!event.isTrusted || wentDownHere || event.key !== 'Tab') return;
    if (event.altKey || event.metaKey || event.ctrlKey) return;
    for (const type of ['keydown', 'keyup']) {
      window.dispatchEvent(
        new KeyboardEvent(type, {key: 'Shift', code: 'ShiftLeft', location: 1, shiftKey: type === 'keydown'}),
      );
    }
  }, true);
})();
