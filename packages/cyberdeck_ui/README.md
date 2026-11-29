# cyberdeck_ui

Cyberdeck is a design system for Flutter cut like a cyberdeck: every part a flat box with its corners cut off at 45°,
sized to the part, condensed capitals for words, a chosen thing inverted to a block of the fill ink and the keyboard's
focus as small pips at the cut corners, across navigation, forms, lists, overlays and charts, night first in six
palettes, each with a day.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_light.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by day: a side column of places, the book list beside the open book's form, boxes cut at 45°, a yellow Save on a pale ground.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_light.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by day: the book list with cut-corner status tags on a pale ground, above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by night: the same list and form on near-black, their edges lit in yellow and cyan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_dark.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by night: the book list and the navigation bar on near-black.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=cyberdeck) · [API reference](https://pub.dev/documentation/cyberdeck_ui/latest/)

## Install

```sh
flutter pub add cyberdeck_ui material_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => CyberdeckHost(child: child!),
    home: const CyberdeckScreen(
      topBar: CyberdeckAppBar(title: 'Books'),
      body: CyberdeckListTile(title: Text('Stoner')),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures, in one file: three destinations, a book list
that opens each book beside it on a wide window and on its own page on a phone, a form that checks its answers and
takes a date, a dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) opens the full gallery: an overview, Shelf's screens (wide desktop layouts from 1200 and live
English and Arabic), every part on a page of its own, live effects controls, the parts inventory and the state sheet.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `CyberdeckHost`, `CyberdeckScaffold` (`.branches`), `CyberdeckScreen`, `CyberdeckAppBar`, `CyberdeckStatusStrip`, `CyberdeckReadout`, `CyberdeckTabBar`, `CyberdeckBreadcrumb`, `CyberdeckPagination`, `CyberdeckStepProgress`, `CyberdeckPageDots`, `CyberdeckMenuBar`, `CyberdeckCommandPalette`, `showCyberdeckCommandPalette` |
| Forms | `CyberdeckButton` (`.primary`, `.text`), `CyberdeckIconButton`, `CyberdeckButtonGroup`, `CyberdeckToggleGroup`, `CyberdeckSplitButton`, `CyberdeckLink`, `CyberdeckKbd`, `CyberdeckTextField`, `CyberdeckSearchField`, `CyberdeckPasswordField`, `CyberdeckInputGroup`, `CyberdeckOtpField`, `CyberdeckNumberField`, `CyberdeckSelect`, `CyberdeckCombobox`, `CyberdeckTagInput`, `CyberdeckCheckbox`, `CyberdeckCheckboxListTile`, `CyberdeckRadio`, `CyberdeckRadioGroup`, `CyberdeckSwitch`, `CyberdeckSwitchListTile`, `CyberdeckSlider`, `CyberdeckRangeSlider`, `CyberdeckSegmentedButton`, `CyberdeckChip`, `CyberdeckRating`, `CyberdeckFileUpload`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker`, `CyberdeckCalendar`, `CyberdeckWheelPicker`, `CyberdeckColorPicker`, `CyberdeckFormField` |
| Lists and data | `CyberdeckCard`, `CyberdeckHazard`, `CyberdeckListTile`, `CyberdeckDataFrame`, `CyberdeckListHeader`, `CyberdeckSectionHeader`, `CyberdeckDisclosure`, `CyberdeckTable`, `CyberdeckDataTable`, `CyberdeckDivider`, `CyberdeckScrollArea`, `CyberdeckSplitView`, `CyberdeckCarousel`, `CyberdeckReorderableList`, `CyberdeckSwipeActions`, `CyberdeckRefreshIndicator`, `CyberdeckTreeView`, `CyberdeckTimeline`, `CyberdeckAvatar`, `CyberdeckAvatarGroup`, `CyberdeckMedia`, `CyberdeckDescriptionList` |
| Overlays | `CyberdeckDialog`, `showCyberdeckDialog`, `CyberdeckSheet`, `showCyberdeckBottomSheet`, `CyberdeckSideSheet`, `showCyberdeckSideSheet`, `CyberdeckActionSheet`, `showCyberdeckActionSheet`, `CyberdeckPopover`, `CyberdeckHoverCard`, `CyberdeckTooltip`, `CyberdeckMenu`, `CyberdeckContextMenu` |
| Feedback | `CyberdeckToaster`, `showCyberdeckToast`, `CyberdeckBanner`, `CyberdeckEmptyState`, `CyberdeckStatusView`, `CyberdeckBadge`, `CyberdeckTag`, `CyberdeckProgressBar`, `CyberdeckSpinner`, `CyberdeckSkeleton`, `CyberdeckMeter` |
| Charts | `CyberdeckLineChart`, `CyberdeckBarChart`, `CyberdeckAreaChart`, `CyberdeckDonutChart`, `CyberdeckSparkline` |

