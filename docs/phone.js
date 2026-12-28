// The phone on the Stint page: an iPhone 17 Pro's measures, drawn here, with the app on its screen. It stands wherever
// there is room for it (fits); stint.js says when it is asked for.
//
// The app hears of the phone through its address and its options (phone, keyboard) and does the rest itself
// (examples/lib/phone.dart): safe areas, the mouse as a finger, the room the keyboard takes. It answers with
// 'stint-phone' events on this window, inside the frame that draws it:
//   {bars: 'light' | 'dark' | null}  the ink of the status bar; null follows the app's light or dark mode
//   {island: true | false}  whether a piece of the app's stands round the island, where the signal is else
//   {field: {keys, action, capital} | null}  the text field with the focus (keyboard.js)
//   {rise: 0 to 328}  how far the keyboard is up
const phone = (() => {
  const SCREEN = {width: 402, height: 874};
  // Round the screen: a black border, then the metal.
  const BORDER = 9;
  const BODY = 16;
  // The buttons stand out by this much.
  const BUTTON = 2;
  const CORNER = 62;

  const viewport = document.querySelector('#study .viewport');
  const glass = viewport.querySelector('.frame');
  const app = glass.querySelector('iframe');

  // A corner of radius [radius] that runs softly into its sides, as steps from the left side to the top, [out] further
  // out all round. It is a superellipse half as wide again as the circle, and as deep as the circle at its middle.
  function corner(radius, out) {
    const reach = radius * 1.45;
    const power = 1 / Math.log2(1 / (1 - radius * (1 - Math.SQRT1_2) / reach));
    const steps = 40;
    return Array.from({length: steps + 1}, (_, i) => {
      const angle = i / steps * Math.PI / 2;
      const [x, y] = [Math.cos(angle) ** (2 / power), Math.sin(angle) ** (2 / power)];
      const [nx, ny] = [x ** (power - 1), y ** (power - 1)];
      const length = Math.hypot(nx, ny) || 1;
      // From the corner of the box: right and down.
      return [reach * (1 - y) - out * ny / length, reach * (1 - x) - out * nx / length];
    }).reverse();
  }

  // The outline of a box with such corners, [out] outside it, as an SVG path; with [foot] false only its top ones.
  function outline(width, height, radius, out = 0, foot = true) {
    const steps = corner(radius, out);
    const back = [...steps].reverse();
    const points = [
      ...steps.map(([x, y]) => [x, y]),
      ...back.map(([x, y]) => [width - x, y]),
      ...(foot ? steps.map(([x, y]) => [width - x, height - y]) : [[width, height]]),
      ...(foot ? back.map(([x, y]) => [x, height - y]) : [[0, height]]),
    ];
    return 'M' + points.map(point => point.map(n => n.toFixed(2)).join(' ')).join('L') + 'Z';
  }

  const edge = out => outline(SCREEN.width, SCREEN.height, CORNER, out);
  const button = (left, top, height) => {
    const x = left ? -BODY - BUTTON : SCREEN.width + BODY - BUTTON;
    return '<rect x="' + x + '" y="' + top + '" width="' + 2 * BUTTON + '" height="' + height + '" rx="1"/>';
  };
  const margin = BODY + BUTTON;
  // The room round it, both sides together, and the smallest it is drawn: its words can still be read.
  const ROUND = 24;
  const LEAST = .5;
  const scaleIn = depth => Math.min(1, (depth - ROUND) / (SCREEN.height + 2 * BODY));

  function draw() {
    const box = [-margin, -margin, SCREEN.width + 2 * margin, SCREEN.height + 2 * margin].join(' ');
    viewport.insertAdjacentHTML('beforeend',
      '<svg class="phone-body" aria-hidden="true" viewBox="' + box + '">' +
        '<g class="phone-buttons">' + button(true, 164, 32) + button(true, 226, 60) + button(true, 302, 60) +
          button(false, 254, 98) + '</g>' +
        '<path class="phone-metal" fill-rule="evenodd" d="' + edge(BODY) + edge(BORDER - .5) + '"/>' +
        '<path class="phone-light" d="' + edge(BODY - .5) + '"/>' +
        '<path class="phone-seam" d="' + edge(BORDER) + '"/>' +
        '<path class="phone-border" fill-rule="evenodd" d="' + edge(BORDER) + edge(0) + '"/>' +
      '</svg>' +
      '<svg class="phone-bars" aria-hidden="true" viewBox="0 0 ' + SCREEN.width + ' ' + SCREEN.height + '">' +
        '<rect class="phone-island" x="138" y="14" width="126" height="37" rx="18.5"/>' +
        '<text x="53" y="38">9:41</text>' +
        '<g class="phone-signal"><rect x="288.2" y="33.8" width="3.3" height="4.4" rx="1"/><rect x="293.4" y="31.4" width="3.3" height="6.8" rx="1"/>' +
        '<rect x="298.6" y="28.8" width="3.3" height="9.4" rx="1"/><rect x="303.8" y="26" width="3.3" height="12.2" rx="1"/>' +
        '<path class="arc" d="M315.1 30.4a11.2 11.2 0 0 1 15.8 0M318.1 33.7a7 7 0 0 1 9.8 0"/>' +
        '<path d="M323 38.4l-2.7-2.8a3.85 3.85 0 0 1 5.4 0z"/></g>' +
        '<rect class="shell" x="339.5" y="26" width="23.6" height="12" rx="3.8"/><rect x="341" y="27.5" width="20.6" height="9" rx="2.4"/>' +
        '<path class="nub" d="M364.6 29.9v4.2a2.3 2.3 0 0 0 1.4-2.1 2.3 2.3 0 0 0-1.4-2.1z"/>' +
        '<rect class="phone-home" x="131.5" y="861" width="139" height="5" rx="2.5"/>' +
      '</svg>');
  }

  let shown = false;
  let ink = null;
  let night = false;

  // The status bar is the app's to colour. The home bar is not: a phone picks what shows on the app's foot.
  function paint() {
    viewport.classList.toggle('light-bars', ink ? ink === 'light' : night);
    viewport.classList.toggle('night-phone', night);
  }

  // Flutter reads the pixel ratio again when its window changes size, and here only the scale did.
  function tellScale(scale) {
    if (scale === 1) {
      if (!('scale' in app.dataset)) return;
      delete app.dataset.scale;
    } else {
      if (app.dataset.scale === String(scale)) return;
      app.dataset.scale = scale;
    }
    app.contentWindow?.visualViewport?.dispatchEvent(new Event('resize'));
  }

  addEventListener('stint-phone', event => {
    if (event.detail && 'bars' in event.detail) {
      ink = event.detail.bars;
      paint();
    }
    if (event.detail && 'island' in event.detail) viewport.classList.toggle('island-grown', event.detail.island);
  });

  return {
    screen: SCREEN,
    outline,
    get shown() { return shown; },

    // Whether a place of [room] by [depth] has room for the phone.
    fits: (room, depth) => room >= SCREEN.width + 2 * margin + ROUND && scaleIn(depth) >= LEAST,

    // Shows the phone in a place of [room] by [depth], as large as fits, and answers with its scale. Its screen covers
    // whole pixels: half a pixel off, the browser would soften the picture Flutter drew for them.
    show(room, depth) {
      if (!viewport.querySelector('.phone-body')) draw();
      const ratio = devicePixelRatio;
      const whole = n => Math.floor(n * ratio + .01) / ratio;
      const height = whole(SCREEN.height * scaleIn(depth));
      const scale = height / SCREEN.height;
      app.style.cssText = viewport.style.cssText = '';
      viewport.style.left = whole((room - SCREEN.width * scale) / 2) + 'px';
      viewport.style.top = whole((depth - height) / 2) + 'px';
      viewport.style.transform = scale === 1 ? '' : 'scale(' + scale + ')';
      viewport.classList.add('drawn-phone');
      shown = true;
      paint();
      tellScale(scale);
      return scale;
    },

    hide() {
      if (!shown) return;
      shown = false;
      viewport.classList.remove('drawn-phone', 'light-bars', 'night-phone', 'island-grown');
      viewport.style.cssText = '';
      tellScale(1);
    },

    // The app's light or dark mode, for the home bar, the status bar where it asks for no colour, and the keyboard.
    set night(value) {
      if (value === night) return;
      night = value;
      if (shown) paint();
    },

    // Another app loads: nothing is known of it yet.
    forget() {
      ink = null;
      viewport.classList.remove('island-grown');
      if (shown) paint();
    },
  };
})();
