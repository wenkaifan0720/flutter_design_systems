const page = document.body.dataset;
const params = new URLSearchParams(location.search);
// An address says light or dark. The pages and the apps hold day and night, which older addresses say as well.
const inAddress = {day: 'light', night: 'dark'};
for (const key of ['theme', 'brightness']) {
  for (const [held, said] of Object.entries(inAddress)) if (params.get(key) === said) params.set(key, held);
}
function lightOrDark(url) {
  for (const key of ['theme', 'brightness']) {
    const said = inAddress[url.searchParams.get(key)];
    if (said) url.searchParams.set(key, said);
  }
  return url;
}

// Screen reader mode. A preview, like any Flutter web app, builds no accessibility tree until a screen reader asks for
// one with Flutter's own "Enable accessibility" button, so a click or a touch reaches it as it reaches an app. This
// mode asks every preview and Stint for the tree up front (?a11y=1 in each frame's address). The choice stays in the
// page's address and in every link to another page of the site.
let readerMode = params.get('a11y') === '1';
const siteRoot = new URL(page.root || './', location.href);
const readerButton = document.querySelector('.reader-mode');

// [url] with the reader mode's ?a11y=1, or without it.
function withReaderMode(url) {
  const target = new URL(url, location.href);
  if (readerMode) target.searchParams.set('a11y', '1');
  else target.searchParams.delete('a11y');
  return target;
}

function carryReaderMode(link) {
  if (!link.getAttribute('href') || link.getAttribute('href').startsWith('#')) return;
  const target = new URL(link.href);
  if (target.origin !== location.origin || !target.pathname.startsWith(siteRoot.pathname) || target.pathname.endsWith('.md')) return;
  const next = withReaderMode(target).href;
  if (link.href !== next) link.href = next;
}

function setReaderMode(on) {
  readerMode = on;
  readerButton?.setAttribute('aria-pressed', on);
  history.replaceState(history.state, '', withReaderMode(location.href));
  for (const link of document.querySelectorAll('a[href]')) carryReaderMode(link);
  document.dispatchEvent(new CustomEvent('reader-mode'));
}

readerButton?.setAttribute('aria-pressed', readerMode);
readerButton?.addEventListener('click', () => setReaderMode(!readerMode));
// Links a page writes later (a look's pages, Stint's) take the mode as they are followed or copied.
for (const type of ['click', 'auxclick', 'contextmenu']) {
  document.addEventListener(type, event => {
    const link = event.target.closest?.('a[href]');
    if (link) carryReaderMode(link);
  }, true);
}

// The build that runs a look's previews and its Stint, by the look's option in the picker: most share one, and a look
// that needs WebAssembly has its own.
// The address names the build this page was made with (build.sh writes it into the page), so a browser that kept the
// app of an earlier one doesn't show that.
function examplesOf(option) {
  const app = new URL((option.dataset.examples || 'examples') + '/', siteRoot);
  if (page.build) app.searchParams.set('v', page.build);
  return app;
}

// Whether [event] is a message from the app in [frame]. WebKit gives this page itself as the source of a message that
// WebAssembly sends.
function sentBy(frame, event) {
  return event.origin === location.origin && [frame.contentWindow, window].includes(event.source);
}

function selectedLook(ids, fallback) {
  let stored;
  try { stored = localStorage.getItem('flutter-design-systems.look'); } catch {}
  return [params.get('look'), stored].find(id => ids.includes(id)) || fallback;
}