## Palettes

`CyberdeckThemeData.palettes` holds six palettes, each by night and by day, with three inks that keep their jobs:
`fill` for the main action and whatever is chosen, `line` for outlines and focus, `mark` for charts and counts.

- **Acid** (`acid`, the default): an acid-yellow fill, a cyan line, a magenta mark.
- **Ice** (`ice`): a cyan fill and line, a yellow mark.
- **Magenta** (`magenta`): a magenta fill, a cyan line, a yellow mark.
- **Toxic** (`toxic`): a lime fill, a violet line, a cyan mark.
- **Amber** (`amber`): an amber fill, a bone line, a red-orange mark.
- **Flare** (`flare`): a bone-white fill (ink by day), an orange line, a cyan mark.

Each is a `RawNamedPalette`, ready for a palette picker: an `id` to store, a `label` to show and
`swatchesFor(brightness)`. The example's settings show them in a `CyberdeckRadioGroup<RawNamedPalette>` whose
`secondaryOf` draws each palette's swatches after its name; the first swatch is the fill ink, so outline each one in
`colors.edge`, 1 px wide, and it still shows where it stands on that ink, as on a chosen row's block. Hand the chosen
one to `CyberdeckHost(palette:)`; `CyberdeckThemeData.preset(id, brightness)` builds any one by night or by day.

## Make it yours

- **Night and day.** `CyberdeckHost(brightness:)` left null follows the device; `Brightness.dark` or
  `Brightness.light` pins it. `theme` and `darkTheme` given to the host are used as they are.
- **Your own inks.** `CyberdeckThemeData.from(brightness: Brightness.dark, fill: brand)` builds a theme on a brand's
  own fill. Words never take a palette's ink on the ground except as `lineInk`, toned to read 4.5:1.
- **Effects.** Every decorative layer is set by `CyberdeckEffects`, on `CyberdeckThemeData.effects` or
  `CyberdeckHost(effects:)`. `CyberdeckEffects.full` (the default) is the whole cockpit: grid and bay, frame brackets,
  connecting traces, hazard stripes, ruler ticks, section indices and boxed readouts. `.quiet` keeps a faint grid,
  hazard tape, section indices and boxed readouts; `.plain` is a flat ground with the cut controls alone. `copyWith`
  sets one layer at a time: `grid` (`CyberdeckGrid.on`, `.faint`, `.off`), `frameBrackets`, `connectors`,
  `hazardStripes`, `rulerTicks`, `sectionIndices` and `readoutCasing`. No preset turns off the cuts, the condensed
  capitals, the inverted selection or the focus pips, and none breaks a contrast, touch-target or right-to-left rule.
- **Corners.** Each part starts from its own bevel on `CyberdeckThemeData.shapeScheme`: 4 for a tag or a key cap, 6
  for a chip or a checkbox, 10 for a button or a field, 16 for a card, 18 for a dialog or a sheet, with 1 px edges. A
  style's `corners` takes a step per corner through ui_core's `RawCorners` (`none` to `extraLarge`; `full` is held to
  `extraLarge`), start and end mirrored right to left; keep them the same top and bottom on each side, such as cut top
  corners over square bottom ones. Buttons, icon buttons, text fields, checkboxes, switches, chips, tabs, segments,
  list rows, destinations, cards, dialogs and toasts take them; a style's `shape` wins, and the radio keeps its
  diamond.
- **One part, or one subtree.** Every part takes a `style` (`CyberdeckStyle`) over its theme slot, and interactive
  parts take a `statesController` to hold states for inspection.
- **Pages.** Give `MaterialApp` `theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders:
  cyberdeckPageTransitions))`: a page cuts in from the reading end in 220 ms.

## Good to know

