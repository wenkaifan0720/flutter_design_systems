// The Adjust section of Stint, a component's page and a preset's page: a look's own settings as sliders, switches and
// choices. The build writes them and each style's own values into adjust/<look>.json, from the same list the running app
// reads (tool/adjust.dart).

// A look's settings, or null where it has none.
const adjustFiles = new Map();
function adjustFile(name) {
  if (!adjustFiles.has(name)) {
    const loading = fetch(page.root + 'adjust/' + name + '.json', {cache: 'no-cache'}).then(response => {
      if (!response.ok) throw new Error(String(response.status));
      return response.json();
    });
    loading.catch(() => adjustFiles.delete(name));
    adjustFiles.set(name, loading);
  }
  return adjustFiles.get(name);
}

// What was changed, in an address: corner-12_wobble-40.
function readAdjust(text) {
  const values = new Map();
  for (const part of (text || '').split('_')) {
    const at = part.indexOf('-');
    if (at > 0) values.set(part.slice(0, at), part.slice(at + 1));
  }
  return values;
}
const writeAdjust = values => [...values].map(([id, value]) => id + '-' + value).join('_');

// Which design for a computer is shown of a look that has several, as Fluent for the web and for Windows: the one that
// [text], what was changed, names, else the [style]'s own. They stand among the devices of a page, not under Adjust.
function computerOf({computers}, style, text) {
  if (!computers) return;
  const chosen = readAdjust(text).get('device');
  return computers.names[chosen] ? chosen : computers.own[style] ?? Object.keys(computers.names)[0];
}

// [text] with [computer] chosen.
function withComputer(appearance, style, text, computer) {
  const values = readAdjust(text);
  values.delete('device');
  if (computer !== computerOf(appearance, style)) values.set('device', computer);
  return writeAdjust(values);
}

// What another style, which brings its own settings, leaves of [text].
function computerAlone(text) {
  const computer = readAdjust(text).get('device');
  return computer ? 'device-' + computer : '';
}

// What somebody made of each look, kept for when they come back to it: the style, the palette and what was changed.
const adjustKey = 'flutter-design-systems.adjust';
function keptAdjust(look) {
  try { return JSON.parse(localStorage.getItem(adjustKey))?.[look]; } catch {}
}
function keepAdjust(look, made) {
  try {
    const all = JSON.parse(localStorage.getItem(adjustKey)) || {};
    if (made.adjust) all[look] = made;
    else delete all[look];
    localStorage.setItem(adjustKey, JSON.stringify(all));
  } catch {}
}

function element(tag, className = '', text = '') {
  const made = document.createElement(tag);
  if (className) made.className = className;
  if (text) made.textContent = text;
  return made;
}

// The section on a page. [told] is called with what is changed, as an address writes it, and whether a slider is still
// held.
class AdjustSection {
  constructor(told) {
    this.root = document.querySelector('#adjust');
    this.rows = this.root.querySelector('.adjust-rows');
    this.reset = this.root.querySelector('.adjust-reset');
    this.count = this.root.querySelector('.adjust-count');
    this.told = told;
    this.values = new Map();
    // What has been changed since the section was built.
    this.stay = new Set();
    this.reset.addEventListener('click', () => {
      // The button goes with what it undoes: the focus stays in the section.
      const next = this.root.querySelector('summary, input, .toggle, [role="radio"][tabindex="0"]');
      this.values = readAdjust(computerAlone(writeAdjust(this.values)));
      this.stay.clear();
      told(writeAdjust(this.values), false);
      this.draw();
      next?.focus();
    });
  }

  // Shows the settings of [look] in [style], with [text] changed. A look without settings of its own is not [offered]. On
  // a component's page [on] says which one it is, and whether it is shown on a phone: only what is seen there stands in
  // the section.
  async show({look, style, night, text = '', offered, on = null}) {
    this.chosen = {look, style, night, on};
    this.values = readAdjust(text);
    if (!offered || this.drawn !== look) {
      this.data = null;
      this.drawn = null;
      this.stay.clear();
      this.rows.replaceChildren();
      this.root.hidden = true;
      this.draw();
    }
    if (!offered) {
      this.dropUnknown();
      return this.draw();
    }
    if (!this.data) {
      let data;
      try { data = await adjustFile(look); } catch { return; }
      if (this.chosen.look !== look) return;
      this.data = data;
      this.build();
      this.drawn = look;
    }
    // So may it a style: the app has its default one then.
    if (!this.data.styles[style]) this.chosen.style = 'default';
    this.root.hidden = false;
    this.dropUnknown();
    this.draw();
  }

