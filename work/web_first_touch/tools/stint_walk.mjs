// A walk through Stint: its first page scrolled, its places, a menu, a sheet with a field and a date, a task, a project, a talk,
// and back. A step presses what a screen reader would read there, so the walk is the same in every design system; a step whose
// control a design system doesn't have is left out, and told of.
//
// A walk with the screen reader's tree on finds the controls. It returns the places it pressed, and a walk given those needs no
// tree: record_programs.mjs finds, and what is measured presses where that did.

export const SIZES = {
  phone: {viewport: {width: 402, height: 780}, deviceScaleFactor: 3, isMobile: true, hasTouch: true},
  desktop: {viewport: {width: 1440, height: 900}, deviceScaleFactor: 2},
};

// What a control is called: the start of what is read for it.
const STEPS = [
  {name: 'scroll', scroll: 1},
  {name: 'tasks', press: /^Tasks\b/},
  {name: 'projects', press: /^(Projects|All projects)\b/},
  {name: 'chats', press: /^(Chats|Talks|Messages)\b/},
  {name: 'time', press: /^Time\b/},
  {name: 'today', press: /^Today\b/},
  {name: 'menu', press: /^(New|Create|Add)$/},
  {name: 'new task', press: /^Task$/, from: 'menu'},
  {name: 'field', press: /^(Title|What|Task|Name)/, field: true, type: 'Buy paper'},
  {name: 'date', press: /^(Due|Date|Finish)/},
  {name: 'a day', press: /^(.*\b2[4-6]\b.*)$/, from: 'date'},
  {name: 'date closed', away: true, from: 'date'},
  {name: 'sheet closed', press: /^(Cancel|Close|Discard)/},
  {name: 'discard', press: /^(Discard|Delete|Leave)/},
  {name: 'tasks again', press: /^Tasks\b/},
  {name: 'filters', press: /^Filter/},
  {name: 'assignee', press: /^Assignee/, from: 'filters'},
  {name: 'someone', press: /^(Maya|Sam|Noor)/, from: 'assignee'},
  {name: 'assignee closed', away: true, from: 'assignee'},
  {name: 'filters closed', press: /^(Cancel|Close|Apply)/},
  {name: 'filters left', away: true, from: 'filters'},
  {name: 'list', press: /^List$/},
  {name: 'board', press: /^Board$/},
  {name: 'done tasks', press: /^Done\b/},
  {name: 'open tasks', press: /^To do\b/},
  {name: 'list scrolled', scroll: 1},
  {name: 'task', press: /^(Hang the courtyard signs|Sequence the photographs)/},
  {name: 'task scrolled', scroll: 1},
  {name: 'comments', press: /^Comments\b/},
  {name: 'details', press: /^Details\b/, from: 'comments'},
  {name: 'status', press: /^(Stage|Status|State)\b/},
  {name: 'status chosen', press: /^In work/, from: 'status'},
  {name: 'task closed', press: /^(Back|Close)/},
  {name: 'task left', away: true, from: 'task'},
  {name: 'projects again', press: /^(Projects|All projects)\b/},
  {name: 'project', press: /^(Open studio|Field guide)/},
  {name: 'project scrolled', scroll: 1},
  {name: 'project closed', press: /^(Back|Close)/},
  {name: 'team', press: /^Team\b/},
  {name: 'chats again', press: /^(Chats|Talks|Messages)\b/},
  {name: 'chat', press: /^(Tally|Quill|Pin|Noor)/},
  {name: 'message', press: /^(Message|Write|Ask|Say)/, field: true, type: 'On my way'},
  {name: 'message sent', press: /^Send\b/},
  {name: 'chat closed', press: /^(Back|Close)/},
  {name: 'time again', press: /^Time\b/},
  {name: 'time scrolled', scroll: 1},
  {name: 'report', press: /^Report\b/},
  {name: 'timer stopped', press: /^(Stop|Pause)/},
  {name: 'timer', press: /^(Running timer|Timer)/},
  {name: 'timer closed', press: /^(Close|Back|Done|Cancel)/},
  {name: 'today again', press: /^Today\b/},
  {name: 'more', press: /^More$/},
  {name: 'settings', press: /^Settings/},
  {name: 'theme', press: /^Theme/},
  {name: 'dark', press: /^Dark/, from: 'theme'},
  {name: 'switch', press: /^(Somebody mentions me|The day is over)/},
  {name: 'settings closed', press: /^(Back|Close|Done)/},
  {name: 'search', press: /^Search/},
  {name: 'search written', type: 'guide'},
  {name: 'search closed', press: /^(Cancel|Close|Back)/},
];

