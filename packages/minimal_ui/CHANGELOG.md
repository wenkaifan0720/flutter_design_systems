## 4.0.0

Minimal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await minimalLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** minimal_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing minimal_ui draws or does changes. Take `minimal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no minimal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`minimal_host.dart` is gone; what an app uses of it is in the main library.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:minimal_ui/minimal_ui.dart`, which carries ui_core. `MinimalChromeMetrics`, `MinimalHitTarget`, `MinimalMediaSource`, `MinimalMediaReference`, `MinimalMediaImage`, `MinimalRouteChrome`, `MinimalShellInsets`, `MinimalGround` and `MinimalGroundScope` keep their names and come from `package:minimal_ui/minimal_ui.dart`: drop the host library's import. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `minimal_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The preview is the example's.** `MinimalPresentation` and `MinimalPreview` stand on ui_core_host, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_host` to its own dependencies.

- **Pictures from an `ImageProvider`.** `MinimalMedia.photo(image)` and `MinimalAvatar(photo:)` show a photograph, Minimal's placeholder (or the initials) standing while it loads and if it fails. The media slots belonged to the preview host and leave the package: `MinimalMedia.media`, `MinimalAvatar(media:)`, `MinimalMediaImage`, `MinimalMediaSource` and `MinimalMediaReference` are gone; give a part an `AssetImage` or a `NetworkImage` instead.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- A style on every part; the theme's knobs; words and glyphs are widgets; a field's box is its `style`; lists build
  widgets; the typeface is two `RawTypeface`s; sizes a style can set; an app's colours are drawn as given; presets to
  copy; no limits on the corners; `MinimalApp`, on WidgetsApp, as CupertinoApp is; one palette, and yours.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `minimal_host.dart` and `minimal_parts.dart` follow semantic versioning; a control in a labelled `MinimalFormField`
  is heard once.

## 0.9.1

- Glyphs on the first frame; the host.

## 0.9.0

- Requires ui_core 0.8.7; corners on the theme; a part's own corners; deprecated `MinimalThemeData(shapes:)` and
  `copyWith(shapes:)`.

## 0.8.0

- Requires ui_core 0.8.3; text size; tabs with panels; any control in a form; `MinimalRadioOption.secondary` shows a
  widget after the label, as `RadioListTile.secondary` does (a palette's swatches); the example is Shelf, one app to
  copy (`example/lib/main.dart`); messages under fields; the bar's keylines; tags and select rows.

## 0.7.0

- Requires ui_core 0.7.1; deprecated `MinimalLayout.minHitTarget`, `MinimalLayout.pointerHitTarget` and
  `MinimalChromeMetrics.sheetBar`; small reading marks meet contrast; page info and spoken positions use ui_core's
  `positionLabel` (Arabic: "٦ من ١٢"); `MinimalTypeface.fallback` names fallback font families for every text style.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a calendar writes its days in the app's digits (`RawCalendarDayDetails.label`).

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `MinimalComposerStyle` is
  `MinimalComposerVariant`, and `MinimalTextTheme.of` is `MinimalTextTheme.from`; `MinimalThemeData.lerp` is static,
  `MinimalThemeData.lerp(a, b, t)`, as `ThemeData.lerp` is.

## 0.4.1

- Stands on ui_core 0.4.1; a `MinimalIconButton` without `onPressed` dims as `MinimalButton` does; `MinimalBarChart`
  takes `format` for the value a screen reader hears; a `MinimalSparkline` of zeros lies along its foot;
  `MinimalDensity.copyWith` replaces either step, as `VisualDensity.copyWith` does.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; `MinimalSelectionGroup` is a radio group too; radios
  that draw their own rows group in Flutter's `RadioGroup`.

## 0.3.5

- `MinimalRadioGroup` takes its keys from ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`, and answers
  them as before; stands on ui_core 0.3.4.

## 0.3.4

- A time's figures and a calendar's days are in the reader's digits.

## 0.3.3

- `MinimalLocalizations.delegate` loads Minimal's words for every locale; `MinimalRadioGroup` works from the
  keyboard as Flutter's `RadioGroup` does.

## 0.3.2

- At large text sizes a date picker's value grows with the text.

## 0.3.1

- A focused field shows focus by its own edge; menu highlights fill the entire touch row and follow custom menu
  corners; snack-bar actions and banner close buttons sit evenly inside the message outline; keyboard focus outlines
  the reorder grip; escape dismisses an empty command palette on the first press.

## 0.3.0

- Built on ui_core 0.3.0; `MinimalMenuItem.shortcut` and `MinimalMenuEntry.shortcut` are a
  `MenuSerializableShortcut`, no longer a `String`; `MinimalSheet.pageRoute` and the action sheet build ui_core's
  `DesignBottomSheetRoute`, no longer Flutter's `ModalBottomSheetRoute`; a dialog opens with focus on its safe answer.

## 0.2.1

- Built on ui_core 0.2.1; reduce Motion now includes iOS's; a heatmap's label said "1 of 1 days kept", and in
  English whatever the app's language; an avatar group's "Ana, Ben and 3 more" was English in every language; from
  ui_core 0.2.1; the tests come in three tiers.

## 0.2.0

- Built on ui_core 0.2.0; fields, sheets and menus no longer crash in apps set to a language other than English;
  page routes move Minimal's way under `MinimalTheme` alone, on every platform; an open list shows its choice at a
  glance, as Minimal shows every choice; a combobox's and a multi-select's list keys are ui_core's.

## 0.1.0

- First release of Minimal as a package; the theme; the knobs; the parts; behaviour from ui_core; every size of
  screen; states at idle size; text entry built one way; sign-in buttons; the host library; Geist and Geist Mono
  bundled (SIL OFL 1.1), loaded by `minimalLoadFonts()`.
