# Documentation site

The source of the [documentation site](https://wenkaifan0720.github.io/flutter_design_systems/docs/): a page for every
component, with a live example in each look and the Dart source behind it, a page for each look, and Stint, a team
planner built in every look.

## Build and serve

The site is a pub workspace of its own, apart from the packages': it builds on the looks released on pub.dev, as an app
would. It needs Flutter 3.47.0 or later, and Python 3 to serve the build. From the repository root:

```sh
bash site/tool/build.sh
python3 site/tool/serve.py
```

Then open `http://127.0.0.1:8000/docs/`. The build resolves the site's packages, generates the pages and the example
routes, and compiles the Flutter web app into `build/site/`. A look marked `wasm` in `looks.json` (Liquid Glass, whose
glass needs WebAssembly) is compiled a second time, alone and with WebAssembly, into `docs/examples-wasm/`, and its
pages open that build. Its files lie in a folder named after their content, so that a browser never mixes two builds, and both
load Flutter's drawing engine from `docs/canvaskit/`. `tool/join_parts.dart` joins the compiler's 1800 small parts of code to
about ten for a preview. `serve.py` serves `build/site/` as a static host does; `--port` picks another port.

`bash site/tool/build.sh --pages` writes the pages, their scripts and styles again and keeps the apps of the build
before, in under half the time. That is enough for a change to the generator, a template, a script or a text. A change
to an example, a look or Stint needs the whole build.

`bash site/tool/build.sh --looks gloss,minimal` writes every page, but compiles the previews and Stint of these looks
alone, by their names in `looks.json`. That is enough to try a change to them. The other previews stay empty, so
`tool/pages.sh` doesn't take such a build.

`bash site/tool/build.sh --changed liquid_glass --last <folder>` builds the whole site again for a change to some looks
alone: every page, and the app that holds these looks. The other app, `docs/examples/` here, comes as it is from the last
whole build. `<folder>` is a copy of that build's `build/site/`, or leave `--last` out to take `build/site/` itself. Each
whole build lists in its `made-from.json` what both apps were made from. When something has changed for the app to keep,
such as `ui_core`, `stint_core`, a shared file in `examples/` or a version in the lock file, the build names it and ends
with exit code 3 before it compiles anything; build the whole site then. `tool/pages.sh` takes such a build, and the next
`--changed` can start from it.

Every build but `--pages` takes the newest versions on pub.dev that `examples/pubspec.yaml` and `study/*/pubspec.yaml`
allow, whatever `pubspec.lock` names. To see a change to a package
before it is released, point the site at it in a `site/pubspec_overrides.yaml` of your own (git ignores it), for
example `dependency_overrides: {minimal_ui: {path: ../packages/minimal_ui}}`, with every look it needs on the same
`ui_core`. `bash site/tool/build.sh --unreleased` does it for every package while any has a version pub.dev doesn't,
and says which it built on: check a release's previews on that build, before it is published.

## Put it live

First, on the build that goes live, open every page as a reader does, some 3,700. GitHub's run opens each component's
page in one design system and listens to the examples of the others, so this alone sees an error of a page in one of them:

```sh
node site/tool/preview_errors_test.mjs --every
```

It takes about 40 minutes; `--share 1/4` does a quarter.

The live site is the `gh-pages` branch. `bash site/tool/pages.sh <commit message file>` makes its next commit from
`build/site/` and prints the push. It replaces `docs/` and keeps the live build's scripts and drawing engine beside the
new ones, for readers whose browser still has a page from before the push; the next build takes them away. A browser
keeps a page for ten minutes, so leave that long between two pushes.

## What is where

| Path | What it holds |
| --- | --- |
| `examples/` | The Flutter web app behind every preview. Each page's text, manifest and examples live in `lib/components/<component>/`; `lib/<look>/theme.dart` wraps an example in its look. |
| `study/` | Stint: `stint_core`, its shared model, and one edition per look. See [Stint](study/README.md). |
| `tool/` | The page generator and templates, the site's scripts and styles, the build and the local server. |
| `looks.json` | The looks the site shows, in order, with Flutter's Material and Cupertino as references: each design system's group, shipped styles, the site palettes and the widgets only it has (`parts`, each with its page on pub.dev; its comment there says what it is here too). `tool/check_site_looks.dart` fails the gate and the build if a look or a reference is missing. |
| `look_pages/` | What a look's page says of the look itself, where it has something to explain: `<look>.md`, its links written from that page (`../minimal/`). Up to two sentences before the first heading go on from the package's own line at the top of the page. `<look>/<guide>.md` is a page of its own at `looks/<look>/<guide>/`, with its title as the first line; link to it from the look's page. |
| `look_groups.json` | The groups the looks are listed in, in order: each one's name and what it is good for. Every list of looks on the site takes them from here. The repository's README has the same groups; `tool/check_site_looks.dart` fails if it doesn't, or if a look has no group. |
| `assets/` | The site's fonts, icon and images. |

The home page, search directory and look pages are static. A page carries the styles and palettes of its own look, and
`site.js` and `stint.js` those of all looks, for the picker. Each component page loads the selected look's highlighted
source and Flutter examples on demand, and Stint loads the selected edition separately. The `docs/` folder can sit below
a path prefix, as it does on GitHub Pages.

Each page but Stint is there as text too, at its own address with `.md` in place of the last slash (`docs/popover.md`,
and `docs/popover/frosted.md` for one look): the generator writes it from what the page is made from, and Copy page
copies it. `docs/llms.txt` lists the texts for a coding agent.

The home page shows Stint in the look that is picked, from a picture of each: `assets/stint-<look>.webp`. When a look's
Stint changes, take its picture again from the served build, then build the site once more. For Liquid Glass:

```sh
npm --prefix site/tool install
npx --prefix site/tool playwright-core install chromium
node site/tool/stint_pictures.mjs --looks liquid_glass
```

The pictures on a package's own page, in its README and on pub.dev, show Stint too: `packages/<package>/screenshots/`,
those of a phone in the drawn one, on a clear ground. Which page each shows, and the words beside it, are in
`tool/package_pictures.json`; the script writes the words into the README and the pubspec. With `--out <folder>` it only
takes the pictures, to look at them first:

```sh
node site/tool/package_pictures.mjs --looks ledger
```

The Presets pages show every style of every look (`styles` in `looks.json`) on one screen, from a picture of each in
light and dark mode: `assets/presets/<look>-<style>-<day or night>.webp`. A new style, or a look or Stint that changed,
needs its pictures taken from the served build, then one more build:

```sh
node site/tool/preset_pictures.mjs --looks minimal
```

It says which pictures hardly differ from their look's default. Where Today doesn't show a look's styles apart,
`presetView` in `looks.json` says what Stint opens on instead, in these pictures and in the live previews, and
`presetTouch` names a control for a finger to rest on. `stylesDark` names the styles that are dark in light mode too, and
`stylesDarkFoot` those whose foot alone is, so that the home bar of the phone round them is light. A look with a `stylesCaption` shows its styles side by side on its
own page too, twice as large (`assets/styles/`). A preset's page gets its sentence from the
`description` in its recipe, or from `styleLines` in `looks.json`; its code from the recipe, cut to that preset alone
(`tool/whole_preset.dart`); and what it changes from its theme, by the list in `examples/tool/site_presets.dart`.

A style that gets a new name goes into its look's `renamedStyles` in `looks.json`, the old id with the new one. Its old
page then leads to the new one, and a link with the old id in `preset=` opens the new one, in the docs and in Stint.

Under Adjust a reader changes a design system's own settings while Stint, a component or a preset runs. Each look's list is
in its study (`study/<package>/lib/design/settings.dart`, [how to write one](study/CONTRIBUTING.md#settings-under-adjust)).
The build reads it into `docs/adjust/<look>.json`, the sliders with every style's own values, for the page
(`tool/adjust.js`).

A component's page shows only the settings that its first example shows, for a slider that changes nothing in sight looks
broken. `adjust_acts.json` says which those are. After a change of a design system's settings or of such an example,
`node tool/adjust_acts.mjs` measures again what has changed, with the settings that the last build read (a component takes
seconds, a whole design system 3 to 15 minutes). GitHub runs it with `--check`, which says what it would measure.

## Links

Look, component and Stint links retain the selected look, preset, palette and brightness. A documentation link such as `/docs/dialog/?look=ledger` opens the component in that look. A standalone link such as
`/docs/examples/#/ledger/dialog/draft-details?theme=night&dir=rtl&scale=2&width=390` also carries its preview settings.

Phone (`width=390`) and Desktop (`width=1440`) also choose the platform an example is drawn for, whatever device the
reader sits at: an iPhone, or an Android phone for a look with `"phone": "android"` in `looks.json`, and a Mac. A reader
who is on a phone or at a computer already keeps their own (`examples/lib/preview_platform.dart`).

Wherever the site shows a phone's whole screen, it stands in the same drawn phone: the live app on the Stint page, on a
preset's page and on a look's page, and every picture. The body is one file, `assets/phone.svg`. `tool/phone.js` draws the
signs on the screen (the status bar, the island, the home bar) and `tool/keyboard.js` the keyboard, which comes up for a
text field on the Stint page and a preset's, and with Stint's Keyboard switch. A picture has the signs in it, put there by the script that takes it, and the
page lays the body round it. The Stint page draws the phone wherever there is room for one, in a window under 700 px with a
mouse only: a reader on a phone sees the app itself. The app has the phone's safe areas, takes the mouse for a finger and
says how far the keyboard is up (`examples/lib/phone.dart`). `StintIsland` in `stint_core` tells an edition where the
phone's island stands; HyperOS's shows there what runs.

Open `/docs/looks/minimal/` to browse one design system, `/docs/presets/?q=minimal` for its styles and
`/docs/presets/minimal/bento/` for one of them. Open `/docs/stint/?look=minimal` for the framed team planner or
`/docs/examples/?stint=minimal&page=tasks` for its full-window Tasks screen (Liquid Glass's is in
`/docs/examples-wasm/`). Resizing the frame keeps the running workspace. [Stint apps and launch parameters](study/README.md)

To add a component or check one locally, see [Contributing](CONTRIBUTING.md).
