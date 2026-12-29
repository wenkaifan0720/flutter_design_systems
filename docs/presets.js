// The Presets page: a filter, a search and light or dark for every picture at once, kept in the address. A preset's own
// page: Stint live in it, and its code to copy.
const lightSwitch = document.querySelector('.light-switch [data-set="theme"]');
const pictures = document.querySelectorAll('.preset-tile img[data-night]');
const dots = document.querySelectorAll('.dots i[data-night]');
let theme = params.get('theme') === 'night' ? 'night' : 'day';

function keep(key, value) {
  const url = new URL(location.href);
  if (value) url.searchParams.set(key, value);
  else url.searchParams.delete(key);
  history.replaceState(history.state, '', lightOrDark(url));
}

function showTheme(value) {
  theme = value;
  if (lightSwitch) showChoice(lightSwitch, theme);
  for (const picture of pictures) picture.src = picture.dataset[theme];
  for (const dot of dots) dot.style.background = dot.dataset[theme];
  // A preset opened from here opens in the same light.
  for (const tile of document.querySelectorAll('.preset-tile')) {
    const url = new URL(tile.href);
    if (theme === 'night') url.searchParams.set('theme', 'night');
    else url.searchParams.delete('theme');
    tile.href = withReaderMode(lightOrDark(url));
  }
}

const find = document.querySelector('#find-preset');
if (find) {
  const filters = [...document.querySelectorAll('.filter')];
  const count = document.querySelector('#preset-count');
  let group = filters.some(f => f.dataset.group === params.get('group')) ? params.get('group') : 'all';
  const show = () => {
    const terms = normalize(find.value).split(/\s+/).filter(Boolean);
    // How many the search finds, in each group and in all.
    const found = {all: 0};
    for (const section of document.querySelectorAll('.preset-group')) {
      found[section.dataset.group] = 0;
      for (const look of section.querySelectorAll('.preset-look')) {
        for (const tile of look.querySelectorAll('.preset-tile')) {
          const words = normalize(tile.dataset.find);
          tile.hidden = !terms.every(term => words.includes(term));
          if (!tile.hidden) {
            found.all++;
            found[section.dataset.group]++;
          }
        }
        look.hidden = !look.querySelector('.preset-tile:not([hidden])');
      }
      section.hidden = (group !== 'all' && group !== section.dataset.group) ||
        !section.querySelector('.preset-look:not([hidden])');
    }
    for (const filter of filters) {
      filter.setAttribute('aria-pressed', String(filter.dataset.group === group));
      filter.querySelector('span').textContent = found[filter.dataset.group];
    }
    const shown = found[group];
    document.querySelector('#no-preset').hidden = shown !== 0;
    count.textContent = shown === 1 ? '1 preset' : shown + ' presets';
    keep('group', group === 'all' ? '' : group);
    keep('q', find.value.trim());
  };
  for (const filter of filters) {
    filter.addEventListener('click', () => {
      group = filter.dataset.group;
      show();
    });
  }
  find.value = params.get('q') || '';
  find.addEventListener('input', show);
  onChoice(lightSwitch, value => {
    showTheme(value);
    keep('theme', value === 'night' ? value : '');
  });
  showTheme(theme);
  show();
}

