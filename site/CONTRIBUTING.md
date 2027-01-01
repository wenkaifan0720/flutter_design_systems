# Contributing a component

Keep the entire contribution in `site/examples/lib/components/<component>/`. The site discovers those folders, generates the navigation in `order` with one heading per group, and compiles each example into its look’s deferred library. Two people adding different components can commit their folders independently.

## Add the page

1. Pick the component’s group, one of `RawInventoryRow.groups` in `site/packages/ui_core_inventory/lib/src/inventory.dart` (Actions, Inputs, Navigation, Containers, Overlays, Feedback, Charts), and a short kebab-case folder name, which becomes the page URL.
2. Add `component.json` with its place in the navigation, group, page title and examples in reading order. The place (`order`, from 1) puts the component beside its kin inside its group: a picker with the pickers. Between two places a half will do, such as 29.5, so that the pages after it stay as they are. The build fails when a group comes back after another, which would give it a second heading. The example key becomes the link and Flutter route. For instance, this is the Button page’s manifest.

   ```json
   {
     "order": 1,
     "group": "Actions",
     "title": "Button",
     "examples": { "save-draft": "Save a draft" }
   }
   ```

   For a calendar or another tall control, add an optional positive `previewHeight` in logical pixels. The frame leaves space below its trigger and grows at double text size. A frame without one is 288 px tall in any browser from a tablet's width up and 255 px on a phone; `phonePreviewHeight` sets a taller frame on a phone only. Set the heights to what the tallest look's example needs at rest, in a browser 1440, 1280 or 1024 px wide and on a phone. Where one look needs far more than the rest, make its example shorter instead, so the other looks don't get an empty frame; where its design keeps it tall, give that look its own heights, which it takes in place of the page's:

   ```json
   "lookPreviewHeights": { "civic": { "previewHeight": 410, "phonePreviewHeight": 430 } }
   ```

   Where one example needs another room than the page's other examples, name it, in every look or in one; it goes before the other heights:

   ```json
   "examplePreviewHeights": { "open-order": { "previewHeight": 360 }, "civic/open-order": { "previewHeight": 420 } }
   ```

   An example of what only some looks can do, name with those looks. The pages of the others then leave it out, and need no file or reason for it. Each page's first example is for every look:

   ```json
   "examplesIn": { "jump-to-letter": ["liquid_glass"] }
   ```

   A part that opens something over the page (a list, a dialog, a calendar, a tooltip) says how: `"opens": "click"` or `"hover"`. Its frame must hold it open as well as at rest, with nothing cut at the foot, and a check presses it to see. `"opensIn": ["ant"]` or `"opensNotIn"` names the looks where only some do, `"scrollsIn"` those whose list is long and scrolls, and `"opener": "select time"` the control's words where it isn't the first. A field that suggests only as you type names what to type, as the page tells the reader to (`"openText": "Li"`). A frame of a set height shows its example at the top, with the space below it for what opens; where that covers the whole frame, as an image viewer does, set `"align": "center"`.

   An example built on a heavy package that no other example has says `"apart": true`. Its preview then loads that package by itself, and the look's other previews don't wait for it.

3. Add `content.md` with a `#` title and one sentence that says what the component is. Below it, a line that starts with `**Use it**` (`**Use them**` for a plural, such as Tabs) says what it is for, and a list under `**Use instead:**` names up to three components that are better in another case, each as `- [Title](../component/)` and when. Leave the list out when there is no real neighbour, make sure the neighbours’ pages agree, and write what is true in every look. For instance, this is the Popover page’s.

   ```md
   A popover is a small panel beside the thing that opened it.

   **Use it** for a short note, or one or two controls, about that thing.

   **Use instead:**

   - [Tooltip](../tooltip/) for a hint that shows while pointing at a control.
   - [Menu](../menu/) for a list of commands.
   ```

   Give each example a `##` heading that matches its manifest title exactly and explain what to try. A `##` section with another heading has words and Dart only, such as how to load rows from a database, and stands after the examples in every look that has the part. End with `## Shared behaviour`. Describe the keyboard, focus, screen reader, RTL and text scaling behaviour readers can observe. Check shared claims against the examples.
4. For each look ID in `site/looks.json`, add a subfolder named for that ID. Check the published look’s public widget API. A present component gets an `api.json` and one Dart file per example. For `save-draft`, the path is `<look>/save_draft.dart` and the file exports a widget with a const zero-argument constructor, `SaveDraft`. The site displays and copies the exact file it compiles.

   ```json
   {
     "widget": "LedgerTabs",
     "parameters": ["tabs", "selectedIndex", { "onSelected": "Called with the index of the pressed tab." }]
   }
   ```

   `parameters` names the parameters in the order of the table. What each is for comes from the package: the first sentence of its doc comment. An object gives the page words of its own, for a sentence that can't stand alone in the table; better mend the comment. Dart has no place for a comment on a parameter of a function such as `showGlossDialog`: what these are for, in every look, stands under `parameters` in `component.json`. The build fails on a name the package doesn't have, and on one that nothing explains. Another class that belongs on the page (`CivicContextMenu`) and a parameter of one (`CivicTourStep.side`) go into the same list. `material` and `cupertino` keep their texts in `api.json`, as an object of names and texts.

   A preview keeps 20 px free round an example. A look whose rows or bars belong at the sides of a phone’s window lists those components as `toEdges` in `site/looks.json`.

   Use `keyboardNote` for a look-specific interaction or accessibility detail; on a page of several examples it may be a map from an example to its note. The widget or function name links to its API page on pub.dev. Set `library` when pub.dev lists the symbol under a different library from the package’s main library. When an example uses a second widget of the look, list it under `also`, each entry with its own `widget` and `parameters`.