function setLook(id, settings = {}, updateAddress = true) {
  const address = new URL(location.href);
  if (settings.theme) address.searchParams.set('brightness', settings.theme);
  address.searchParams.set('look', id);
  for (const [key, value] of Object.entries(settings)) address.searchParams.set(key, value);
  if (!address.searchParams.get('adjust')) address.searchParams.delete('adjust');
  lightOrDark(address);
  if (updateAddress) history.replaceState(history.state, '', address);
  try { localStorage.setItem('flutter-design-systems.look', id); } catch {}
  for (const link of document.querySelectorAll('a[data-component], a[data-follow-look]')) {
    const target = new URL(link.href);
    for (const key of ['look', 'preset', 'palette', 'brightness', 'width', 'theme', 'dir', 'scale']) {
      if (address.searchParams.has(key)) target.searchParams.set(key, address.searchParams.get(key));
    }
    // What was changed belongs to this look and style: another choice takes it out of the links again.
    if (address.searchParams.has('adjust')) target.searchParams.set('adjust', address.searchParams.get('adjust'));
    else target.searchParams.delete('adjust');
    link.href = target;
    carryReaderMode(link);
  }
}
for (const link of document.querySelectorAll('a[href]')) carryReaderMode(link);
if (page.fixedLook) {
  setLook(page.fixedLook, {}, false);
  // A guide has no picker.
  const directory = document.querySelector('#look-directory');
  directory?.addEventListener('change', () => {
    const target = new URL('../' + directory.value + '/', location.href);
    const brightness = new URL(location.href).searchParams.get('brightness');
    if (brightness) target.searchParams.set('brightness', brightness);
    location.assign(withReaderMode(target));
  });
}
else if (page.page === 'home') {
  const id = selectedLook([...document.querySelectorAll('[data-look-id]')].map(a => a.dataset.lookId), null);
  if (id) setLook(id, {}, false);
}

// A command to run: Copy takes the line before the button, or marks it where the clipboard is closed.
for (const button of document.querySelectorAll('.pub-add .copy')) {
  button.addEventListener('click', async () => {
    const line = button.previousElementSibling;
    try {
      await navigator.clipboard.writeText(line.textContent);
      button.textContent = 'Copied';
    } catch {
      const range = document.createRange();
      range.selectNodeContents(line);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
      button.textContent = 'Selected';
    }
  });
}

// Copy page: the page as text, for a note or a coding agent. The link beside it leads to that text, and a page whose look
// can be chosen keeps it on the chosen look's (showText).
const copyPage = document.querySelector('.copy-page');
const textLink = document.querySelector('#page-text');
function showText(look) {
  textLink.href = page.root + (page.page === 'home' ? 'index' : page.page) + '/' + look + '.md';
}
let copied;
copyPage?.addEventListener('click', async () => {
  const text = fetch(textLink.href).then(response => {
    if (!response.ok) throw new Error(String(response.status));
    return response.text();
  });
  try {
    // Safari lets a page write only as it is pressed, so the clipboard gets the text as a promise.
    if (window.ClipboardItem) {
      const plain = text.then(words => new Blob([words], {type: 'text/plain'}));
      await navigator.clipboard.write([new ClipboardItem({'text/plain': plain})]);
    } else {
      await navigator.clipboard.writeText(await text);
    }
  } catch {
    location.assign(textLink.href);
    return;
  }
  const status = document.querySelector('.page-text [role="status"]');
  copyPage.classList.add('copied');
  status.textContent = 'Copied';
  clearTimeout(copied);
  copied = setTimeout(() => {
    copyPage.classList.remove('copied');
    status.textContent = '';
  }, 2000);
});

