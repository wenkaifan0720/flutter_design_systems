// Keeps the page's focus where the reader left it.
//
// A preview asks for the focus as it starts, and Flutter focuses a control of its own as it builds its accessibility
// tree: the first one of a page, as a screen reader moves into a new page. Previews start when the site's Screen
// reader mode reloads them, and Stint builds that tree when its tap-target or screen-reader overlay is turned on, so
// the focus left the page's own button for a preview nobody chose. While the page's focus is elsewhere and nothing
// was pressed in this frame, a focus Flutter asks for is given back to the page at once: Flutter hears the frame lose
// it, as when the reader moves on, and stays in step. A Tab into the frame or a click in it gives it the focus, and
// Flutter then moves it inside as it always does.
//
// It is given back once the work that asked for it is done, in a microtask, not inside the call: Flutter asks while
// it tells its focus nodes of a change, and the frame's blur, heard in the middle of that, changed the focus again
// under it (a ConcurrentModificationError on every page that started a preview).
(() => {
  if (window.parent === window) return;
  // A press or a key in this frame since the focus last left it.
  let pressed = false;
  for (const type of ['pointerdown', 'mousedown', 'touchstart', 'keydown']) {
    window.addEventListener(type, event => {
      if (event.isTrusted) pressed = true;
    }, true);
  }
  window.addEventListener('blur', () => {
    pressed = false;
  });
  const focus = HTMLElement.prototype.focus;
  HTMLElement.prototype.focus = function (options) {
    let page;
    try {
      page = window.parent.document;
    } catch {
      return focus.call(this, options);
    }
    const had = page.activeElement;
    focus.call(this, options);
    if (pressed || had === window.frameElement) return;
    queueMicrotask(() => {
      if (had && had !== page.body) {
        had.focus({preventScroll: true});
      } else {
        window.parent.focus();
        page.activeElement?.blur?.();
      }
    });
  };
})();
