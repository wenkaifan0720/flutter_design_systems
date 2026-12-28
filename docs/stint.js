const study = document.querySelector('#study');
const selector = document.querySelector('#look');
const studyFrame = study.querySelector('iframe');
const viewport = study.querySelector('.viewport');
const stage = study.querySelector('.stage');
const scaleLabel = document.querySelector('.stint-bar .frame-size');
const fullApp = document.querySelector('.stint-bar .open-preview');
const settings = document.querySelector('#settings');
const quickNote = settings.querySelector('#quick-note');
const accentGroup = settings.querySelector('[data-set="accent"]');
const presetGroup = settings.querySelector('[data-set="preset"]');

// The device the app is shown on, by its width. A narrow window shows the phone, whatever the address asks for: only
// Desktop or Tablet chosen there brings that one, small as it is, and a reload keeps the choice (the page's history
// entry holds it, so that no link carries it). A wider window shows what the address or the reader asked for, else the
// desktop.
const DEVICES = ['1440', '820', '390'];
const narrowWindow = matchMedia('(max-width: 699px)');
const chosenWidth = {
  narrow: history.state?.narrowWidth,
  wide: DEVICES.includes(params.get('width')) ? params.get('width') : undefined,
};
const shownWidth = () => narrowWindow.matches ? chosenWidth.narrow ?? '390' : chosenWidth.wide ?? '1440';
// The device the app draws for: the reader's own where they sit at one of its kind.
const deviceName = () => ({1440: 'desktop', 820: 'tablet', 390: 'phone'})[shownWidth()];
// A narrow window's phone is as wide as the window, up to this.
const WIDEST_PHONE = 520;
// The narrowest window every edition shows its desktop layout in. In less room than this the app is drawn smaller.
const DESKTOP = 1024;
// An upright tablet.
const TABLET = {width: 820, height: 1180};

// The app's settings the settings' controls change in place, by message: the
// address keeps each choice, and a new edition opens with them.
const settingKeys = ['theme', 'preset', 'accent', 'scale', 'lang', 'density', 'motion', 'bold', 'targets', 'reader'];
const toggleValues = {motion: ['reduce', 'full'], bold: ['1', '0'], targets: ['1', '0'], reader: ['1', '0']};
const chosen = {};
for (const key of settingKeys) if (params.has(key)) chosen[key] = params.get(key);
if (!chosen.lang && params.get('dir') === 'rtl') chosen.lang = 'ar';
if (params.has('palette')) chosen.accent = params.get('palette');
if (params.has('brightness')) chosen.theme = params.get('brightness');
let effective = null;
let pending = {};
let openLook = null;

function frameUrl(id) {
  const url = examplesOf(selector.selectedOptions[0]);
  url.searchParams.set('stint', id);
  for (const key of ['page', 'state']) if (params.has(key)) url.searchParams.set(key, params.get(key));
  for (const [key, value] of Object.entries(chosen)) url.searchParams.set(key, value);
  if (readerMode) url.searchParams.set('a11y', '1');
  return url;
}

// The app takes all the stage, which is the room the page leaves it: the desktop always, the phone in a narrow window.
// In a wider one a phone stands in the middle, as tall as one or as there is room for, and so does a tablet, which is
// drawn smaller where the stage is narrower than it.
function sizeStudy() {
  if (study.hidden || !stage.clientWidth) return;
  const device = shownWidth();
  let framed = false;
  const [room, depth] = [stage.clientWidth, stage.clientHeight];
  let factor = 1;
  let [across, down] = [room, depth];
  if (device === '1440') {
    factor = Math.min(1, room / DESKTOP);
    [across, down] = [Math.round(room / factor), Math.round(depth / factor)];
  } else if (device === '820') {
    factor = Math.min(1, room / TABLET.width);
    framed = factor === 1;
    [across, down] = [TABLET.width, Math.min(TABLET.height, Math.round((framed ? depth - 32 : depth) / factor))];
  } else if (narrowWindow.matches) {
    across = Math.min(room, WIDEST_PHONE);
  } else {
    framed = true;
    [across, down] = [390, Math.min(844, depth - 32)];
  }
  viewport.classList.toggle('device-frame', framed);
  studyFrame.style.width = across + 'px';
  studyFrame.style.height = down + 'px';
  viewport.style.width = across * factor + 'px';
  viewport.style.height = down * factor + 'px';
  studyFrame.style.transform = factor === 1 ? '' : 'scale(' + factor + ')';
  const percent = Math.round(factor * 100);
  scaleLabel.textContent = 'Shown at ' + percent + '%';
  scaleLabel.hidden = percent === 100;
}