/** The address of Stint in [look], under [base], the folder of the app that runs it. */
export function stintAt(base, look, {dark = false, tree = false} = {}) {
  return `${base}?stint=${look}&theme=${dark ? 'night' : 'day'}${tree ? '&a11y=1' : ''}`;
}

// The middle of the first control in view that is called so and that nothing covers.
function find({source, field}) {
  const called = new RegExp(source);
  const found = [];
  for (const node of document.querySelectorAll('flt-semantics, input, textarea')) {
    const box = node.getBoundingClientRect();
    const isField = node.matches('input, textarea');
    if (box.width < 4 || box.height < 4 || (field && !isField)) continue;
    const pressed = isField || node.hasAttribute('flt-tappable') ||
      /^(button|tab|checkbox|switch|menuitem|menuitemradio|menuitemcheckbox|radio|option|link|combobox)$/.test(node.getAttribute('role') ?? '');
    const said = (node.getAttribute('aria-label') || node.textContent || node.getAttribute('placeholder') || '').replace(/\s+/g, ' ').trim();
    if (!pressed || (!field && !called.test(said))) continue;
    const x = box.x + box.width / 2, y = box.y + box.height / 2;
    if (x < 0 || y < 0 || x > innerWidth || y > innerHeight) continue;
    const top = document.elementFromPoint(x, y)?.closest('flt-semantics, input, textarea');
    const open = !top || top === node || node.contains(top) || top.contains(node);
    found.push({x: Math.round(x), y: Math.round(y), said: said.slice(0, 60), rank: (open ? 0 : 1) + (called.test(said) ? 0 : 2)});
  }
  return found.sort((a, b) => a.rank - b.rank)[0] ?? null;
}

// A finger's way over the page. Playwright has no such thing, and Flutter hears a pointer's events from wherever they come.
async function swipe(page, by) {
  await page.evaluate(async by => {
    const at = document.querySelector('flutter-view') ?? document.querySelector('flt-glass-pane') ?? document.body;
    const x = innerWidth * .5, y = innerHeight * (by > 0 ? .7 : .3);
    const tell = (type, dy, buttons) => at.dispatchEvent(new PointerEvent(type, {pointerId: 77, pointerType: 'touch', isPrimary: true,
      clientX: x, clientY: y + dy, button: type === 'pointermove' ? -1 : 0, buttons, bubbles: true, cancelable: true, composed: true}));
    tell('pointerdown', 0, 1);
    for (let i = 1; i <= 18; i++) {
      await new Promise(requestAnimationFrame);
      tell('pointermove', -by * i / 18, 1);
    }
    tell('pointerup', -by, 0);
  }, by);
}

/**
 * Walks through Stint on [page], which has loaded. With [places] from an earlier walk it presses there; without, it looks for each control.
 * [before] and [after] are told each step's name; [rest] is how long each has, in ms. Returns the places.
 */
export async function walk(page, {places, size = 'phone', rest = 1400, before = async () => {}, after = async () => {}, only} = {}) {
  const pressed = {};
  for (const step of STEPS) {
    if (only && !only.includes(step.name)) continue;
    let place = null;
    if (step.from && !places && !pressed[step.from]) continue;
    if (step.away) {
      // Beside what is open, near the foot: a press there closes it.
      place = {x: 8, y: Math.round(SIZES[size].viewport.height * .9)};
    } else if (step.press) {
      place = places ? places[step.name] : await page.evaluate(find, {source: step.press.source, field: step.field});
      if (!place) continue;
    }
    pressed[step.name] = place ?? {};
    await before(step.name);
    if (step.scroll) {
      const far = SIZES[size].viewport.height * .5 * step.scroll;
      for (const by of [far, far, -far, -far]) {
        if (size === 'phone') await swipe(page, by);
        else {
          await page.mouse.move(SIZES[size].viewport.width * .55, SIZES[size].viewport.height * .6);
          for (let i = 0; i < 8; i++) {
            await page.mouse.wheel(0, by / 8);
            await page.waitForTimeout(30);
          }
        }
        await page.waitForTimeout(rest / 4);
      }
    } else if (place) {
      if (size === 'phone') await page.touchscreen.tap(place.x, place.y);
      else await page.mouse.click(place.x, place.y);
    }
    if (step.type) {
      await page.waitForTimeout(rest / 2);
      await page.keyboard.type(step.type, {delay: 40});
    }
    await page.waitForTimeout(rest);
    await after(step.name, place);
  }
  return pressed;
}

/** The steps' names, in their order. */
export const names = STEPS.map(step => step.name);