5. For a deliberately absent component, write only `{"gap": "<why this look leaves it out>"}` in its `api.json`. The page displays “Not in <look>: <reason>”. When only some of the examples are absent, keep the `widget` and name each absent one with its reason: `"without": {"take-suggestion": "<why>"}`.

   `material` and `cupertino` are Flutter’s own libraries, `material_ui` and `cupertino_ui`, marked `reference` in `site/looks.json`. They show beside the design systems for comparison, in a group of their own, with no style presets or palettes of ours. Write their examples as a Flutter developer would with that library. When it has no widget for a component, the gap is one plain sentence, such as `"Material has no hover card."`, and the page displays it as written, with no stand-in. The generator checks every look and reports a missing manifest or example file. The [Button](examples/lib/components/button), [Dialog](examples/lib/components/dialog) and [Tabs](examples/lib/components/tabs) folders are working examples.

## Write the example

Use ordinary Flutter code and the look’s public package import. Keep each file short enough to read as a single example. Size the example to its content: put it in a `SingleChildScrollView` with a `Column` of `MainAxisSize.min`, so it is as tall as what it shows and scrolls at a large text size. Only a part that is laid out to its window (an app shell, a navigation drawer) fills the frame. Show an action with an observable result. Let the look supply its own components, vocabulary, styling and interaction. The preview host already supplies the theme, fonts, direction, text scale and navigator. The generator adds a runnable main function with the look’s own app widget to the copyable example.

Use public constructors, use the look’s own modal helper where it has one, and keep example state local. Avoid private imports, shared adapters, hand-drawn substitutes and low-level accessibility wrappers that conceal a package defect. Describe the controls and keyboard actions readers can use. Report package defects separately with the version and steps to reproduce.

## Run and check locally

With Flutter 3.47.0 or later on your path, build and serve from the repository root.

```sh
bash site/tool/build.sh
python3 site/tool/serve.py
```

Open `http://127.0.0.1:8000/docs/<component>/`. After a change to a text or a parameter, `bash site/tool/build.sh --pages` is enough; after one to an example, build again. `--changed <look>` makes that shorter for a change to one look ([the build's options](README.md#build-and-serve)). For hot reload, run `dart site/tool/generate.dart`, then `flutter run -d chrome` in `site/examples/`, and open `/#/<look>/<component>/<example>`.

- Run `dart format site/examples/lib/components/<component>` and `dart analyze --fatal-infos site`. Commit the component's folder: route tables and builds are made on each computer.
- Go through every look on the page. Try what the text says, and check that Copy code copies the whole example.
- Try Desktop and Phone, light and dark, LTR and RTL, 100% and 200% text. Look for long labels, focus marks and what opens.
- Use each example by keyboard: moving, choosing, closing, and where the focus is afterwards. With a screen reader, check names, values and what is said of a change: Screen reader mode, the second stop of Tab on every page (`?a11y=1`), builds every preview's accessibility tree.

## Check the site

The browser checks read the built site. GitHub runs them when `site/` changes, all but `warm_up_test.mjs`. After a change to the examples or the Stint of some design systems alone, it runs those that go through their examples and pages, and not the checks of the focus, the keyboard and a slow server: run these yourself if your change can reach them, or [start CI by hand](../CONTRIBUTING.md) with `packages=site`. Each says at its head what it looks for, and `browser_check.mjs` which options they share. One more runs [before the docs go live](README.md#put-it-live).

```sh
npm --prefix site/tool install
npx --prefix site/tool playwright-core install chromium-headless-shell
python3 site/tool/serve.py &
node site/tool/preview_fit_test.mjs --pages button
```

| After a change to | Run |
| --- | --- |
| an example, its height, a design system | `preview_fit_test.mjs` (`--looks`, `--pages`, `--widths 1440,1280,1024,phone`) |
| the example of a menu | `menu_roles_test.mjs` |
| a page, its script or its style | `page_layout_test.mjs`, `neighbours_test.mjs`, `preview_errors_test.mjs` |
| Stint's page | `page_layout_test.mjs --pages stint,phone`, `stint_page_test.mjs`, `adjust_page_test.mjs` |
| how the apps load | `slow_server_test.mjs`, `mixed_builds_test.mjs`, `phone_keyboard_test.mjs` |
| a script in `examples/web/` | the check of the same name: `page_focus_test.mjs`, `modal_focus_test.mjs`, `keyboard_entry_test.mjs` |
| what a design system draws | `drawing_cost_test.mjs` |
| what Liquid Glass draws | `warm_up_test.mjs` as well |
| `programs_ahead.js` of Liquid Glass | `programs_ahead_test.mjs --app`, on a Mac, with the package's built example |