function same(key, a, b) {
  if (a == null || b == null) return false;
  return key === 'scale' ? Math.abs(Number(a) - Number(b)) < 0.01 : a === b;
}

function showChoices() {
  const state = {...chosen, ...effective, width: shownWidth()};
  showPalettes(offered, state.theme, state.preset);
  for (const group of settings.querySelectorAll('[data-set]')) {
    const key = group.dataset.set;
    const option = [...group.querySelectorAll('[data-value]')].find(b => same(key, b.dataset.value, state[key]));
    showChoice(group, option?.dataset.value);
  }
  for (const button of settings.querySelectorAll('[data-toggle]')) {
    button.setAttribute('aria-pressed', state[button.dataset.toggle] === toggleValues[button.dataset.toggle][0]);
  }
  stage.classList.toggle('night', state.theme === 'night');
  const notes = [];
  if (state.targets === '1') notes.push(targetsNote(effective, selector.selectedOptions[0].dataset));
  if (state.reader === '1') notes.push('Screen reader: each stop, with what it announces.');
  quickNote.textContent = notes.join(' ');
  quickNote.hidden = notes.length === 0;
}

// What the tap-target overlay judges against. Each look keeps its own floor (Fluent 2 Fluent's 24,
// Expressive Compose's 48, Carbon none); where its touch floor is under 40, turning the overlay on
// is the app asking for larger targets, and the app raises it to 40 by 40 under a finger.
function targetsNote(app, look) {
  const square = n => n + ' × ' + n;
  const rest = 'red is smaller, grey is cut off by its list or panel.';
  if (app?.raised !== '1') return 'Tap targets: green meets ' + floorWords(app, look.tapFloor) + ', ' + rest;
  const own = Number(app.lookTouchFloor)
    ? ', raised from ' + (look.tapFloor ? look.tapFloor + ' ' : '') +
      app.lookTouchFloor + ' × ' + (app.lookTouchFloorHeight ?? app.lookTouchFloor)
    : '; ' + look.name + ' sets no minimum of its own';
  const lead = 'Larger tap targets: 40 by 40 under a finger' + own + '. ';
  if (app.input !== 'pointer') return lead + 'Green meets it, ' + rest;
  if (!Number(app.floor)) return lead + 'A pointer reaches the controls here, at ' + look.name + '’s own sizes.';
  return lead + 'A pointer reaches the controls here: green meets the ' + square(app.floor) + ' pointer minimum, ' + rest;
}

// The floor the app judges its controls against, named by what reaches them here: a pointer's
// on a desktop (with the touch floor beside it), a finger's on a phone or tablet. [name] names
// the look's own floor where it has a source ("Compose's minimum").
function floorWords(app, name) {
  const square = n => n + ' × ' + n;
  if (!app?.floor) return 'the minimum tap target';
  if (app.input === 'pointer') {
    return 'the ' + square(app.floor) + ' pointer minimum' +
      (app.touchFloor ? ' (' + square(app.touchFloor) + ' on touch' + (name ? ', ' + name : '') + ')' : '');
  }
  return 'the ' + square(app.floor) + (app.input === 'touch' ? ' touch' : '') + ' minimum' + (name ? ' (' + name + ')' : '');
}

