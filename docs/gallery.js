const directory = document.querySelector('#look-directory');
const id = directory.value;
const appearance = appearanceOptions(directory.selectedOptions[0]);
const styleGroup = document.querySelector('#styles [data-set="preset"]');
const paletteGroup = document.querySelector('#styles [data-set="palette"]');
const modeGroup = document.querySelector('#styles [data-set="brightness"]');
const pairs = [...document.querySelectorAll('.mini-app iframe')];
const boxOf = frame => frame.closest('.mini-app');
const credits = [...document.querySelectorAll('.style-credits li')];
const phones = new Map(pairs.map(frame => [boxOf(frame).parentElement, drawnPhone(boxOf(frame))]));
// Beside the default first stands a style that one can tell from it there.
const others = appearance.styles.slice(1).map(([id]) => id);
const first = others.find(id => !appearance.alike.includes(id)) || others[0];
const chosen = {
  preset: fillChoices(styleGroup, appearance.styles.map(([id, name]) => ({id, name})),
    styleNow(appearance, params.get('preset')) || first),
  palette: params.get('palette'),
  theme: (params.get('brightness') || params.get('theme')) === 'night' ? 'night' : 'day',
};
chosen.preset = pairedStyle(appearance, chosen.preset, chosen.theme);

function showGallery() {
  chosen.palette = fillChoices(paletteGroup, paletteChoices(appearance, chosen.theme, chosen.preset), chosen.palette);
  showChoice(styleGroup, chosen.preset);
  showPresetLink(styleGroup, id, appearance, chosen.preset, chosen.theme);
  showChoice(modeGroup, chosen.theme);
  const {preset, palette, theme} = chosen;
  const options = {look:id, preset, palette, theme, brightness:theme};
  setLook(id, options);
  document.querySelector('#preset-name').textContent = appearance.styles.find(([id]) => id === preset)[1];
  for (const credit of credits) credit.hidden = credit.dataset.style !== preset;
  const app = new URL('../../stint/', location.href);
  app.search = new URLSearchParams(options);
  document.querySelector('#gallery-stint').href = withReaderMode(lightOrDark(app));
  for (const [index, frame] of pairs.entries()) {
    const url = examplesOf(directory.selectedOptions[0]);
    const settings = {stint:id, preset:index ? preset : 'default', palette, theme};
    const box = boxOf(frame);
    Object.assign(settings, Object.fromEntries(new URLSearchParams(box.dataset.view)), {device: 'phone', phone: '1', keyboard: 'none'});
    for (const [key, value] of Object.entries(settings)) url.searchParams.set(key, value);
    if (readerMode) url.searchParams.set('a11y', '1');
    if (frame.src !== url.href) {
      const phone = phones.get(box.parentElement);
      phone.forget();
      phone.night = isDark(appearance, settings.preset, theme);
      phone.darkFoot = appearance.darkFoot.includes(settings.preset);
      box.setAttribute('aria-busy', 'true');
      frame.inert = true;
      box.classList.toggle('night', theme === 'night');
      frame.src = url;
    }
  }
  document.querySelector('#preset-code').replaceChildren(
    document.querySelector('template[data-sample="' + preset + '/' + palette + '"]').content.cloneNode(true));
  const recipe = [...document.querySelectorAll('template[data-recipe]')].find(el => el.dataset.recipe === preset);
  document.querySelector('#style-recipe').hidden = !recipe;
  document.querySelector('#selected-recipe').textContent = recipe?.content.textContent || '';
  const swatches = document.querySelector('#palette-swatches');
  swatches.replaceChildren(...palettesOf(appearance, preset).map(color => {
    const button = document.createElement('button');
    button.type = 'button';
    button.setAttribute('aria-pressed', String(color.id === palette));
    const strip = document.createElement('span');
    strip.className = 'color-strip';
    for (const hex of color[theme]) {
      const dot = document.createElement('i');
      dot.style.background = hex;
      strip.append(dot);
    }
    button.append(strip, color.name);
    button.addEventListener('click', () => {
      chosen.palette = color.id;
      showGallery();
    });
    return button;
  }));
}

// A ready message from the previous selection can arrive after the next
// Flutter view has started. Reveal only the requested edition and style.
addEventListener('message', event => {
  if (event.data?.type !== 'stint-ready') return;
  const frame = pairs.find(item => item.inert && item.src === event.data.href && sentBy(item, event));
  if (!frame) return;
  frame.inert = false;
  boxOf(frame).setAttribute('aria-busy', 'false');
});

for (const [group, key] of [[styleGroup, 'preset'], [paletteGroup, 'palette'], [modeGroup, 'theme']]) {
  onChoice(group, value => {
    chosen[key] = value;
    if (key === 'preset') chosen.theme = pairedTheme(appearance, value, chosen.theme);
    if (key === 'theme') chosen.preset = pairedStyle(appearance, chosen.preset, value);
    showGallery();
  });
}
// Each phone whole, as large as its place is wide and as a page can show.
const TALLEST = 800;
const resize = new ResizeObserver(entries => {
  for (const {target, contentRect: {width}} of entries) {
    if (!width) continue;
    const phone = phones.get(target);
    const depth = phone.depth(width, TALLEST);
    target.style.height = depth + 'px';
    phone.show(width, depth);
  }
});
for (const place of phones.keys()) resize.observe(place);
document.querySelector('[data-copy-palette]')?.addEventListener('click', async event => {
  const code = document.querySelector('#all-palette-code');
  try {
    await navigator.clipboard.writeText(code.textContent);
    event.target.textContent = 'Copied';
  } catch {
    const range = document.createRange();
    range.selectNodeContents(code);
    getSelection().removeAllRanges();
    getSelection().addRange(range);
    event.target.textContent = 'Code selected';
  }
});
// Screen reader mode opens both apps again, with their semantics on or off.
document.addEventListener('reader-mode', showGallery);
showGallery();