// The directory stands beside the page where there is room, and opens over it from the header's Menu button in a narrow
// window. The page behind it is inert until it closes. Stint has it in a phone's width only.
const menuButton = document.querySelector('.menu-button');
const sidebar = document.querySelector('#sidebar');
const search = sidebar.querySelector('input');
const narrowPage = matchMedia(page.page === 'stint' ? '(max-width: 699px)' : '(max-width: 760px)');
function openNav(open) {
  menuButton.setAttribute('aria-expanded', open);
  sidebar.classList.toggle('open', open);
  document.documentElement.classList.toggle('locked', open);
  for (const element of document.querySelectorAll('main, .foot')) element.inert = open;
}
menuButton.addEventListener('click', () => {
  const open = menuButton.getAttribute('aria-expanded') === 'false';
  openNav(open);
  // A finger that opened the menu wants to see it, not a keyboard over half of it.
  if (open && !matchMedia('(pointer: coarse)').matches) search.focus();
});
document.addEventListener('pointerdown', event => {
  if (sidebar.classList.contains('open') && !event.target.closest('#sidebar, .mast')) openNav(false);
});
narrowPage.addEventListener('change', () => openNav(false));
const list = document.querySelector('#directory-links');
const countLabel = document.querySelector('#search-count');
const normalize = value => value.toLowerCase().replace(/[-_/]+/g, ' ').trim();
function filterDirectory() {
  const terms = normalize(search.value).split(/\s+/).filter(Boolean);
  let matches = 0;
  for (const group of list.querySelectorAll('.nav-group')) {
    let count = 0;
    for (const link of group.querySelectorAll('a')) {
      const part = link.closest('.nav-part')?.querySelector('h4').textContent || '';
      const name = normalize([group.querySelector('h3').textContent, part, link.textContent].join(' '));
      link.hidden = !terms.every(term => name.includes(term)) || (link.matches('.in-menu') && !narrowPage.matches);
      if (!link.hidden) count++;
    }
    for (const part of group.querySelectorAll('.nav-part')) part.hidden = !part.querySelector('a:not([hidden])');
    group.hidden = count === 0;
    matches += count;
  }
  document.querySelector('#empty').hidden = matches !== 0;
  countLabel.textContent = terms.length ? matches + (matches === 1 ? ' matching page' : ' matching pages') : '';
  list.scrollTop = 0;
}
search.addEventListener('input', filterDirectory);
search.addEventListener('keydown', event => {
  const first = list.querySelector('a:not([hidden])');
  if (first && event.key === 'ArrowDown') {
    event.preventDefault();
    first.focus();
  } else if (first && event.key === 'Enter' && search.value.trim()) {
    event.preventDefault();
    first.click();
  }
});
function handleShortcut(event) {
  if (event.defaultPrevented || event.altKey || event.metaKey || event.ctrlKey) return;
  if (event.key === '/' && (page.page !== 'stint' || narrowPage.matches) && !event.target.isContentEditable &&
      !['INPUT', 'SELECT', 'TEXTAREA'].includes(event.target.tagName)) {
    event.preventDefault();
    if (narrowPage.matches) openNav(true);
    search.focus();
    search.select();
  } else if (event.key === 'Escape' && event.target === search && search.value) {
    event.preventDefault();
    search.value = '';
    filterDirectory();
  } else if (event.key === 'Escape' && sidebar.classList.contains('open')) {
    openNav(false);
    menuButton.focus();
  }
}
const currentLink = list.querySelector('[aria-current="page"]');
if (currentLink && list.clientHeight) {
  const delta = currentLink.getBoundingClientRect().top - list.getBoundingClientRect().top;
  if (delta > list.clientHeight - 32) {
    list.scrollTop += delta - list.clientHeight / 2;
    // The list starts with a whole name.
    const top = list.getBoundingClientRect().top + 4;
    const first = [...list.querySelectorAll('a')].find(link => link.getBoundingClientRect().top >= top);
    list.scrollTop += first.getBoundingClientRect().top - top;
  }
}
if (page.page === '404') document.querySelector('.skip').href = location.pathname + location.search + '#main';
document.addEventListener('keydown', handleShortcut);

// Flutter's initial Navigator focuses its view as it mounts. Preserve the
// reader's place in the documentation until they enter a preview themselves.
let lastTab = -Infinity;
document.addEventListener('keydown', event => { if (event.key === 'Tab') lastTab = performance.now(); }, true);