// The palette row lists the palettes the running edition offers, the look's own first, each with
// the look's colours for it by day or by night (the edition's swatch where the look names none).
// It stays hidden until the edition names them, and empties while another edition loads.
let offered = [];
let shownPalettes = '';
function showPalettes(palettes, theme = 'day', style) {
  const valid = (Array.isArray(palettes) ? palettes : []).filter(p =>
    p && typeof p.id === 'string' && typeof p.name === 'string' && /^#[0-9a-f]{6}$/i.test(p.swatch));
  const appearance = appearanceOptions(selector.selectedOptions[0]);
  const colors = new Map(palettesOf(appearance, style).map(p => [p.id, p]));
  const entries = valid.map(p => p.id === 'preset' ? ownColours(appearance, theme, style)
    : {id: p.id, name: p.name, dots: colors.get(p.id)?.[theme] || [p.swatch]});
  const key = JSON.stringify(entries);
  if (key === shownPalettes) return;
  shownPalettes = key;
  offered = valid;
  fillChoices(accentGroup, entries, ({...chosen, ...effective}).accent);
}

function forget(key) {
  delete chosen[key];
  const address = new URL(location.href);
  address.searchParams.delete(key);
  if (key === 'accent') address.searchParams.delete('palette');
  history.replaceState(history.state, '', address);
}

function remember(changes) {
  const address = new URL(location.href);
  for (const [key, value] of Object.entries(changes)) {
    chosen[key] = value;
    address.searchParams.set(key === 'accent' ? 'palette' : key, value);
    if (key === 'theme') address.searchParams.set('brightness', value);
  }
  if ('lang' in changes) address.searchParams.delete('dir');
  history.replaceState(history.state, '', address);
  fullApp.href = frameUrl(selector.value);
}

function send(changes) {
  if (!effective) {
    Object.assign(pending, changes);
    return;
  }
  studyFrame.contentWindow?.postMessage({type: 'stint-options', params: changes}, location.origin);
}

function choose(key, value) {
  const changes = {[key]: value};
  const appearance = appearanceOptions(selector.selectedOptions[0]);
  const state = {...chosen, ...effective};
  if (key === 'preset') {
    const theme = pairedTheme(appearance, value, state.theme);
    if (theme && theme !== state.theme) changes.theme = theme;
  } else if (key === 'theme') {
    const preset = pairedStyle(appearance, state.preset || 'default', value);
    if (preset !== (state.preset || 'default')) changes.preset = preset;
  }
  remember(changes);
  send(changes);
  showChoices();
}

addEventListener('message', event => {
  if (!sentBy(studyFrame, event)) return;
  const data = event.data;
  if (!data || data.type !== 'stint-settings' || typeof data.params !== 'object') return;
  const next = data.params;
  if (effective) {
    // A change made in the app (its own Settings page) stays in the address.
    const changes = {};
    for (const key of settingKeys) {
      if (key in next && !same(key, next[key], effective[key]) && !same(key, next[key], chosen[key])) changes[key] = next[key];
    }
    if (Object.keys(changes).length) remember(changes);
  }
  effective = next;
  const address = new URL(location.href);
  // The app's open page: another look opens on it, and a link to this page does. The app opens on Today by itself.
  if (typeof data.page === 'string' && data.page !== (params.get('page') ?? 'today')) {
    for (const query of [params, address.searchParams]) {
      if (data.page === 'today') query.delete('page');
      else query.set('page', data.page);
    }
    fullApp.href = frameUrl(selector.value);
  }
  address.searchParams.set('look', selector.value);
  address.searchParams.set('preset', next.preset || 'default');
  address.searchParams.set('palette', next.accent);
  address.searchParams.set('brightness', next.theme);
  history.replaceState(history.state, '', address);
  setLook(selector.value, {}, false);
  const palettes = [...data.palettes];
  // The edition can answer before it names its palettes.
  if (palettes.length && next.preset && next.preset !== 'default') palettes.unshift({id:'preset',name:'Preset colours',swatch:palettes[0].swatch});
  offered = palettes;
  if (Object.keys(pending).length) {
    const changes = pending;
    pending = {};
    send(changes);
  }
  showChoices();
});

function showStudy() {
  const option = selector.selectedOptions[0];
  const available = option.dataset.study === 'true';
  const name = option.dataset.name;
  const id = option.value;
  document.title = 'Stint in ' + name + ' · Flutter Design Systems';
  document.querySelector('#swatch').style.background = option.dataset.swatch;
  document.querySelector('#look-details').href = '../looks/' + id + '/';
  settings.querySelector('.look-name').textContent = name;
  const unavailable = document.querySelector('#unavailable');
  unavailable.querySelector('p').textContent = available ? '' : 'Stint is not available in ' + name + ' yet. Open it in one of these design systems.';
  for (const choice of selector.options) {
    choice.hidden = choice.dataset.study !== 'true' && choice !== option;
  }
  unavailable.hidden = available;
  study.hidden = !available;
  fullApp.hidden = !available;
  settings.querySelector('.settings-body').hidden = !available;
  setLook(id, {...(chosenWidth.wide ? {width: chosenWidth.wide} : {}), ...(chosen.theme ? {theme:chosen.theme} : {})});
  if (!available) {
    studyFrame.removeAttribute('src');
    openLook = null;
    return;
  }
  const density = option.dataset.density !== 'false';
  const densityGroup = settings.querySelector('[data-set="density"]');
  densityGroup.hidden = !density;
  const off = densityGroup.parentElement.querySelector('.seg-off');
  off.textContent = density ? '' : 'One density in ' + name;
  off.hidden = density;
  // Flutter's own libraries have no style presets of ours.
  const appearance = appearanceOptions(option);
  const styles = appearance.styles;
  if (!styles.length && 'preset' in chosen) forget('preset');
  if (chosen.theme) {
    const preset = pairedStyle(appearance, chosen.preset || 'default', chosen.theme);
    if (preset !== (chosen.preset || 'default')) remember({preset});
  }
  const url = frameUrl(id);
  fullApp.href = url;
  studyFrame.title = 'Stint team planner in ' + name;
  sizeStudy();
  // Only a new edition loads the frame; every other change reaches the
  // running app by message.
  if (openLook !== id) {
    openLook = id;
    effective = null;
    offered = [];
    showPalettes([]);
    fillChoices(presetGroup, styles.map(([id, name]) => ({id, name})), chosen.preset || 'default');
    studyFrame.returnFocus = document.activeElement === studyFrame ? null : document.activeElement;
    // The app in a window of its own is on the reader's device.
    const framed = new URL(url);
    framed.searchParams.set('device', deviceName());
    studyFrame.src = framed;
  }
  showChoices();
}

followFrame(studyFrame);
// Screen reader mode opens the app again, with its semantics on or off.
document.addEventListener('reader-mode', () => {
  openLook = null;
  showStudy();
});
new ResizeObserver(sizeStudy).observe(stage);
narrowWindow.addEventListener('change', () => {
  send({device: deviceName()});
  sizeStudy();
  showChoices();
});
selector.value = selectedLook([...selector.options].map(o => o.value), study.dataset.start);
// Palettes belong to a look: another look opens in its own.
selector.addEventListener('change', () => {
  forget('accent');
  forget('preset');
  showStudy();
});
// The style and palette chips come and go with the edition; each group listens once.
for (const group of settings.querySelectorAll('[data-set]')) {
  onChoice(group, value => {
    if (group.dataset.set !== 'width') return choose(group.dataset.set, value);
    if (narrowWindow.matches) {
      chosenWidth.narrow = value;
      history.replaceState({...history.state, narrowWidth: value}, '');
    } else {
      chosenWidth.wide = value;
    }
    send({device: deviceName()});
    showStudy();
  });
}
for (const button of settings.querySelectorAll('[data-toggle]')) {
  button.addEventListener('click', () => {
    const [on, off] = toggleValues[button.dataset.toggle];
    choose(button.dataset.toggle, button.getAttribute('aria-pressed') === 'true' ? off : on);
  });
}
// At 1200 px and wider the settings sit beside the app, with the design-system menu at their
// top. Below, that menu stands beside Customise, which opens the settings as a drawer over the page: the rest of the
// page is inert while it is open, and Esc, the scrim, Close or a swipe to the right close it and return focus.
const scrim = document.querySelector('#scrim');
const customise = document.querySelector('#customise');
const lookMenu = selector.closest('.look-select');
const beside = matchMedia('(min-width: 1200px)');
const outside = document.querySelectorAll('.skip, .mast, #sidebar, .stint-app');

function placeSettings() {
  if (beside.matches) {
    closeSettings(false);
    settings.querySelector('.ds-slot').append(lookMenu);
    settings.removeAttribute('role');
    settings.removeAttribute('aria-modal');
  } else {
    customise.before(lookMenu);
    settings.setAttribute('role', 'dialog');
    settings.setAttribute('aria-modal', 'true');
  }
  sizeStudy();
}

function openSettings() {
  settings.classList.add('open');
  scrim.classList.add('open');
  document.documentElement.classList.add('locked');
  for (const element of outside) element.inert = true;
  customise.setAttribute('aria-expanded', 'true');
  settings.querySelector('#settings-title').focus();
}

function closeSettings(returnFocus = true) {
  if (!settings.classList.contains('open')) return;
  settings.classList.remove('open');
  scrim.classList.remove('open');
  settings.style.transform = '';
  document.documentElement.classList.remove('locked');
  for (const element of outside) element.inert = false;
  customise.setAttribute('aria-expanded', 'false');
  if (returnFocus) customise.focus();
}

customise.addEventListener('click', openSettings);
settings.querySelector('.drawer-close').addEventListener('click', () => closeSettings());
scrim.addEventListener('click', () => closeSettings());
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && settings.classList.contains('open')) {
    event.preventDefault();
    closeSettings();
  }
});
// Tab and Shift+Tab go round the open drawer.
settings.addEventListener('keydown', event => {
  if (event.key !== 'Tab' || !settings.classList.contains('open')) return;
  const stops = [...settings.querySelectorAll('button, select, a[href]')]
    .filter(stop => stop.tabIndex >= 0 && stop.getClientRects().length);
  const first = stops[0];
  const last = stops.at(-1);
  if (event.shiftKey && (document.activeElement === first || document.activeElement.id === 'settings-title')) {
    event.preventDefault();
    last.focus();
  } else if (!event.shiftKey && document.activeElement === last) {
    event.preventDefault();
    first.focus();
  }
});
let swipe = null;
settings.addEventListener('pointerdown', event => {
  if (event.pointerType !== 'mouse' && settings.classList.contains('open')) {
    swipe = {id: event.pointerId, x: event.clientX, y: event.clientY, dx: 0};
  }
});
settings.addEventListener('pointermove', event => {
  if (swipe?.id !== event.pointerId) return;
  const dx = event.clientX - swipe.x;
  if (dx > 8 && dx > Math.abs(event.clientY - swipe.y)) {
    swipe.dx = dx;
    settings.style.transition = 'none';
    settings.style.transform = 'translateX(' + dx + 'px)';
  }
});
function endSwipe(event) {
  if (swipe?.id !== event.pointerId) return;
  const far = swipe.dx > 72;
  swipe = null;
  settings.style.transition = '';
  settings.style.transform = '';
  if (far) closeSettings();
}
settings.addEventListener('pointerup', endSwipe);
settings.addEventListener('pointercancel', endSwipe);
beside.addEventListener('change', placeSettings);
placeSettings();
showStudy();