const live = document.querySelector('.preset-live');
if (live) {
  const frame = live.querySelector('iframe');
  const box = live.querySelector('.preset-frame');
  const stage = live.querySelector('.preset-stage');
  const tools = live.querySelector('.preset-tools');
  const devices = tools.querySelector('[data-set="width"]');
  const phone = drawnPhone(box);
  const keyboard = phoneKeyboard(box, [tools]);
  // Under a finger a field brings up the reader's own keyboard, and the drawn one stays away.
  const mouse = matchMedia('(any-hover: hover)').matches;
  // As tall as a phone may be on a page and still be seen whole.
  const TALLEST = 800;
  const DESKTOP = {width: 1200, height: 820};
  let device = 'phone';
  let opened = '';
  if (live.dataset.only) theme = live.dataset.only;
  // What is changed in the preset: the address keeps it, and the running app follows.
  let changes = params.get('adjust') || '';
  let adjustFrame = 0;
  const adjust = document.querySelector('#adjust') && new AdjustSection(text => {
    changes = text;
    adjustFrame ||= requestAnimationFrame(() => {
      adjustFrame = 0;
      frame.contentWindow.postMessage({type: 'stint-options', params: {adjust: changes}}, location.origin);
      showChanges();
    });
  });
  function showChanges() {
    keep('adjust', changes);
    for (const link of document.querySelectorAll('a[data-stint]')) {
      const url = new URL(link.href);
      if (changes) url.searchParams.set('adjust', changes);
      else url.searchParams.delete('adjust');
      link.href = url;
    }
  }
  adjust?.dock('(max-width: 900px)', () => live.querySelector('.preset-stage'), document.querySelector('.adjust-open'));
  const showAdjust = () => adjust?.show({
    look: live.dataset.look,
    style: live.dataset.style,
    night: theme === 'night' || 'dark' in live.dataset,
    text: changes,
    offered: true,
  });
  showAdjust()?.then(() => {
    if (changes) showChanges();
  });
  const fit = () => {
    const room = stage.clientWidth;
    if (device === 'phone') {
      const depth = phone.depth(room, TALLEST);
      stage.style.height = depth + 'px';
      phone.show(room, depth);
      return;
    }
    phone.hide();
    stage.style.height = '';
    const {width, height} = DESKTOP;
    const scale = Math.min(1, room / width);
    Object.assign(frame.style, {width: width + 'px', height: height + 'px', transform: 'scale(' + scale + ')'});
    Object.assign(box.style, {width: width * scale + 'px', height: height * scale + 'px'});
  };
  const show = () => {
    showChoice(devices, device);
    fit();
    phone.night = theme === 'night' || 'dark' in live.dataset;
    phone.darkFoot = 'darkFoot' in live.dataset;
    const url = examplesOf(live);
    const view = Object.fromEntries(new URLSearchParams(live.dataset.view));
    const settings = {stint: live.dataset.look, preset: live.dataset.style, ...view, theme};
    for (const [key, value] of Object.entries(settings)) url.searchParams.set(key, value);
    if (readerMode) url.searchParams.set('a11y', '1');
    // The running app goes from the one device to the other by itself.
    const now = {device, phone: device === 'phone' ? '1' : '0'};
    if (opened === url.href && box.getAttribute('aria-busy') === 'false') {
      if (device !== 'phone') keyboard.forget();
      frame.contentWindow.postMessage({type: 'stint-options', params: now}, location.origin);
      return;
    }
    opened = url.href;
    phone.forget();
    keyboard.forget();
    box.setAttribute('aria-busy', 'true');
    box.classList.toggle('night', theme === 'night');
    for (const [key, value] of Object.entries({...now, ...(mouse ? {} : {keyboard: 'none'}), ...(changes ? {adjust: changes} : {})})) url.searchParams.set(key, value);
    frame.src = url;
  };
  followFrame(frame);
  addEventListener('message', event => {
    if (event.data?.type === 'stint-ready' && sentBy(frame, event)) box.setAttribute('aria-busy', 'false');
  });
  new ResizeObserver(fit).observe(live);
  onChoice(devices, value => {
    device = value;
    show();
  });
  if (lightSwitch) {
    onChoice(lightSwitch, value => {
      showTheme(value);
      keep('theme', value === 'night' ? value : '');
      showAdjust();
      show();
    });
  }
  document.addEventListener('reader-mode', show);
  // The menu's other pages open in this look and style.
  setLook(live.dataset.look, {preset: live.dataset.style}, false);
  showTheme(theme);
  show();
  for (const button of document.querySelectorAll('[data-copy-preset]')) {
    button.addEventListener('click', async () => {
      const code = document.querySelector('.preset-code code');
      try {
        await navigator.clipboard.writeText(code.textContent + '\n');
        button.textContent = 'Copied';
      } catch {
        const range = document.createRange();
        range.selectNodeContents(code);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.textContent = 'Code selected';
      }
      setTimeout(() => { button.textContent = 'Copy code'; }, 1600);
    });
  }
}
