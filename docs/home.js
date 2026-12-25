// The home page's start steps: the chosen look, its Stint, its pub add line and its links. The
// choice is the site's look (navigation.js), so Stint and the component pages open on it. A wide
// page offers the looks as a grid, a narrow one as a menu.
const start = document.querySelector('#start');
const chips = [...start.querySelectorAll('button[data-look]')];
const menu = start.querySelector('#start-look');
const card = start.querySelector('.study-card');
const packageName = start.querySelector('[data-start-package]');
const readme = start.querySelector('[data-start-readme]');
const lookPage = start.querySelector('[data-start-page]');
const copy = start.querySelector('.copy');
const note = start.querySelector('[data-start-note]');
const setups = [...start.querySelectorAll('[data-setup]')];

// The card keeps its picture until the next one can be drawn.
async function showPicture({picture, name}) {
  const next = new Image();
  next.src = picture;
  try { await next.decode(); } catch {}
  if (chosen.dataset.picture !== picture) return;
  const image = card.querySelector('img');
  image.src = picture;
  image.alt = 'Stint’s Today page in ' + name;
}

let chosen;
function choose(chip, remember) {
  chosen = chip;
  const {look, name, swatch, package: added} = chip.dataset;
  for (const other of chips) other.setAttribute('aria-pressed', other === chip);
  menu.value = look;
  document.querySelector('#start-swatch').style.background = swatch;
  showPicture(chip.dataset);
  card.querySelector('[data-start-name]').textContent = name;
  packageName.textContent = added;
  readme.href = 'https://pub.dev/packages/' + added;
  readme.textContent = name + ' on pub.dev';
  lookPage.href = 'looks/' + look + '/';
  lookPage.textContent = name + ' components';
  copy.textContent = 'Copy';
  showText(look);
  for (const setup of setups) setup.hidden = setup.dataset.setup !== look;
  note.hidden = setups.some(setup => setup.dataset.setup === look);
  if (remember) setLook(look, {}, false);
}

const first = selectedLook(chips.map(chip => chip.dataset.look), start.dataset.start);
choose(chips.find(chip => chip.dataset.look === first), false);
for (const chip of chips) chip.addEventListener('click', () => choose(chip, true));
menu.addEventListener('change', () => choose(chips.find(chip => chip.dataset.look === menu.value), true));
copy.addEventListener('click', async () => {
  const line = copy.previousElementSibling;
  try {
    await navigator.clipboard.writeText(line.textContent);
    copy.textContent = 'Copied';
  } catch {
    const range = document.createRange();
    range.selectNodeContents(line);
    getSelection().removeAllRanges();
    getSelection().addRange(range);
    copy.textContent = 'Selected';
  }
});
