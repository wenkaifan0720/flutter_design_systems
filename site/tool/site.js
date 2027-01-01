// Every look's styles, palettes and their colours: generate.dart writes them here (lookAppearance in pages.dart).
const lookAppearances = {};
const select = document.querySelector('#look');
const specimens = document.querySelector('#specimens');
const packageLink = document.querySelector('#package-link');
const options = [...select.options];
// The look whose code the page was served with; a look's own page
// (`<slug>/<look>/`) keeps it unless the address names another.
const servedLook = specimens.dataset.look || page.defaultLook;
const variants = new Map([[servedLook, specimens.innerHTML]]);
document.querySelector('#look-pages').hidden = true;
const loadError = document.querySelector('#look-error');
const styleGroup = document.querySelector('.comp-bar [data-set="preset"]');
const paletteGroup = document.querySelector('.comp-bar [data-set="palette"]');
let appearance = {styles: [], colors: []};
let revision = 0;

const look = 'own' in specimens.dataset && !params.has('look') ? servedLook :
  selectedLook(options.map(option => option.value), servedLook);
const state = {
  width: ['390', '1440'].includes(params.get('width')) ? params.get('width') :
    matchMedia('(max-width: 760px)').matches ? '390' : '1440',
  preset: params.get('preset') || 'default',
  palette: params.get('palette') || 'preset',
  theme: (params.get('brightness') || params.get('theme')) === 'night' ? 'night' : 'day',
  dir: params.get('dir') === 'rtl' ? 'rtl' : 'ltr',
  scale: params.get('scale') === '2' ? '2' : '1',
  adjust: params.get('adjust') || '',
};
if (!['adjust', 'preset', 'palette'].some(key => params.has(key))) bringBack(look);

// A look that somebody has changed opens as they left it.
function bringBack(id) {
  const {adjust = '', preset = 'default', accent = 'preset'} = keptAdjust(id) || {};
  Object.assign(state, {adjust, preset, palette: accent});
}

const adjust = new AdjustSection((text, held) => {
  state.adjust = text;
  if (!held) keepAdjust(select.value, {adjust: text, preset: state.preset, accent: state.palette});
  adjustHeld = held;
  adjustFrame ||= requestAnimationFrame(() => {
    adjustFrame = 0;
    // While a slider moves, the examples in sight follow it; the others do once it is let go.
    if (adjustHeld) moveExamples();
    else renderSettings();
  });
});
let adjustFrame = 0;
let adjustHeld = false;
// In a low window the example alone has room above the dock, without its tools.
adjust.dock('(max-width: 760px), (max-height: 760px)', () => specimens.querySelector(innerHeight > 760 ? '.workbench' : '.stage'));

// The address of an example's preview.
function previewOf(example) {
  const target = examplesOf(select.selectedOptions[0]);
  const viewport = example.querySelector('.viewport');
  const query = new URLSearchParams(state);
  if (!state.adjust) query.delete('adjust');
  if (frameHeight(viewport) && viewport.dataset.align !== 'center') query.set('align', 'top');
  if (readerMode) target.searchParams.set('a11y', '1');
  target.hash = '/' + [select.value, page.page, example.dataset.example].join('/') + '?' + query;
  return target;
}

// At phone width a text entry page shows a phone's screen, so a field's touch menu opens below the field as it does on
// a phone.
function frameHeight(viewport) {
  return Math.max(Number(viewport.dataset.height ?? 0), state.width === '390' ? Number(viewport.dataset.phoneHeight ?? 0) : 0);
}

function moveExamples() {
  for (const example of specimens.querySelectorAll('[data-example]')) {
    const iframe = example.querySelector('iframe');
    const {top, bottom} = iframe.getBoundingClientRect();
    if (bottom < 0 || top > innerHeight) continue;
    // The running preview takes a new fragment in place, without a step in the browser's history.
    const target = previewOf(example);
    const running = iframe.contentWindow?.location;
    if (running?.pathname === target.pathname && running.search === target.search) running.replace(target);
  }
}

// The least a desktop's preview is wide: a design system draws a phone's parts under 600. Where its place is narrower it is
// drawn smaller.
const DESKTOP = 680;
const resize = new ResizeObserver(entries => {
  for (const {target} of entries) fit(target);
});

