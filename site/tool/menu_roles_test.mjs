// Checks what Chrome tells a screen reader of a menu, in every design system: the example of a menu, a select, a split button
// and a menu bar is opened, and in Chrome's own accessibility tree its rows must be the items of a menu, not buttons
// beside each other. The rows of a menu that only do something must not sound like a choice, on or off.
//
// packages/ui_core_test/lib/menu_roles.dart asks the same of Flutter's tree without a browser, on a phone too. This one sees
// what the engine and the browser make of it.
//
// How to run it is in browser_check.mjs.
import {buildOf, examplesOf, PATIENCE_MS, start} from './browser_check.mjs';

const {asked, base, browser, each, end, fault, takes, wanted} = await start();

// The rows of each page's example. Those of the last two only do something.
const MENUS = {
  menu: {example: 'sort-files', rows: ['Name', 'Date']},
  select: {example: 'choose-paper', rows: ['A4', 'A5', 'Letter']},
  'split-button': {example: 'save-options', rows: ['Save a copy'], acts: true},
  'menu-bar': {example: 'edit-note', rows: ['Mark reviewed', 'Clear review'], acts: true},
};
// Flutter's own widgets.
const OTHERS = ['material', 'cupertino'];
// A press that opened nothing after this time opens nothing.
const OPEN_MS = 6000;
// How long the rows of an open menu have to be its items: a menu that fades in has its role once they show, and GitHub's
// computers draw without a graphics card.
const SETTLE_MS = 5000;
const ITEMS = ['menuitem', 'menuitemradio', 'menuitemcheckbox'];
const CONTROLS = ['button', 'checkbox', 'combobox', 'link', 'option', 'radio', 'switch', 'tab', ...ITEMS];

const work = wanted.filter(look => !OTHERS.includes(look)).flatMap(look => Object.entries(MENUS)
  .filter(([page, {example}]) => asked(page) && takes(look, page) && examplesOf(page, look).includes(example))
  .map(([page, menu]) => ({look, page, ...menu})));

// The controls in the browser's accessibility tree, each with its role, its name and whether it is in a menu.
async function controlsOf(session) {
  const {nodes} = await session.send('Accessibility.getFullAXTree');
  const byId = new Map(nodes.map(node => [node.nodeId, node]));
  const roleOf = node => String(node?.role?.value ?? '').toLowerCase();
  return nodes.filter(node => !node.ignored && CONTROLS.includes(roleOf(node))).map(node => {
    let round = byId.get(node.parentId);
    while (round && (round.ignored || roleOf(round) !== 'menu')) round = byId.get(round.parentId);
    return {role: roleOf(node), name: String(node.name?.value ?? '').trim(), inMenu: Boolean(round)};
  });
}

// What is wrong with the open menu that has these [rows].
function faultsOf(controls, {rows, acts}) {
  const found = [];
  for (const row of rows) {
    const named = controls.filter(control => isNamed(control, row));
    if (!named.length) found.push(`${row} is gone`);
    for (const {role, inMenu} of named) {
      if (!inMenu || !ITEMS.includes(role)) found.push(`${row} is a ${role}${inMenu ? '' : ' outside a menu'}, no item of a menu`);
      else if (acts && role !== 'menuitem') found.push(`${row} only does something, but is a ${role}`);
    }
  }
  for (const control of controls) {
    if (control.inMenu && !ITEMS.includes(control.role) && !rows.some(row => isNamed(control, row))) {
      found.push(`the menu holds a ${control.role} that is no item of it: ${control.name || '(no name)'}`);
    }
  }
  return found;
}

const isNamed = (control, row) => control.name === row || /^\s/.test(control.name.slice(row.length)) && control.name.startsWith(row);

await each(work, async ({look, page, example, rows, acts}) => {
  const where = `${look} ${page}/${example}`;
  const tab = await browser.newPage({viewport: {width: 1000, height: 900}});
  try {
    const session = await tab.context().newCDPSession(tab);
    await session.send('Accessibility.enable');
    // A select can be a text field that only opens its list.
    const pressable = tab.locator('flt-semantics:is([role="button"], [role="combobox"], [role="menuitem"]), flt-semantics-host input');
    const open = async () => {
      await tab.goto('about:blank');
      await tab.goto(`${base}${buildOf(look)}?a11y=1#/${look}/${page}/${example}?width=fit&device=desktop&preset=default`);
      await pressable.first().waitFor({state: 'attached', timeout: PATIENCE_MS});
      await tab.waitForTimeout(400);
    };
    await open();
    const count = await pressable.count();
    let isOpen = false;
    // The first control that opens the rows: of a split button it is the second.
    for (let i = 0; i < count && !isOpen; i++) {
      if (i) await open();
      const box = await pressable.nth(i).boundingBox();
      if (!box) continue;
      await tab.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      for (const until = Date.now() + OPEN_MS; Date.now() < until && !isOpen;) {
        const controls = await controlsOf(session);
        isOpen = rows.every(row => controls.some(control => isNamed(control, row)));
        if (!isOpen) await tab.waitForTimeout(100);
      }
    }
    if (!isOpen) {
      fault(where, `no press opens a menu with ${rows.join(', ')}`);
    } else {
      const until = Date.now() + SETTLE_MS;
      let wrong = faultsOf(await controlsOf(session), {rows, acts});
      while (wrong.length && Date.now() < until) {
        await tab.waitForTimeout(200);
        wrong = faultsOf(await controlsOf(session), {rows, acts});
      }
      for (const what of wrong) fault(where, what);
    }
  } catch (error) {
    fault(where, `did not run: ${error.message.split('\n')[0]}`);
  }
  await tab.close();
});
await end(`${work.length} menus`);
