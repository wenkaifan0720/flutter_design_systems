// The phone the site draws round an app: an iPhone 17 Pro's measures, with the app on its screen. Its body is
// assets/phone.svg, which the pictures of the Presets pages stand in too (site.css); the signs on its screen are drawn
// here, and preset_pictures.mjs puts the same ones into those pictures.
//
// The app hears of the phone through its address and its options (phone, keyboard) and does the rest itself
// (examples/lib/phone.dart): safe areas, the mouse as a finger, the room the keyboard takes. It answers with
// 'stint-phone' events on its frame, or on the window where it stands in none:
//   {bars: 'light' | 'dark' | null}  the ink of the status bar; null follows the app's light or dark mode
//   {island: true | false}  whether a piece of the app's stands round the island, where the signal is else
//   {field: {keys, action, capital} | null}  the text field with the focus (keyboard.js)
//   {up: true | false}  whether the keyboard comes up or goes (keyboard.js)
//   {rise: 0 to 328}  how far it is up

// The signs over an app on the phone: the status bar, the island and the home bar, in [screen], an element of the
// screen's size, which has the classes that phone.css colours them by.
function phoneSigns(screen) {
  let ink = null;
  let night = false;
  let darkFoot = false;
  screen.insertAdjacentHTML('beforeend',
    '<svg class="phone-bars" aria-hidden="true" viewBox="0 0 402 874">' +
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

  // The status bar is the app's to colour. The home bar is not: a phone picks what shows on the app's foot.
  function paint() {
    screen.classList.toggle('light-bars', ink ? ink === 'light' : night);
    screen.classList.toggle('night-phone', night);
    screen.classList.toggle('dark-foot', night || darkFoot);
  }

  return {
    // What the app said in a 'stint-phone' event.
    hear(news) {
      if (news && 'bars' in news) {
        ink = news.bars;
        paint();
      }
      if (news && 'island' in news) screen.classList.toggle('island-grown', news.island);
    },

    // The app's light or dark mode, for the home bar, the status bar where it asks for no colour, and the keyboard.
    set night(value) {
      if (value === night) return;
      night = value;
      paint();
    },

    // Whether the app's foot is dark in light mode too: the home bar is light there.
    set darkFoot(value) {
      darkFoot = value;
      paint();
    },

    // Another app loads: nothing is known of it yet.
    forget() {
      ink = null;
      screen.classList.remove('island-grown');
      paint();
    },
  };
}

// The phone round the app in [viewport], which holds the app's iframe in a .frame. It shows and hides as its page says.
function drawnPhone(viewport) {
  const SCREEN = {width: 402, height: 874};
  // The body and its buttons stand out by this much round the screen (assets/phone.svg), and the body alone.
  const MARGIN = 18;
  const BODY = 16;
  // The room round it, both sides together, and the smallest it is drawn on the Stint page: its words can still be read.
  const ROUND = 24;
  const LEAST = .5;
  const scaleIn = depth => Math.min(1, (depth - ROUND) / (SCREEN.height + 2 * BODY));

  const app = viewport.querySelector('iframe');
  viewport.insertAdjacentHTML('beforeend', '<i class="phone-body" aria-hidden="true"></i>');
  const signs = phoneSigns(viewport);
  let shown = false;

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

  // A page may have more than one.
  addEventListener('stint-phone', event => {
    if ([app, window].includes(event.target)) signs.hear(event.detail);
  });

  return {
    screen: SCREEN,
    get shown() { return shown; },

    // Whether a place of [room] by [depth] has room for the phone.
    fits: (room, depth) => room >= SCREEN.width + 2 * MARGIN + ROUND && scaleIn(depth) >= LEAST,

    // How deep a place of [room] is for the whole phone, at most [most].
    depth: (room, most) => Math.ceil(Math.min(most, ROUND + (SCREEN.height + 2 * BODY) * Math.min(1, room / (SCREEN.width + 2 * MARGIN)))),

    // Shows the phone in a place of [room] by [depth], as large as fits, and answers with its scale. Its screen covers
    // whole pixels: half a pixel off, the browser would soften the picture Flutter drew for them.
    show(room, depth) {
      const ratio = devicePixelRatio;
      const whole = n => Math.floor(n * ratio + .01) / ratio;
      const height = whole(SCREEN.height * Math.min(scaleIn(depth), room / (SCREEN.width + 2 * MARGIN)));
      const scale = height / SCREEN.height;
      app.style.cssText = viewport.style.cssText = '';
      viewport.style.left = whole((room - SCREEN.width * scale) / 2) + 'px';
      viewport.style.top = whole((depth - height) / 2) + 'px';
      viewport.style.transform = scale === 1 ? '' : 'scale(' + scale + ')';
      viewport.classList.add('drawn-phone');
      shown = true;
      tellScale(scale);
      return scale;
    },

    hide() {
      if (!shown) return;
      shown = false;
      viewport.classList.remove('drawn-phone');
      viewport.style.cssText = '';
      tellScale(1);
    },

    set night(value) { signs.night = value; },
    set darkFoot(value) { signs.darkFoot = value; },
    forget: () => signs.forget(),
  };
}