function fit(viewport) {
  const {clientWidth: place, clientHeight: height} = viewport;
  if (!place) return;
  const phone = viewport.classList.contains('phone-frame');
  const width = phone ? place : Math.max(place, DESKTOP);
  const scale = place / width;
  Object.assign(viewport.querySelector('.frame').style, scale === 1 ? {width: '', height: '', transform: ''} :
    {width: width + 'px', height: height / scale + 'px', transform: 'scale(' + scale + ')'});
  viewport.closest('.example').querySelector('.frame-size').textContent =
    '· ' + width + ' px' + (scale === 1 ? '' : ' at ' + Math.round(scale * 100) + '%');
}

function renderSettings() {
  showChoice(styleGroup, state.preset);
  showPresetLink(styleGroup, select.value, appearance, state.preset, state.theme);
  state.palette = fillChoices(paletteGroup, paletteChoices(appearance, state.theme, state.preset), state.palette) ?? state.palette;
  for (const example of specimens.querySelectorAll('[data-example]')) {
    const target = previewOf(example);
    const iframe = example.querySelector('iframe');
    const viewport = example.querySelector('.viewport');
    const phone = state.width === '390';
    const height = frameHeight(viewport);
    viewport.classList.toggle('phone-frame', phone);
    viewport.style.height = height ? (height + (state.scale === '2' ? 160 : 0)) + 'px' : '';
    fit(viewport);
    if (iframe.src !== target.href) iframe.src = target;
    example.querySelector('.open-preview').href = target;
    for (const button of example.querySelectorAll('[data-width]')) {
      const {width, computer} = button.dataset;
      button.setAttribute('aria-pressed', width === state.width && (!computer || computer === computerOf(appearance, state.preset, state.adjust)));
    }
    const settings = {
      theme: [state.theme === 'night', 'Dark', 'Light'],
      dir: [state.dir === 'rtl', 'RTL', 'LTR'],
      scale: [state.scale === '2', '200%', '100%'],
    };
    for (const button of example.querySelectorAll('[data-setting]')) {
      const [active, on, off] = settings[button.dataset.setting];
      button.setAttribute('aria-pressed', active);
      button.querySelector('[data-value]').textContent = active ? on : off;
    }
    example.querySelector('.stage').classList.toggle('night', state.theme === 'night');
    example.querySelector('.stage').classList.toggle('large-type', state.scale === '2');
  }
  setLook(select.value, state);
  adjust.show({look: select.value, style: state.preset, night: isDark(appearance, state.preset, state.theme),
    text: state.adjust, offered: appearance.adjust, on: {component: page.page, phone: state.width === '390'}});
}

async function renderLook(id) {
  const request = ++revision;
  select.value = id;
  loadError.hidden = true;
  specimens.setAttribute('aria-busy', 'true');
  if (!variants.has(id)) {
    try {
      const response = await fetch(page.root + page.page + '/parts/' + id + '.html', {cache: 'no-cache'});
      if (!response.ok) throw new Error(String(response.status));
      variants.set(id, await response.text());
    } catch {
      if (request !== revision) return;
      loadError.querySelector('p').textContent = 'The ' + select.selectedOptions[0].text + ' example could not load.';
      loadError.hidden = false;
      specimens.hidden = true;
      specimens.removeAttribute('aria-busy');
      return;
    }
  }
  if (request !== revision) return;
  resize.disconnect();
  specimens.hidden = false;
  const next = document.createElement('template');
  next.innerHTML = variants.get(id);
  const existing = [...specimens.querySelectorAll('.example')];
  const incoming = [...next.content.querySelectorAll('.example')];
  // Some looks leave an example out, or list another widget's parameters too.
  const rest = '.without, .reference';
  const [kept, coming] = [specimens, next.content].map(part => part.querySelectorAll(rest));
  if (existing.length && existing.length === incoming.length && kept.length === coming.length &&
      existing.every((entry, i) => entry.dataset.example === incoming[i].dataset.example)) {
    // Keep the mounted Flutter view. Its fragment loads the next deferred
    // library (a look of another build loads that build in the same frame)
    // while the page replaces the corresponding source and API.
    existing.forEach((entry, i) => {
      entry.querySelector('.keyboard-note').replaceWith(incoming[i].querySelector('.keyboard-note'));
      entry.querySelector('.source').replaceChildren(...incoming[i].querySelector('.source').childNodes);
      entry.querySelector('iframe').title = incoming[i].querySelector('iframe').title;
      // A look's frame may have its own height (lookPreviewHeights, examplePreviewHeights); renderSettings reads it below.
      const [viewport, from] = [entry, incoming[i]].map(example => example.querySelector('.viewport'));
      for (const key of ['height', 'phoneHeight']) {
        if (from.dataset[key]) viewport.dataset[key] = from.dataset[key];
        else delete viewport.dataset[key];
      }
    });
    kept.forEach((entry, i) => entry.replaceWith(coming[i]));
  } else {
    specimens.replaceChildren(next.content);
  }
  specimens.removeAttribute('aria-busy');
  const option = select.selectedOptions[0];
  document.title = document.querySelector('h1').textContent + ' in ' + option.dataset.name + ' · Flutter Design Systems';
  document.querySelector('#swatch').style.background = option.dataset.swatch;
  appearance = appearanceOptions(option, lookAppearances);
  state.preset = pairedStyle(appearance, styleNow(appearance, state.preset), state.theme);
  state.preset = fillChoices(styleGroup, appearance.styles.map(([id, name]) => ({id, name})), state.preset) ?? state.preset;
  packageLink.href = 'https://pub.dev/packages/' + option.dataset.package;
  packageLink.setAttribute('aria-label', option.dataset.name + ' on pub.dev');
  for (const viewport of specimens.querySelectorAll('.viewport')) {
    const iframe = viewport.querySelector('iframe');
    followFrame(iframe);
    iframe.returnFocus = document.activeElement === iframe ? null : document.activeElement;
    resize.observe(viewport);
  }
  document.querySelector('#look-details').href = page.root + 'looks/' + id + '/';
  showText(id);
  renderSettings();
}