function followFrame(iframe) {
  if (iframe.dataset.observed) return;
  iframe.dataset.observed = 'true';
  iframe.addEventListener('load', () => {
    const doc = iframe.contentDocument;
    if (!doc) return;
    doc.addEventListener('pointerdown', () => { iframe.returnFocus = null; }, true);
    doc.addEventListener('keydown', event => {
      iframe.returnFocus = null;
      handleShortcut(event);
    }, true);
    const restore = () => requestAnimationFrame(() => {
      if (!iframe.returnFocus || document.activeElement !== iframe) return;
      // The visitor tabbed in: the preview keeps the focus.
      if (performance.now() - lastTab < 1000) { iframe.returnFocus = null; return; }
      const active = doc.activeElement;
      // As a route appears, Flutter's web engine focuses its first text field, which would take the page's keys
      // (PageDown, Space, typing) until the visitor clicks elsewhere.
      if (active?.matches('input, textarea')) active.blur();
      else if (active?.tagName !== 'FLUTTER-VIEW') return;
      iframe.returnFocus.focus({preventScroll: true});
    });
    doc.addEventListener('focusin', restore, true);
    new MutationObserver(restore).observe(doc.head, {childList: true, subtree: true, characterData: true});
    iframe.contentWindow.addEventListener('flutter-first-frame', restore, {once: true});
  });
}

// The link beside a row of Style chips, to the page of the chosen style.
function showPresetLink(row, look, appearance, style, theme) {
  const link = row.parentElement.querySelector('.preset-link');
  const name = appearance.styles.find(([id]) => id === style)?.[1];
  if (!name) return;
  const url = new URL(page.root + 'presets/' + look + '/' + style + '/', location.href);
  if (theme === 'night') url.searchParams.set('theme', theme);
  link.href = withReaderMode(lightOrDark(url));
  link.textContent = 'About ' + (name === 'Default' ? 'the default style' : name);
}

// A look's style presets and palettes. Flutter's own libraries have no presets. The page's own look has them in its
// option, the others in [all], the table of a script whose page can change the look. A browser may hold a page of one
// build and a script of another: a look without either has no rows of chips.
function appearanceOptions(option, all = {}) {
  const own = option.dataset;
  const part = own.styles || own.palettes ? name => own[name] && JSON.parse(own[name]) :
    name => all[option.value]?.[name];
  const colors = part('palettes') || [];
  const styles = Object.entries(part('styles') || {});
  return {
    styles,
    palettes: styles.length ? [['preset','Preset colours'], ...colors.map(p => [p.id, p.name])] : [],
    colors,
    stylePalettes: part('stylePalettes') || {},
    styleColours: part('styleColours') || {},
    adjust: Boolean(part('adjust')),
    computers: part('computers'),
    pairs: part('stylePairs') || {},
    dark: part('stylesDark') || [],
    darkFoot: part('stylesDarkFoot') || [],
    alike: part('stylesAlike') || [],
    renamed: part('renamedStyles') || {},
  };
}

// Whether a look is dark in a style: in dark mode, and in light mode too in one that is dark by nature, as Keycap's
// Arcade.
function isDark(appearance, style, theme) {
  return theme === 'night' || appearance.dark.includes(style);
}

// What a style is called now: an address may still name it as it was.
function styleNow(appearance, style) {
  return appearance.renamed?.[style] ?? style;
}

// Carbon's themes come in pairs, one by day and one by night (White with Gray 100, Gray 10 with
// Gray 90). Choosing one shows it in its own brightness; the other brightness shows its pair.
function pairedTheme(appearance, style, theme) {
  return appearance.pairs?.[style]?.[0] || theme;
}

function pairedStyle(appearance, style, theme) {
  const pair = appearance.pairs?.[style];
  return pair && pair[0] !== theme ? pair[1] : style;
}

// The palette chips for a look with presets: the chosen style's own colours first, then each
// palette's colours by day or by night. In a look with one style the first palette is its own.
// Flutter's own libraries have none.
function paletteChoices(appearance, theme, style) {
  if (!appearance.styles.length) return [];
  const palettes = palettesOf(appearance, style).map(p => ({id: p.id, name: p.name, dots: p[theme] || p.day}));
  return appearance.styles.length > 1 ? [ownColours(appearance, theme, style), ...palettes] : palettes;
}

