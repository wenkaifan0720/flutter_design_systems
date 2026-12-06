## 4.0.0

Ledger on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await ledgerLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** ledger_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing ledger_ui draws or does changes. Take `ledger_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no ledger_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **A typeface without its `capHeight` centres on Inter Tight's capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`ledger_host.dart` is gone; what an app uses of it is in the main library.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:ledger_ui/ledger_ui.dart`, which carries ui_core. `LedgerChromeMetrics`, `LedgerPage` and `LedgerSheetPage` keep their names and come from `package:ledger_ui/ledger_ui.dart`: drop the host library's import. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `ledger_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The shell, the preview and the inventory are the example's.** `ledgerInventoryParts`, `ledgerInventoryFills`, `ledgerInventory`, `LedgerInventoryGallery`, `LedgerTabItem`, `LedgerPresentation` and `LedgerPreview` stand on ui_core_host and ui_core_inventory, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_host` (and `ui_core_inventory` for the inventory) to its own dependencies.
- **A preview tells the host its platform.** `LedgerHost(platform:)` and `LedgerApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the device's. The host read it from a ui_core_host `PreviewFrame` round it before: a preview that draws one platform's phone on another device passes it now.
- **A `LedgerPressable` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; an off date picker's wheels are off; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Ledger yours; every part honours its style, as Material's do; the book's marks, as options on the theme;
  five presets, as code to copy; faces, glyphs, motion and extensions are the theme's; words as widgets; nothing is
  held to a band; colours as given; the composer's kind; words are widgets; `LedgerDensity` is ui_core's `RawDensity`.

## 1.0.0

- One palette in the package; glyphs are widgets; one choice takes a value; form fields; paper stays near the page;
  an app's own faces; one enum per meaning; one way to show an overlay; the banking demo's parts leave the package;
  glue leaves the main library; smaller removals; a carousel's arrows point the reading way.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets; `ledger_host.dart`
  and `ledger_parts.dart` follow semantic versioning; a masthead's title breaks no word; terracotta's danger by day is
  a crimson with a rose wash, apart from its terracotta accent.

## 0.9.1

- Needs ui_core 0.8.7; `LedgerHost` takes a `density` beside its `palette` and `brightness`; `LedgerTextField`'s doc
  says what a form does to it.

## 0.9.0

- Needs ui_core 0.8.6; shapes an app can change, within Ledger's laws; a part's own corners; every part with an
  outline it takes a style for reads them; a palette changes the colours only; the gallery's Overview shows a slip and
  a button with corners of their own.

## 0.8.0

- Requires ui_core 0.8.2; `LedgerNavigationFrame` is `LedgerAppShell`, the name every look's shell takes; new
  `LedgerAppShell.branches`; `LedgerHost` and `LedgerMediaGround` are in `package:ledger_ui/ledger_ui.dart`, the one
  import an app needs; a control's `label` that was only spoken is `semanticLabel`; removed what 0.7.0 deprecated.

## 0.7.1

- By day `terracotta`, `indigo` and `verdigris` write in their accent's hue, so the presets read apart by their words.

## 0.7.0

- Requires ui_core 0.7.2; a sixth preset, `prussian`; `LedgerThemeData.from` builds the night of a day book;
  `LedgerSwipeActions` lays no paper of its own under its row.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a multi-select's text entry under its tags is as tall as a tag, the touch
  floor; a multi-select's runs of tags stand in the field's line as one run does, centred.

## 0.5.0

- Needs ui_core 0.5.1; parameters take the names Flutter gives the same thing; removes the members deprecated since
  0.2.0 and 0.4.1, which the package no longer used; a multi-select's help and error are read on its field;
  diagnostics name `displayStringForOption` and `onSelectionChanged` as the parameters are named.

## 0.4.1

- Needs ui_core 0.4.1; the blank page's words stand on its rules; `LedgerEmptyState`'s green margin crosses the
  rules in one ink; `LedgerTextArea`'s hint and first line stand on its first line; a held filled button shows the
  press past its hover, with or without a pointer.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47; `LedgerRadio` is a Flutter `RawRadio`; `LedgerTooltip` is Flutter's
  `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.3.3

- A pressed control stays where it is drawn; filled buttons no longer cast a shadow; the tab bar's Move disc no
  longer casts a shadow; a held menu command's underline thickens; deprecates `LedgerChromeMetrics.pressSink`, which
  the package no longer uses; the example bank is named Wren, and the test files are named for what they check.

## 0.3.2

- `LedgerStepper` and `LedgerPieChart` no longer assume money; `LedgerPieChart` speaks the reader's language.

## 0.3.1

- `LedgerTabs.children` displays swipeable pages and gives each panel its tab's accessible name;
  `LedgerStepper.format` formats quantities and their screen-reader values; `LedgerStepper(size:
  LedgerStepperSize.field)` is a form's number field.

## 0.3.0

- Needs ui_core 0.3.0; dialogs and sheets; the navigation frame; the split button's menu; the tooltip; shortcut
  keys; surfaces beside the side bar; right to left; symbols in a figure; updated the installation example to use
  `material_ui` and `cupertino_ui` on Flutter 3.50; changes in behaviour.

## 0.2.1

- Needs ui_core 0.2.1; reduce Motion on iOS calms Ledger too; counted words take their plural form;
  `LedgerDisclosure` opens and closes at once under Reduce Motion; from ui_core 0.2.1.

## 0.2.0

- The ordinary parts, in Ledger's hand; your own look per part; paper keeps a paper's corners; the money tones are
  documented as meaning, not decoration; any value in a segmented control or the filters; 30 languages; a field's list
  opens on its field; an open list shows its chosen option; typing goes on after Enter, in a browser too.

## 0.1.1

- A slider, the tab bar, its raised action and a select's label show the pointing hand; a text field's label the
  text cursor.

## 0.1.0

- First release; the theme; the parts.