function activateTab(tab) {
  for (const item of tab.parentElement.querySelectorAll('[role="tab"]')) {
    const active = item === tab;
    item.setAttribute('aria-selected', active);
    item.tabIndex = active ? 0 : -1;
    const panel = document.getElementById(item.getAttribute('aria-controls'));
    panel.hidden = !active;
  }
}

specimens.addEventListener('keydown', event => {
  if (!event.target.matches('.example-tabs [role="tab"]')) return;
  const tabs = [...event.target.parentElement.querySelectorAll('[role="tab"]')];
  const index = tabs.indexOf(event.target);
  let next;
  switch (event.key) {
    case 'ArrowRight': next = (index + 1) % tabs.length; break;
    case 'ArrowLeft': next = (index - 1 + tabs.length) % tabs.length; break;
    case 'Home': next = 0; break;
    case 'End': next = tabs.length - 1; break;
    default: return;
  }
  event.preventDefault();
  activateTab(tabs[next]);
  tabs[next].focus();
});

specimens.addEventListener('click', async event => {
  const button = event.target.closest('button');
  if (!button) return;
  if (button.matches('.example-tabs [role="tab"]')) {
    activateTab(button);
    return;
  }
  if (button.classList.contains('copy')) {
    const code = button.closest('.source').querySelector('code');
    try {
      await navigator.clipboard.writeText(code.textContent);
      button.textContent = 'Copied';
    } catch {
      const range = document.createRange();
      range.selectNodeContents(code);
      const selection = getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      button.textContent = 'Code selected';
    }
    return;
  }
  if (button.dataset.width) state.width = button.dataset.width;
  if (button.dataset.computer) {
    state.adjust = withComputer(appearance, state.preset, state.adjust, button.dataset.computer);
    keepAdjust(select.value, {adjust: state.adjust, preset: state.preset, accent: state.palette});
  }
  switch (button.dataset.setting) {
    case 'theme':
      state.theme = state.theme === 'day' ? 'night' : 'day';
      state.preset = pairedStyle(appearance, state.preset, state.theme);
      break;
    case 'dir': state.dir = state.dir === 'ltr' ? 'rtl' : 'ltr'; break;
    case 'scale': state.scale = state.scale === '1' ? '2' : '1'; break;
  }
  renderSettings();
});
loadError.querySelector('button').addEventListener('click', () => renderLook(select.value));
select.addEventListener('change', () => {
  bringBack(select.value);
  renderLook(select.value);
});
for (const [group, key] of [[styleGroup, 'preset'], [paletteGroup, 'palette']]) {
  onChoice(group, value => {
    state[key] = value;
    if (key === 'preset') {
      state.theme = pairedTheme(appearance, value, state.theme);
      // A style brings its own settings.
      if (state.adjust) {
        state.adjust = computerAlone(state.adjust);
        keepAdjust(select.value, {adjust: state.adjust, preset: value, accent: state.palette});
      }
    }
    renderSettings();
  });
}
// Screen reader mode opens each preview again, with its semantics on or off.
document.addEventListener('reader-mode', renderSettings);
renderLook(look);
