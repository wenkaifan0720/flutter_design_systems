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
pages open that build. Its files lie in a folder named after their content, so that a browser never mixes two builds. `serve.py` serves `build/site/` the way a static host does, missing pages included; `--port`
picks another port.

The looks' versions are the ones in `examples/pubspec.yaml` and `study/*/pubspec.yaml`. To see a change to a package
before it is released, point the site at it in a `site/pubspec_overrides.yaml` of your own (git ignores it), for
example `dependency_overrides: {minimal_ui: {path: ../packages/minimal_ui}}`, with every look it needs on the same
`ui_core`. `bash site/tool/build.sh --unreleased` does it for every package while any has a version pub.dev doesn't,
and says which it built on: check a release's previews on that build, before it is published.

## Put it live

The live site is the `gh-pages` branch. `bash site/tool/pages.sh <commit message file>` makes its next commit from
`build/site/` and prints the push. It replaces `docs/` and keeps the live build's scripts beside the new ones, for
readers whose browser still has a page from before the push; the next build takes them away. A browser keeps a page for
ten minutes, so leave that long between two pushes.

## What is where

| Path | What it holds |
| --- | --- |
| `examples/` | The Flutter web app behind every preview. Each page's text, manifest and examples live in `lib/components/<component>/`; `lib/<look>/theme.dart` wraps an example in its look. |
| `study/` | Stint: `stint_core`, its shared model, and one edition per look. See [Stint](study/README.md). |
| `tool/` | The page generator and templates, the site's scripts and styles, the build and the local server. |
| `looks.json` | The looks the site shows, in order, with Flutter's Material and Cupertino as references: each design system's group, shipped styles, the site palettes and the links to its own parts. `tool/check_site_looks.dart` fails the gate and the build if a look or a reference is missing. |
| `look_groups.json` | The groups the looks are listed in, in order: each one's name and what it is good for. Every list of looks on the site takes them from here. The repository's README has the same groups; `tool/check_site_looks.dart` fails if it doesn't, or if a look has no group. |
| `assets/` | The site's fonts, icon and images. |

The home page, search directory and look pages are static. Each component page loads the selected look's highlighted
source and Flutter examples on demand, and Stint loads the selected edition separately. The `docs/` folder can sit
below a path prefix, as it does on GitHub Pages.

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

## Links

Look, component and Stint links retain the selected look, preset, palette and brightness. A documentation link such as `/docs/dialog/?look=ledger` opens the component in that look. A standalone link such as
`/docs/examples/#/ledger/dialog/draft-details?theme=night&dir=rtl&scale=2&width=390` also carries its preview settings.

Open `/docs/looks/minimal/` to browse one design system. Open `/docs/stint/?look=minimal` for the framed team planner or
`/docs/examples/?stint=minimal&page=tasks` for its full-window Tasks screen (Liquid Glass's is in
`/docs/examples-wasm/`). Resizing the frame keeps the running workspace. [Stint apps and launch parameters](study/README.md)

To add a component or check one locally, see [Contributing](CONTRIBUTING.md).
