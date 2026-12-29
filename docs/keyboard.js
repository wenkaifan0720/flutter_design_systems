// The keyboard of the drawn phone: it comes up when a text field of the app has the focus, and its keys type into that
// field. The page's switch brings it up without one too, and its keys type nowhere then. The app says when it comes and
// goes, and moves it (phone.js, 'up' and 'rise'), so that it and the app over it move as one.
//
// A key is typed as it goes down. Pressing one never takes the browser's focus from the app, where the computer's own
// keys go on typing. Tab reaches the keys as one stop, and the arrow keys move among them.
//
// [viewport] is the phone's, and a press in one of [settings] leaves the focus in the field. [told] hears whether the
// keyboard comes up or goes.
function phoneKeyboard(viewport, settings, told = () => {}) {
  // In the phone's points. The keys stand on four lines, 54 apart.
  const TOP = 546;
  const HEIGHT = 328;
  const LINES = [51.5, 105.5, 159.5, 213.5];
  const LEFT = 6.5;
  const RIGHT = 395.5;
  const PITCH = 39.4;
  const KEY = 33.5;
  // How long delete waits before it repeats, and how often it then does.
  const WAIT = 420;
  const REPEAT = 70;

  const LETTERS = {
    en: ['qwertyuiop', 'asdfghjkl', 'zxcvbnm'],
    es: ['qwertyuiop', 'asdfghjklñ', 'zxcvbnm'],
    ar: ['ضصثقفغعهخحج', 'شسيبلاتنمكط', 'ذءرىةوزظد'],
  };
  LETTERS.zh = LETTERS.en;
  // The Arabic letters with a sign of their own, on shift.
  const ARABIC_SHIFT = {ا: 'أ', ل: 'إ', ت: 'آ', ى: 'ئ', و: 'ؤ'};
  const SIGNS = {
    en: ['-/:;()$&@"', '.,?!\''],
    es: ['-/:;()€&@"', '.,?¿!¡\''],
    ar: ['-/:؛()$&@"', '.،؟!\''],
    zh: ['-/：；（）¥@“”', '。，、？！'],
  };
  const MORE_SIGNS = ['[]{}#%^*+=', '_\\|~<>€£¥•'];
  const WORDS = {
    en: {return: 'return', search: 'search', send: 'send', done: 'done', next: 'next', go: 'go', join: 'join',
      space: 'space', delete: 'delete', shift: 'shift', lock: 'caps lock', numbers: 'numbers', letters: 'letters',
      signs: 'more signs', keyboard: 'Keyboard'},
    es: {return: 'intro', search: 'buscar', send: 'enviar', done: 'listo', next: 'siguiente', go: 'ir', join: 'unirse',
      space: 'espacio', delete: 'borrar', shift: 'mayúsculas', lock: 'bloqueo de mayúsculas', numbers: 'números',
      letters: 'letras', signs: 'más signos', keyboard: 'Teclado'},
    ar: {return: 'إدخال', search: 'بحث', send: 'إرسال', done: 'تم', next: 'التالي', go: 'انتقال', join: 'انضمام',
      space: 'مسافة', delete: 'حذف', shift: 'أحرف أخرى', lock: 'تثبيت الأحرف الأخرى', numbers: 'أرقام', letters: 'حروف',
      signs: 'رموز أخرى', keyboard: 'لوحة المفاتيح'},
    zh: {return: '换行', search: '搜索', send: '发送', done: '完成', next: '下一项', go: '前往', join: '加入',
      space: '空格', delete: '删除', shift: '大写', lock: '大写锁定', numbers: '数字', letters: '字母', signs: '更多符号',
      keyboard: '键盘'},
  };
  // The keys without a field.
  const NO_FIELD = {keys: 'text', action: 'return', capital: false};
  const LANGUAGE_TAGS = {en: 'en', es: 'es', ar: 'ar', zh: 'zh-Hans'};
  const ICONS = {
    shift: '<svg viewBox="0 0 24 24"><path d="M12 4.2 3.9 12.6h4.2v6.2h7.8v-6.2h4.2z"/></svg>',
    lock: '<svg viewBox="0 0 24 24"><path d="M12 2.6 3.9 11h4.2v5.4h7.8V11h4.2z"/><path d="M8.1 20h7.8"/></svg>',
    delete: '<svg viewBox="0 0 26 24"><path d="M9.2 5.2h12a2.2 2.2 0 0 1 2.2 2.2v9.2a2.2 2.2 0 0 1-2.2 2.2h-12L2.6 12z"/><path d="m12.4 9.2 5.6 5.6m0-5.6-5.6 5.6"/></svg>',
  };

  const app = viewport.querySelector('iframe');
  const glass = viewport.querySelector('.frame');
  let panel = null;
  let field = null;
  let up = false;
  let language = 'en';
  // 'letters', 'numbers' or 'signs', of a text keyboard.
  let page = 'letters';
  // 0, 1 for the next letter, 2 until it is pressed again.
  let shift = 0;
  let shiftAt = 0;
  let rise = 0;
  let drawn = '';

  const send = message => app.contentWindow?.postMessage({type: 'stint-key', ...message}, location.origin);
  const words = () => WORDS[language];

  // The keys of one line: [characters] from [left], each [step] from the last and [wide].
  const line = (characters, y, left = LEFT, step = PITCH, wide = KEY) =>
    [...characters].map((key, i) => ({key, x: left + i * step, y, w: wide}));
  // A line of any number of keys from [left] to [right].
  function spread(characters, y, left = LEFT, right = RIGHT) {
    const step = (right - left + 5.9) / [...characters].length;
    return line(characters, y, left, step, step - 5.9);
  }
  const own = (key, x, y, w, more = {}) => ({key, x, y, w, name: words()[key], ...more});

  function letters() {
    const [first, second, third] = LETTERS[language];
    const capital = key => !shift ? key : language === 'ar' ? ARABIC_SHIFT[key] ?? key : key.toUpperCase();
    const arabic = language === 'ar';
    const inset = (LEFT + RIGHT - PITCH * (second.length - 1) - KEY) / 2;
    const keys = arabic
      ? [...spread(first, LINES[0]), ...spread(second, LINES[1]), ...spread(third, LINES[2], 51, 351)]
      : [...line(first, LINES[0]), ...line(second, LINES[1], inset), ...line(third, LINES[2], 65.5)];
    const side = arabic ? 38.6 : 45.5;
    return [
      ...keys.map(key => ({...key, key: capital(key.key)})),
      own('shift', LEFT, LINES[2], side, {icon: shift === 2 ? 'lock' : 'shift', on: shift > 0,
        name: words()[shift === 2 ? 'lock' : 'shift']}),
      own('delete', RIGHT - side, LINES[2], side, {icon: 'delete'}),
    ];
  }

  function signs() {
    const [first, last] = SIGNS[language];
    const more = page === 'signs';
    return [
      ...line(more ? MORE_SIGNS[0] : '1234567890', LINES[0]),
      ...line(more ? MORE_SIGNS[1] : first, LINES[1]),
      ...spread(last, LINES[2], 65.5, 336.4),
      own(more ? 'numbers' : 'signs', LEFT, LINES[2], 45.5, {label: more ? '123' : '#+='}),
      own('delete', 350, LINES[2], 45.5, {icon: 'delete'}),
    ];
  }

  function foot() {
    const {keys, action} = field ?? NO_FIELD;
    const text = page === 'letters';
    const mail = {email: ['@', '.'], url: ['/', '.']}[keys] ?? [];
    const end = 296.5 - mail.length * PITCH;
    return [
      own(text ? 'numbers' : 'letters', LEFT, LINES[3], 43.5,
        {label: text ? '123' : language === 'ar' ? 'أبت' : 'ABC'}),
      own('space', 56, LINES[3], end - 56, {label: ''}),
      ...line(mail, LINES[3], end + 5.9),
      own('return', 302.5, LINES[3], 93, {label: words()[action], name: words()[action], act: action !== 'return'}),
    ];
  }

  function pad() {
    const width = 125.7;
    const at = i => ({x: LEFT + i % 3 * (width + 5.95), y: LINES[Math.floor(i / 3)], w: width});
    const corner = {decimal: '.', phone: '+'}[field.keys];
    return [
      ...[...'123456789'].map((key, i) => ({key, ...at(i)})),
      ...(corner ? [{key: corner, ...at(9)}] : []),
      {key: '0', ...at(10)},
      {...own('delete', 0, 0, 0, {icon: 'delete'}), ...at(11)},
    ];
  }

  // Draws the keys the field needs. A key that stays keeps its element, and with it a press and the focus.
  function draw() {
    if (!panel) return;
    const keys = ['number', 'decimal', 'phone'].includes(field?.keys) ? pad()
      : [...(page === 'letters' ? letters() : signs()), ...foot()];
    const now = JSON.stringify([keys, language]);
    if (now === drawn) return;
    drawn = now;
    panel.lang = LANGUAGE_TAGS[language];
    panel.setAttribute('aria-label', words().keyboard);
    const buttons = [...panel.querySelectorAll('button')];
    keys.sort((a, b) => a.y - b.y || a.x - b.x);
    for (const [i, key] of keys.entries()) {
      const button = buttons[i] ?? panel.appendChild(Object.assign(document.createElement('button'), {type: 'button'}));
      button.dataset.key = key.key;
      button.className = [key.name || key.label ? 'own' : '', key.act ? 'act' : '', key.on ? 'on' : ''].join(' ').trim();
      button.style.cssText = 'left:' + key.x + 'px;top:' + key.y + 'px;width:' + key.w + 'px';
      if (key.icon) button.innerHTML = ICONS[key.icon];
      else button.textContent = key.label ?? key.key;
      if (key.name) button.setAttribute('aria-label', key.name);
      else button.removeAttribute('aria-label');
      if (key.key === 'shift') button.setAttribute('aria-pressed', String(key.on));
      else button.removeAttribute('aria-pressed');
    }
    for (const button of buttons.slice(keys.length)) button.remove();
    const stops = [...panel.querySelectorAll('button')];
    if (!stops.some(button => button.getAttribute('tabindex') === '0')) stops[0].tabIndex = 0;
    for (const button of stops) if (!button.hasAttribute('tabindex')) button.tabIndex = -1;
  }

  function press(key) {
    switch (key) {
      case 'shift':
        // Twice in a row, it stays.
        if (shift === 1 && performance.now() - shiftAt < 350) shift = 2;
        else shift = shift ? 0 : 1;
        shiftAt = performance.now();
        break;
      case 'numbers': page = 'numbers'; break;
      case 'signs': page = 'signs'; break;
      case 'letters': page = 'letters'; break;
      case 'delete':
      case 'return':
        send({key});
        break;
      default:
        send({key: key === 'space' ? ' ' : key});
        if (shift === 1) shift = 0;
        // As on a phone: a space after a sign, and the letters are back.
        if (key === 'space' && (field ?? NO_FIELD).keys === 'text') page = 'letters';
    }
    draw();
  }

  let repeat = 0;
  function letGo() {
    clearTimeout(repeat);
    panel.querySelector('.down')?.classList.remove('down');
  }

  function build() {
    panel = document.createElement('div');
    panel.className = 'phone-keys';
    panel.setAttribute('role', 'group');
    panel.dir = 'ltr';
    panel.inert = true;
    panel.style.cssText = 'top:' + TOP + 'px;height:' + HEIGHT + 'px;transform:translateY(' + HEIGHT + 'px)';
    glass.append(panel);
    // The press that a click comes from has typed already. A click without one is a screen reader's or a key's.
    let pressed = false;
    for (const type of ['mousedown', 'touchstart']) {
      panel.addEventListener(type, event => event.preventDefault(), {passive: false});
    }
    panel.addEventListener('pointerdown', event => {
      event.preventDefault();
      const button = event.target.closest('button');
      if (!button || event.button !== 0) return;
      letGo();
      pressed = true;
      button.setPointerCapture(event.pointerId);
      button.classList.add('down');
      const {key} = button.dataset;
      press(key);
      if (key !== 'delete') return;
      const again = () => {
        press(key);
        repeat = setTimeout(again, REPEAT);
      };
      repeat = setTimeout(again, WAIT);
    });
    for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) panel.addEventListener(type, letGo);
    panel.addEventListener('click', event => {
      const button = event.target.closest('button');
      if (button && !(pressed && event.detail)) press(button.dataset.key);
      pressed = false;
    });
    panel.addEventListener('keydown', event => {
      const from = event.target.closest('button');
      if (!from || event.altKey || event.ctrlKey || event.metaKey) return;
      const to = neighbour(from, event.key);
      if (!to) return;
      event.preventDefault();
      moveStop(to);
      to.focus();
    });
    // The field stays the one these keys type in while they have the focus.
    panel.addEventListener('focusin', event => {
      moveStop(event.target);
      send({held: true});
    });
    panel.addEventListener('focusout', event => {
      if (!panel.contains(event.relatedTarget)) send({held: false});
    });
  }

  function moveStop(button) {
    for (const other of panel.querySelectorAll('button')) other.tabIndex = other === button ? 0 : -1;
  }

  // The key an arrow leads to: the nearest one on that side.
  function neighbour(from, arrow) {
    const [dx, dy] = {ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1]}[arrow] ?? [0, 0];
    if (!dx && !dy) return null;
    const middle = button => [button.offsetLeft + button.offsetWidth / 2, button.offsetTop];
    const [x, y] = middle(from);
    let [best, least] = [null, Infinity];
    for (const button of panel.querySelectorAll('button')) {
      const [bx, by] = middle(button);
      const ahead = (bx - x) * dx + (by - y) * dy;
      const aside = dx ? Math.abs(by - y) : Math.abs(bx - x);
      if (ahead <= 0 || (dx && aside)) continue;
      const far = ahead * (dx ? 1 : 100) + aside;
      if (far < least) [best, least] = [button, far];
    }
    return best;
  }

  function moveTo(height) {
    rise = height;
    if (!panel) {
      if (!height) return;
      build();
      draw();
    }
    panel.style.transform = 'translateY(' + (HEIGHT - height) + 'px)';
    panel.classList.toggle('up', height > 0);
    if (panel.inert === height > 0) {
      // The keys go with the focus still on them: it goes to the app.
      if (!height && panel.contains(document.activeElement)) app.focus();
      panel.inert = !height;
    }
  }

  addEventListener('stint-phone', event => {
    const news = event.detail;
    if (!news || ![app, window].includes(event.target)) return;
    if ('field' in news) {
      const another = !field || !news.field || news.field.keys !== field.keys;
      if (news.field) {
        if (another) {
          page = news.field.keys === 'signs' ? 'numbers' : 'letters';
          shift = 0;
        }
        if (shift < 2 && news.field.capital !== (field?.capital ?? false)) shift = news.field.capital ? 1 : 0;
        field = news.field;
        draw();
      } else {
        // The keys stay as they are while they go down.
        field = null;
      }
    }
    if ('up' in news && news.up !== up) {
      up = news.up;
      if (up && !field) {
        page = 'letters';
        shift = 0;
        draw();
      }
      told(up);
    }
    if ('rise' in news) moveTo(news.rise);
  });

  // A press on a setting leaves the focus in the field, so that the keyboard stays up through another mode or language,
  // and comes and goes with its own switch.
  for (const part of settings) {
    part.addEventListener('mousedown', event => {
      if (field && event.target.closest('button')) event.preventDefault();
    });
    // A menu needs the focus: the field stays the one these keys type in meanwhile.
    for (const menu of part.querySelectorAll('select')) {
      menu.addEventListener('focus', () => send({held: true}));
      menu.addEventListener('blur', () => send({held: false}));
    }
  }

  return {
    get up() { return up; },

    set language(value) {
      if (value === language || !LETTERS[value]) return;
      language = value;
      shift = 0;
      draw();
    },

    // Another app loads, or the phone goes: no field, no keys.
    forget() {
      field = null;
      up = false;
      if (panel) letGo();
      moveTo(0);
    },
  };
}