- **Imports.** `package:cyberdeck_ui/cyberdeck_ui.dart` holds every part and re-exports ui_core (`RawForm`,
  `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts) and Flutter's widgets
  (`package:flutter/widgets.dart`), so a file of Cyberdeck's parts needs no other import.
  `package:material_ui/material_ui.dart` brings `MaterialApp`; import it where a file needs it, rather than
  `package:flutter/material.dart`. material_ui is Flutter's Material library as a package of its own; a project made
  on Flutter 3.50 or later already depends on it.
- **Icons.** A `CyberdeckDestination` takes an `IconData`, and the parts are drawn for Lucide's glyphs, so the install
  line adds lucide_icons_flutter (`LucideIcons.library`, `LucideIcons.settings` and the rest). Parts that take a glyph
  take an `Icon`.
- **The host.** `CyberdeckHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, the effects and the layer toasts show in (`showCyberdeckToast`). It works under `MaterialApp`,
  `CupertinoApp` and `WidgetsApp`. Call `await cyberdeckLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()`
  and before `runApp` so the first frame is set in Saira and Share Tech Mono rather than a system face.
- **Reading the theme.** Under the host, `context.cyberdeckTheme` (or `CyberdeckTheme.of(context)`) is the theme in
  force: `colors` holds the inks (`fill`, `line`, `mark`, `ink` and the rest) and `colors.brightness` says night or
  day; `textTheme` holds the type (`title`, `heading`, `body`, `mono`, `caption` and the rest) for an app's own
  widgets, and `effects` the HUD layers.
- **The shell.** `CyberdeckScaffold` puts its destinations in a navigation bar under 600 wide, a rail to 1024 and a
  side column past it (`modeForWidth` changes where); pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `CyberdeckScaffold.branches` keeps each destination's pages, a phone's bar stepping away
  for a pushed page (`hideBarOnPush`). A bottom sheet stands on the shell's navigation bar on a phone, covering a
  page's footer, and opens as a centred dialog on a tablet or a desktop.
- **Pages and rows.** A `CyberdeckScreen` holds its top bar, its body (held to `maxWidth`, 1040 by default) and its
  `footer`; a `CyberdeckAppBar` takes an `onBack` for a pushed page. A `CyberdeckListTile` pushes its page with
  Flutter's own route; `selected` inverts the row whose book is open beside the list into a block of the fill ink, its
  words in `onFill`, and a `CyberdeckTag` in `trailing` gives its status. Nothing chosen gains a ring or a tint.
- **Row actions.** `CyberdeckSwipeActions` holds a row's actions behind it; confirm a delete in a dialog. A pointer
  drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a
  visible action for the same command too: a trailing menu or key (the example's open book also has Delete in its
  bar).
- **Forms.** `CyberdeckTextField` is a form field itself: under ui_core's `RawForm` its `validator`, `onSaved` and
  `autovalidateMode` take part when the form's `submit()` checks and saves the fields and when `reset()` puts them
  back, and an `errorText` you give wins over the form's. `CyberdeckSelect`, `CyberdeckDatePicker`,
  `CyberdeckCheckbox`, `CyberdeckSwitch`, `CyberdeckRadioGroup`, `CyberdeckSegmentedButton` and `CyberdeckSlider` keep
  their own value: they take a value and a change callback from the app's state, and the app checks and puts them back
  itself. The example checks on save without a form, each problem in its field's `errorText`. A control without a
  field's frame takes its label, help and error from a `CyberdeckFormField`.
- **Dialogs and toasts.** `showCyberdeckDialog` returns what the dialog is popped with; a `CyberdeckDialog` with
  `isDestructive` and a `CyberdeckButton` with `isDestructiveAction` mark a destructive act. `showCyberdeckToast` says
  what happened, a bar of the fill ink at its start.
- **Focus and motion.** Focus shows as corner pips for the keyboard only (Tab, a hardware keyboard, switch access),
  never after a tap or a click: two on a checkbox, four round the radio's diamond, one at each corner elsewhere,
  trimmed to a small L at square corners. The clamps at the corners of cards, fields and outlined buttons are not
  focus: they are the `frameBrackets` effect, drawn at rest in `CyberdeckEffects.full` and off in `.quiet` and
  `.plain`. Fields, checkboxes and switches carry corner locks of the line ink at rest; where the focus ink is that
  ink or near it (by night, and Ice and Amber by day), the pips take the words' ink, or the line's ink for words where
  that is near it too, so focus never reads as rest. Hover and press change in 70 ms; under Reduce Motion every change
  is a fade or instant.
- **Touch.** Every target is at least 40 by 40, ui_core's floor.
- **Languages and right to left.** Give the app `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]` and the locales it speaks: Material's words from material_ui (so no
  `flutter_localizations`) and ui_core's words, dates and digits in 30 languages. Cuts mirror right to left. The
  gallery adds its own delegate for its English and Arabic screens and draws Arabic in the bundled Noto Kufi Arabic,
  mirrored, with no positive tracking so the letters stay joined.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. cyberdeck_ui depends on ui_core
^0.9.0 and re-exports it with Flutter's widgets, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the
`Raw*` parts come with the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Saira, Share Tech Mono and Noto Kufi Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are
in `THIRD_PARTY_NOTICES/`.
