// Tells Flutter how many pixels a point has when the page shows this preview smaller than it is.
//
// The Stint page draws its phone at the size there is room for, with a CSS transform. A browser then takes the picture
// Flutter finished for the full size and draws it smaller, and the text turns soft. The page writes its scale on the
// frame (data-scale); with it in the pixel ratio, Flutter draws exactly the pixels that are shown. CSS zoom would say
// so by itself, but Firefox doesn't tell the frame of it, and in Safari Flutter then lays the app out too narrow.
(() => {
  let frame;
  try {
    frame = window.frameElement;
  } catch {
    return;
  }
  if (!frame) return;
  const own = Object.getOwnPropertyDescriptor(window, 'devicePixelRatio') ??
    Object.getOwnPropertyDescriptor(Window.prototype, 'devicePixelRatio');
  if (!own?.get) return;
  Object.defineProperty(window, 'devicePixelRatio', {
    configurable: true,
    get: () => own.get.call(window) * (Number(frame.dataset.scale) || 1),
  });
})();