// The palettes a style offers beside its own colours: those drawn for it alone, else the look's.
function palettesOf(appearance, style) {
  return appearance.stylePalettes?.[style] || appearance.colors;
}

// The "Preset colours" chip: the style's own colours, read from its theme when the site was built
// (an outline where the build named none).
function ownColours(appearance, theme, style) {
  const dots = appearance.styleColours?.[style]?.[theme];
  return dots ? {id: 'preset', name: 'Preset colours', dots} : {id: 'preset', name: 'Preset colours', own: true};
}

// One choice among several, drawn as chips or segments: a radiogroup with one tab stop, at the
// chosen option. Arrow keys move and choose, wrapping at the ends; Home and End go to the ends.
function showChoice(group, value) {
  const options = [...group.querySelectorAll('[role="radio"]')];
  const chosen = options.find(option => option.dataset.value === value);
  for (const option of options) {
    option.setAttribute('aria-checked', option === chosen);
    option.tabIndex = option === (chosen || options.find(o => !o.hidden)) ? 0 : -1;
  }
}

function onChoice(group, choose) {
  group.addEventListener('click', event => {
    const option = event.target.closest('[role="radio"]');
    if (option && group.contains(option)) choose(option.dataset.value);
  });
  group.addEventListener('keydown', event => {
    const options = [...group.querySelectorAll('[role="radio"]')].filter(o => !o.hidden);
    let index = options.indexOf(event.target.closest('[role="radio"]'));
    if (index < 0) return;
    switch (event.key) {
      case 'ArrowRight': case 'ArrowDown': index = (index + 1) % options.length; break;
      case 'ArrowLeft': case 'ArrowUp': index = (index - 1 + options.length) % options.length; break;
      case 'Home': index = 0; break;
      case 'End': index = options.length - 1; break;
      default: return;
    }
    event.preventDefault();
    options[index].focus();
    choose(options[index].dataset.value);
  });
}

// Fills a row of chips from {id, name, dots, own} entries and returns the chosen id; with fewer
// than two there is nothing to choose, and the row is hidden. Focus inside the row stays on the same choice.
function fillChoices(group, entries, selected) {
  const focused = group.contains(document.activeElement) ? document.activeElement.dataset.value : null;
  group.replaceChildren(...entries.map(entry => {
    const chip = document.createElement('button');
    chip.type = 'button';
    chip.className = 'chip';
    chip.setAttribute('role', 'radio');
    chip.dataset.value = entry.id;
    if (entry.dots || entry.own) {
      const mark = document.createElement('span');
      mark.className = entry.own ? 'own-colours' : 'dots';
      mark.setAttribute('aria-hidden', 'true');
      for (const color of entry.dots || []) {
        const dot = document.createElement('i');
        dot.style.background = color;
        mark.append(dot);
      }
      chip.append(mark);
    }
    const name = document.createElement('span');
    name.className = 'lbl';
    name.dataset.t = entry.name;
    name.textContent = entry.name;
    chip.append(name);
    return chip;
  }));
  group.closest('.prow, .sgroup').hidden = entries.length < 2;
  const value = entries.some(entry => entry.id === selected) ? selected : entries[0]?.id;
  showChoice(group, value);
  if (focused) group.querySelector('[data-value="' + CSS.escape(focused) + '"]')?.focus({preventScroll: true});
  return value;
}

// Safari keeps the pages one has left, so that Back is at once, and with each its apps. After some ten of them it has no
// memory for another app, which then can't start. So the apps go as their page is left, and the page loads anew if one
// comes back to it.
if (navigator.vendor.startsWith('Apple')) {
  addEventListener('pagehide', () => {
    for (const frame of document.querySelectorAll('iframe')) frame.remove();
  });
  addEventListener('pageshow', event => {
    if (event.persisted) location.reload();
  });
}
