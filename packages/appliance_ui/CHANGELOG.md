## 4.0.0

Appliance on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await applianceLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** appliance_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing appliance_ui draws or does changes. Take `appliance_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no appliance_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **A typeface without its `capHeight` centres on Barlow's capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`appliance_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:appliance_ui/appliance_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `appliance_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The shell and the preview are the example's.** `AppliancePresentation`, `AppliancePreview` and `ApplianceTab` stand on ui_core_host, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_host` to its own dependencies.

- **`AnimatedApplianceSurface(control:)` is gone.** It marked a face for layout checks the package no longer has, and
  changed nothing an app sees; `dart fix --apply` removes it.

## 2.1.1

- The current page is a key, not a key turned off.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.3

- A slider's cursor follows its state; a knob grabs while it turns; drags hold their cursor (ui_core 2.0.3).

## 2.0.2

- **Choices a screen reader hears.** The time picker's AM and PM keys read as one choice of two, each a radio of
  the pair checked when chosen, as a toggle group's one choice reads; a pagination's current page and page dots'
  shown page read selected, as a navigation key's destination does. Nothing draws differently.

## 2.0.1

- A plain app side draws the danger colour on invalid fields and the native moulded rim or seam on disabled controls, at the app’s width. A side or edge that supplies a colour for that state takes precedence.

## 2.0.0

- 2.0: make Appliance yours; every part honours its style, as Material's do; the look's signature, as options on the
  theme; every lamp form keeps clear of what it marks; words as widgets; field words as widgets; cells, items and
  leading glyphs as widgets; nothing is held to a band; colours as given; any outline, any edge, any depth.

## 1.0.0

- `ApplianceApp`: Appliance's own app widget; one palette and your own; a green or red brand never reads as a
  status; destinations take widgets for their icons; a typeface's cap height; keys settle faster; a tree's rows stand
  alike at every depth; a time picker follows the reader's clock; `AppliancePagination.onChanged` is optional.

## 0.8.0

- Requires ui_core 0.9.0; a select or a date picker in a labelled `ApplianceField` is heard once; one import draws
  an app; `appliance_parts.dart` and `appliance_host.dart` follow semantic versioning.

## 0.7.1

- Requires ui_core 0.8.7; glyphs on the first frame; the host.

## 0.7.0

- Requires ui_core 0.8.5; corners on the theme; a part's own corners; deprecated `ApplianceMetrics.panelRadius`,
  `.keyRadius`, `.wellRadius`, `.smallKeyRadius`, `.troughRadius` and `.lidRadius`, and `ApplianceMenuPlate.radius`
  and `.rowRadius`.

## 0.6.0

- Requires ui_core 0.8.3; the frame; list rows; the page's measure; text size; the example; the README; messages
  under fields; selects in a form; switches' marks; the top bar's keys; the side panel's brand.

## 0.5.0

- Six finishes, each by day and by night; requires ui_core 0.7.2; `ApplianceTagInput`'s tags and
  `ApplianceBreadcrumb`'s places lay out in `RawChipGroup`; `ApplianceThemeData.from` and `ApplianceColors.from` work
  out their colours with ui_core's `RawPalette` (`RawAccentRule.named`); warm reads better.

## 0.4.0

- Requires ui_core 0.6.0; `ApplianceDatePicker` and `ApplianceDateRangePicker` open their plate from the label and
  the key together; at large text a key grows with its words, as Material's buttons do.

## 0.3.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `ApplianceListTile`, `ApplianceMenuRow` and
  `ApplianceSheetAction`; `ApplianceTime` goes.

## 0.2.1

- Stands on ui_core 0.4.1; `ApplianceErrorState` stands on the faceplate of `ApplianceEmptyState`;
  `ApplianceThemeData.copyWith(colors:)` recolours the text theme and keeps its family, package and sizes;
  `ApplianceChevronPainter` has a const constructor; the example app resolves from pub.dev alone.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `ApplianceRadioGroup` and `ApplianceSegmentedButton` are Flutter's
  `RadioGroup`, each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `ApplianceTooltip` is
  Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.5

- Hover and keyboard focus brighten the fitted pilot lamps, legends and bezels; stands on ui_core 0.3.4 and uses
  ui_core_test 0.1.4 for qualification; `ApplianceSegmentedButton` reads as a group of radios, the chosen position
  checked; the component inventory's radio group specimen is an `ApplianceRadioGroup`, read as two radios.

## 0.1.4

- Date pickers show the month, digits and date order from the reader’s ui_core localization. For example, 20 November 2026 reads «٢٠ نوفمبر ٢٠٢٦» in Arabic. Date ranges use the same words and show both years when they cross New Year.
- Requires ui_core 0.3.3 and uses ui_core_test 0.1.3 for qualification.

## 0.1.3

- A time picker speaks the reader's language, from ui_core's words; `ApplianceTimePicker.semanticLabel` is a
  `String?`, null by default; a radio and a checkbox read as Flutter's do.

## 0.1.2

- `ApplianceStepper` takes a `step` (one by default); large text, as Material copes with it.

## 0.1.1

- A selected radio keeps its lamp centred; the toast glass follows its bezel; confirmation buttons, navigation keys,
  delivery stages and timeline timestamps make room for larger text; chart axes follow the system text size;
  empty-state messages are shown on a smooth panel, and their number display grows with the text.

## 0.1.0

- Initial release with light and dark themes, form controls, responsive navigation, dialogs, sheets and interactive charts.
- Includes the Larder example app.
