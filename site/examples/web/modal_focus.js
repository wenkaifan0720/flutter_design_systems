// Keeps Tab inside the open dialog or sheet when Flutter leaves the key to the browser.
//
// Flutter hears a key first: its listener runs as the event comes down from the window, and stops the event there when
// a widget took the key. So a dialog's own Tab order, and the keyboard focus its look draws, are Flutter's. This
// listener runs as the event comes back up, which happens only for a Tab that Flutter left alone: at the edge of a
// surface that does not loop, or while focus is outside the surface.
window.addEventListener('keydown', event => {
  if (event.defaultPrevented || event.key !== 'Tab' || event.altKey || event.metaKey || event.ctrlKey) return;
  const modal = [...document.querySelectorAll('[role="dialog"], [role="alertdialog"]')].at(-1);
  if (!modal) return;
  const stops = [...modal.querySelectorAll('[tabindex], button, input, select, textarea, a[href]')]
    .filter(node => node.tabIndex >= 0 && !node.disabled && node.getAttribute('aria-disabled') !== 'true');
  if (!stops.length) return;
  const first = stops[0];
  const last = stops[stops.length - 1];
  const current = document.activeElement;
  if (!modal.contains(current) || current === (event.shiftKey ? first : last)) {
    event.preventDefault();
    (event.shiftKey ? last : first).focus({preventScroll: true});
  }
});