  // An address may name a setting that the look doesn't have, or a value that the setting doesn't.
  dropUnknown() {
    const before = this.values.size;
    for (const [id, value] of this.values) {
      if (id === 'device' && this.data?.computers?.names[value]) continue;
      const setting = this.data?.settings.find(setting => setting.id === id);
      if (!setting?.values.includes(value)) this.values.delete(id);
    }
    if (this.values.size < before) this.told(writeAdjust(this.values), false);
  }

  // In a window too small for the section and [example] together, by [media], the opened section docks at the window's foot
  // and the example comes up above it. One that isn't folded opens there from [opener] alone.
  dock(media, example, opener) {
    const sheet = this.root.querySelector('.adjust-body') || this.root;
    const small = matchMedia(media);
    let open = false;
    this.opener = opener;
    const place = () => {
      const docked = open && small.matches;
      sheet.classList.toggle('docked', docked);
      document.body.classList.toggle('with-dock', docked);
      // The dock has one head on every page: its name, and Reset at the end.
      if (docked) sheet.querySelector('.sg-head').append(this.reset);
      else if (!opener) sheet.querySelector('.adjust-done').before(this.reset);
      return docked;
    };
    const turn = on => {
      open = on;
      opener?.setAttribute('aria-expanded', on);
      if (!place()) return;
      example()?.scrollIntoView();
      if (opener) sheet.querySelector('input, .toggle, [role="radio"][tabindex="0"]').focus({preventScroll: true});
    };
    const close = () => {
      if (!opener) this.root.open = false;
      turn(false);
      (opener || this.root.querySelector('summary')).focus({preventScroll: true});
    };
    if (opener) opener.addEventListener('click', () => turn(!open));
    else this.root.addEventListener('toggle', () => turn(this.root.open));
    small.addEventListener('change', place);
    this.root.querySelector('.adjust-done').addEventListener('click', close);
    this.root.addEventListener('keydown', event => {
      if (event.key === 'Escape' && sheet.classList.contains('docked')) close();
    });
  }

  build() {
    this.rows.replaceChildren(...this.data.settings.map(setting => {
      const row = element('div', 'adjust-row');
      row.dataset.kind = setting.kind;
      const note = element('small');
      note.id = 'adjust-note-' + setting.id;
      row.append(this[setting.kind](setting), note);
      row.querySelector('[data-setting]').setAttribute('aria-describedby', [...row.querySelectorAll('.adjust-value[id]'), note].map(said => said.id).join(' '));
      return row;
    }));
  }

  slider(setting) {
    const field = element('label', 'adjust-slider');
    const shown = element('span', 'adjust-value');
    shown.setAttribute('aria-hidden', 'true');
    const slider = element('input');
    Object.assign(slider, {type: 'range', min: 0, max: setting.values.length - 1, step: 1});
    // Of one scale each step has its name, and the line a mark for it.
    if (setting.names) slider.style.setProperty('--steps', setting.values.length - 1);
    slider.classList.toggle('steps', Boolean(setting.names));
    slider.dataset.setting = setting.id;
    slider.setAttribute('aria-label', setting.name);
    slider.addEventListener('input', () => this.set(setting, setting.values[Math.round(slider.value)], true));
    slider.addEventListener('change', () => this.told(writeAdjust(this.values), false));
    field.append(element('span', '', setting.name), shown, slider);
    return field;
  }

  switch(setting) {
    const frame = element('div', 's-rows');
    const button = element('button', 's-row toggle');
    button.type = 'button';
    button.dataset.setting = setting.id;
    const box = element('i', 'box');
    box.setAttribute('aria-hidden', 'true');
    button.append(element('span', '', setting.name), box);
    button.addEventListener('click', () => this.set(setting, this.valueOf(setting) === 'on' ? 'off' : 'on'));
    frame.append(button);
    return frame;
  }

  // Two or three stand in one segmented row, more as chips, as the styles do. What a style alone has stands beside the
  // name, and none of them is marked.
  choice(setting) {
    const few = setting.values.length < 4;
    const field = element('div', 'adjust-choice');
    const name = element('span', '', setting.name);
    name.id = 'adjust-' + setting.id;
    const own = element('span', 'adjust-value');
    own.id = name.id + '-own';
    const group = element('div', few ? 'segc' : 'chips');
    group.dataset.setting = setting.id;
    group.setAttribute('role', 'radiogroup');
    group.setAttribute('aria-labelledby', name.id);
    group.append(...setting.values.map((value, i) => {
      const option = element('button', few ? 'opt' : 'chip');
      option.type = 'button';
      option.setAttribute('role', 'radio');
      option.dataset.value = value;
      const label = element('span', 'lbl', setting.names[i]);
      label.dataset.t = setting.names[i];
      option.append(label);
      return option;
    }));
    onChoice(group, value => this.set(setting, value));
    field.append(name, own, group);
    return field;
  }

  // The style's own value of [setting], which may be another in the dark.
  own(setting) {
    const {values, dark = {}} = this.data.styles[this.chosen.style];
    return this.chosen.night && dark[setting.id] || values[setting.id];
  }

  valueOf(setting) {
    return this.values.get(setting.id) ?? this.own(setting);
  }

  // Whether [setting] does nothing beside what is chosen of another one.
  gone(setting) {
    if (!setting.goneWith) return false;
    const [id, value] = setting.goneWith;
    return this.valueOf(this.data.settings.find(other => other.id === id)) === value;
  }

  // When a component's page shows [setting], as site/adjust_acts.json has it: r at rest, o once something is open or
  // while it is used, p only while it is pressed, - never.
  seen(setting) {
    const {on} = this.chosen;
    const acts = on && this.data.acts?.[on.component];
    if (!acts) return 'r';
    return (acts[setting.id] || '----')[(on.phone ? 2 : 0) + (this.chosen.night ? 1 : 0)];
  }

  // The line under [setting]: when it is seen on this page, else what its list says.
  note(setting) {
    const seen = {
      o: 'opens' in this.root.dataset ? 'Once it is open' : 'When it is used',
      p: 'While it is pressed',
      '-': 'Not seen on this page',
    }[this.seen(setting)];
    return seen || setting.note || (this.chosen.on ? '' : setting.where) || '';
  }

  set(setting, value, held = false) {
    if (value === this.own(setting)) this.values.delete(setting.id);
    else this.values.set(setting.id, value);
    this.draw();
    this.told(writeAdjust(this.values), held);
  }

  words(setting, value) {
    if (setting.names) return setting.styleOnly?.[value]?.[0] ?? setting.names[setting.values.indexOf(value)];
    if (value === setting.values[0] && setting.first) return setting.first;
    if (value === setting.values.at(-1) && setting.last) return setting.last;
    return value + (setting.unit || '');
  }

  draw() {
    let changed = 0;
    const shown = [];
    for (const setting of this.data?.settings || []) {
      const control = this.rows.querySelector('[data-setting="' + setting.id + '"]');
      const value = this.valueOf(setting);
      const row = control.closest('.adjust-row');
      // What somebody has changed stays in sight, to be taken back, also while it passes the style's own value.
      if (this.values.has(setting.id)) this.stay.add(setting.id);
      row.hidden = this.gone(setting) || this.seen(setting) === '-' && !this.stay.has(setting.id);
      if (row.hidden) continue;
      shown.push(setting);
      const note = row.querySelector('small');
      note.textContent = this.note(setting);
      note.hidden = !note.textContent;
      if (this.values.has(setting.id)) changed++;
      if (setting.kind === 'switch') {
        control.setAttribute('aria-pressed', value === 'on');
      } else if (setting.kind === 'slider') {
        // A style's own number may lie between two stops: the nearest is shown. What it alone has by name lies between two
        // of them, on none.
        const between = setting.styleOnly?.[value]?.[1];
        const at = between ?? (setting.names ? setting.values.indexOf(value) :
          setting.values.reduce((best, stop, i, stops) => Math.abs(stop - value) < Math.abs(stops[best] - value) ? i : best, 0));
        control.step = between === undefined ? 1 : 'any';
        control.value = at;
        control.style.setProperty('--at', at / (setting.values.length - 1));
        const words = this.words(setting, value);
        control.setAttribute('aria-valuetext', words);
        row.querySelector('.adjust-value').textContent = words;
      } else {
        showChoice(control, value);
        row.querySelector('.adjust-value').textContent = setting.values.includes(value) ? '' : this.words(setting, value);
      }
    }
    if (this.chosen.on && this.data) {
      this.root.hidden = !shown.length;
      if (this.root.hidden) this.root.open = false;
    }
    this.reset.hidden = changed === 0 && ![...this.values.keys()].some(id => id !== 'device');
    if (this.count) {
      this.count.textContent = changed ? changed + ' changed' : shown.map(setting => setting.name).join(', ');
      this.count.classList.toggle('changed', changed > 0);
    }
    if (this.opener) this.opener.textContent = changed ? 'Adjust, ' + changed + ' changed' : 'Adjust';
  }
}
