# cyberdeck_ui

Cyberdeck is a design system for Flutter cut like a cyberdeck: every part a flat box with its corners cut off at 45°,
sized to the part, condensed capitals for words, a chosen thing inverted to a block of the fill ink and the keyboard's
focus as small pips at the cut corners, across navigation, forms, lists, overlays and charts, night first, each night
with its day.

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
flutter pub add cyberdeck_ui
```

## A first app

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() => runApp(
  const CyberdeckApp(
    home: CyberdeckScreen(
      topBar: CyberdeckAppBar(title: 'Books'),
      body: CyberdeckListTile(title: Text('Stoner')),
    ),
  ),
);
```

`CyberdeckApp` is the whole app: Cyberdeck's theme by night and by day, its page change, its words and each language's
reading direction, with no other import. On Flutter 3.50 or later a new project's `lib/main.dart` imports material_ui
and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures, in one file: three destinations, a book list
that opens each book beside it on a wide window and on its own page on a phone, a form that checks its answers and
takes a date, a dialog answered, and settings with Cyberdeck's palette and Shelf's own. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) opens the full gallery: an overview, Shelf's screens (wide desktop layouts from 1200 and live
English and Arabic), every part on a page of its own, live effects controls, the parts inventory and the state sheet.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `CyberdeckApp` (`.router`), `CyberdeckHost`, `CyberdeckPageRoute`, `CyberdeckPage`, `CyberdeckScaffold` (`.branches`), `CyberdeckScreen`, `CyberdeckAppBar`, `CyberdeckStatusStrip`, `CyberdeckReadout`, `CyberdeckTabBar`, `CyberdeckBreadcrumb`, `CyberdeckPagination`, `CyberdeckStepProgress`, `CyberdeckPageDots`, `CyberdeckMenuBar`, `CyberdeckCommandPalette`, `showCyberdeckCommandPalette` |
| Forms | `CyberdeckButton` (`.primary`, `.text`), `CyberdeckIconButton`, `CyberdeckButtonGroup`, `CyberdeckToggleGroup`, `CyberdeckSplitButton`, `CyberdeckLink`, `CyberdeckKbd`, `CyberdeckTextField`, `CyberdeckSearchField`, `CyberdeckPasswordField`, `CyberdeckInputGroup`, `CyberdeckOtpField`, `CyberdeckNumberField`, `CyberdeckSelect`, `CyberdeckCombobox`, `CyberdeckTagInput`, `CyberdeckCheckbox`, `CyberdeckCheckboxListTile`, `CyberdeckRadio`, `CyberdeckRadioGroup`, `CyberdeckPaletteSwatch`, `CyberdeckSwitch`, `CyberdeckSwitchListTile`, `CyberdeckSlider`, `CyberdeckRangeSlider`, `CyberdeckSegmentedButton`, `CyberdeckChip`, `CyberdeckRating`, `CyberdeckFileUpload`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker`, `CyberdeckCalendar`, `CyberdeckWheelPicker`, `CyberdeckColorPicker`, `CyberdeckFormField` |
| Lists and data | `CyberdeckCard`, `CyberdeckHazard`, `CyberdeckListTile`, `CyberdeckDataFrame`, `CyberdeckListHeader`, `CyberdeckSectionHeader`, `CyberdeckDisclosure`, `CyberdeckTable`, `CyberdeckDataTable`, `CyberdeckDivider`, `CyberdeckScrollArea`, `CyberdeckSplitView`, `CyberdeckCarousel`, `CyberdeckReorderableList`, `CyberdeckSwipeActions`, `CyberdeckRefreshIndicator`, `CyberdeckTreeView`, `CyberdeckTimeline`, `CyberdeckAvatar`, `CyberdeckAvatarGroup`, `CyberdeckMedia`, `CyberdeckDescriptionList` |
| Overlays | `CyberdeckDialog`, `showCyberdeckDialog`, `CyberdeckSheet`, `showCyberdeckBottomSheet`, `CyberdeckSideSheet`, `showCyberdeckSideSheet`, `CyberdeckActionSheet`, `showCyberdeckActionSheet`, `CyberdeckPopover`, `CyberdeckHoverCard`, `CyberdeckTooltip`, `CyberdeckMenu`, `CyberdeckContextMenu` |
| Feedback | `CyberdeckToaster`, `showCyberdeckToast`, `CyberdeckBanner`, `CyberdeckEmptyState`, `CyberdeckStatusView`, `CyberdeckBadge`, `CyberdeckTag`, `CyberdeckProgressBar`, `CyberdeckSpinner`, `CyberdeckSkeleton`, `CyberdeckMeter` |
| Charts | `CyberdeckLineChart`, `CyberdeckBarChart`, `CyberdeckAreaChart`, `CyberdeckDonutChart`, `CyberdeckSparkline` |

## Colour

Cyberdeck ships one palette, its own, acid: an acid-yellow `fill` for the main action and whatever is chosen, a cyan
`line` for outlines and focus, a magenta `mark` for charts and counts, on near-black by night and on pale paper by
day. `CyberdeckThemeData.of(brightness)` is its theme, what `CyberdeckApp` and `CyberdeckHost` show, and
`CyberdeckThemeData.defaultPalette` names it for a picker as a `RawNamedPalette` (an `id` to store, a `label` to show
and `swatchesFor(brightness)`, its three inks).

- **Your own palette.** Give `CyberdeckApp(palette:)` a `RawNamedPalette` of your own, such as `const
  RawNamedPalette(id: 'neon', label: 'Neon', swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)])`: its swatches are the fill, the line and
  the mark by day and by night (`CyberdeckThemeData.fromPalette`). The words on the fill take the page's ink or the
  ground's, whichever reads better, and the line's words are toned until they read 4.5:1 on every surface.
  `CyberdeckThemeData.from(brightness:, fill:, line:)` takes a brand's inks directly, and `CyberdeckApp(theme:,
  darkTheme:)` takes the two themes.
- **A picker.** `CyberdeckPaletteSwatch(palette: palette)` draws a palette as a settings choice shows it: a small cut
  plate of its inks, the fill ink first and widest, edged and ruled in the ink of the words around it so every ink shows
  on any ground by night and by day, a chosen row's fill block too. The example's settings offer Cyberdeck's palette and
  Shelf's own, the swatch after each name as a `CyberdeckRadioGroup<RawNamedPalette>`'s `secondaryOf`.
- **Checking it.** ui_core_test checks a palette as the package's tests check the default: `DesignContrastCheck` reads
  a screen's drawn words against their ground (4.5:1 for words, 3:1 for icons and edges).
- **Ready-made palettes.** The [docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/)
  show five more (ice, magenta, toxic, amber and flare), each designed by night and by day, as code to copy.

## Make it yours

- **Night and day.** `CyberdeckApp(brightness:)` left null follows the device; `Brightness.dark` or
  `Brightness.light` pins it. `theme` and `darkTheme` given to the app are used as they are.
- **Your own inks.** `CyberdeckThemeData.from(brightness: Brightness.dark, fill: brand)` builds a theme on a brand's
  own fill. Words never take a palette's ink on the ground except as `lineInk`, toned to read 4.5:1.
- **Your own face.** `CyberdeckThemeData.from(fontFamily:)` sets the type in an app's face: a variable face with a
  width axis condenses the capitals as Saira does, `fontCapHeight` (its cap height over its units per em) centres the
  labels on its capitals, and its letters fall back to `fontFamilyFallback`, then to Cyberdeck's Arabic face.
- **Effects.** Every decorative layer is set by `CyberdeckEffects`, on `CyberdeckThemeData.effects` or
  `CyberdeckApp(effects:)`. `CyberdeckEffects.full` (the default) is the whole cockpit: grid and bay, frame brackets,
  connecting traces, hazard stripes, ruler ticks, section indices and boxed readouts. `.quiet` keeps a faint grid,
  hazard tape, section indices and boxed readouts; `.plain` is a flat ground with the cut controls alone. `copyWith`
  sets one layer at a time: `grid` (`CyberdeckGrid.on`, `.faint`, `.off`), `frameBrackets`, `connectors`,
  `hazardStripes`, `rulerTicks`, `sectionIndices` and `readoutCasing`. No preset turns off the cuts, the condensed
  capitals, the inverted selection or the focus pips, and none breaks a contrast, touch-target or right-to-left rule.
- **Corners.** Each part starts from its own bevel on `CyberdeckThemeData.shapeScheme`: 4 for a tag or a key cap, 6
  for a chip or a checkbox, 10 for a button or a field, 16 for a card, 18 for a dialog or a sheet, with 1 px edges;
  `shapeScheme: RawShapeScheme(corners: cyberdeckShapeScheme.corners.scaled(1.25))` cuts a quarter deeper, each step
  held to its band. `CyberdeckThemeData(cuts:)` picks which corners every part cuts: `CyberdeckCuts.all` (the
  default), `.top`, `.bottom` or `.diagonal` (the top corner at the reading start and the bottom one at its end); a tab
  keeps its top pair over its panel. A style's `corners` takes a step per corner through ui_core's `RawCorners`
  (`none` to `extraLarge`; `full` is held to `extraLarge`), start and end mirrored right to left. Cyberdeck's shape
  law holds them symmetric: across the part, top for bottom, or about the middle. A corner given alone takes its
  mirror across the part (`RawCorners(topEnd: RawCorner.none)` squares the top pair), and corners given that are still
  uneven take the start side's. Buttons, icon buttons, text fields, checkboxes, switches, chips, tabs, segments, list
  rows, destinations, cards, dialogs and toasts take them; a style's `shape` wins, and the radio keeps its diamond.
- **Edges.** `CyberdeckThemeData(lineStyle:)` draws every part's edge `CyberdeckLineStyle.solid` (the default),
  `.dashed` (dashes spaced evenly round the cut) or `.doubled` (two lines a stroke apart; a part under 24 px across
  keeps one), at `shapeScheme`'s stroke of 1 or 2 and in the part's own ink. There is no glow (the look has no
  depth) and no corner-only bracket edge (the corners are where the focus pips show).
- **One part, or one subtree.** Every part takes a `style` (`CyberdeckStyle`) over its theme slot, and interactive
  parts take a `statesController` to hold states for inspection.
- **Pages.** A page cuts in from the reading end in 220 ms: `CyberdeckApp` pushes `home`, `routes` and every page
  pushed by name with `CyberdeckPageRoute`; push your own with `CyberdeckPageRoute(builder:)`, or `CyberdeckPage` in a
  router's page list.

## Good to know

- **Imports.** `package:cyberdeck_ui/cyberdeck_ui.dart` holds every part and re-exports ui_core (`RawForm`,
  `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts) and Flutter's widgets
  (`package:flutter/widgets.dart`), so a file of Cyberdeck's parts needs no other import. cyberdeck_ui depends on
  material_ui and cupertino_ui for its text field's copy and paste menu and re-exports neither, so an app on
  `CyberdeckApp` imports neither. The faces, painters and helpers the parts are drawn with (`CyberdeckFace`,
  `cyberdeckBorder`, `CyberdeckHazardPainter`, `cyberdeckContrast` and the rest), for a part of your own, are in
  `package:cyberdeck_ui/cyberdeck_parts.dart`.
- **Icons.** Cyberdeck draws no icons of its own, so every part that shows one takes a `Widget` (an `Icon`, an SVG, a
  painted glyph), sized and inked by the part, as Material's parts do: a `CyberdeckDestination`'s `icon` and
  `selectedIcon`, a menu item's, an action sheet item's, an empty state's, a dialog's. The parts are drawn for Lucide's
  glyphs: add lucide_icons_flutter (`flutter pub add lucide_icons_flutter`) for `LucideIcons.library`,
  `LucideIcons.settings` and the rest, as the example does.
- **Words.** Titles, labels and tabs are `String`s: Cyberdeck sets them in its condensed, cap-centred capitals and
  drops the capitals right to left, which it can do only with the words themselves. Where a part holds content
  rather than lettering (a list tile's title and subtitle, a button's child, a chip's, a dialog's content) it takes a
  `Widget`. A toast stays at least 4 s, and 10 s with an action.
- **The app.** `CyberdeckApp` mounts Cyberdeck over the app, as `CupertinoApp` mounts Cupertino: `theme` and
  `darkTheme` (or a `palette`'s by night and by day) in the `brightness` asked for (null follows the device), the
  `effects`, Cyberdeck's page change for `home`, `routes` and every page pushed by name, the layer toasts show in
  (`showCyberdeckToast`), the body's type as the default text style, and a scroll that stretches at its end on Android
  and shows Cyberdeck's flat bar on a desktop. `CyberdeckApp.router` takes a `routerConfig` instead. Call `await
  cyberdeckLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is
  set in Saira and Share Tech Mono rather than a system face.
- **Under another app.** An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts `CyberdeckHost`
  in its `builder`, above the navigator: the theme for the brightness in force, the effects, the toasts' layer and
  Cyberdeck's page change for every route a `MaterialApp` pushes. A `WidgetsApp` also takes Cyberdeck's route,
  `pageRouteBuilder: <T>(settings, builder) => CyberdeckPageRoute<T>(settings: settings, builder: builder)`.
- **Reading the theme.** Under the app or the host, `context.cyberdeckTheme` (or `CyberdeckTheme.of(context)`) is the theme in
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
- **Dialogs and toasts.** `showCyberdeckDialog` returns what the dialog is popped with; a `CyberdeckDialog`, a
  `CyberdeckButton`, a `CyberdeckMenuItem` or an action sheet's item with `isDestructiveAction` marks a destructive act. `showCyberdeckToast` says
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
- **Languages and right to left.** Give `CyberdeckApp` the locales it speaks in `supportedLocales`: it brings ui_core's
  words, dates and digits in 30 languages and each language's reading direction. Under a `MaterialApp`, give it
  `localizationsDelegates: [...GlobalMaterialLocalizations.delegates, RawWidgetsLocalizations.delegate]`. Cuts mirror right to left. The
  gallery adds its own delegate for its English and Arabic screens and draws Arabic in the bundled Noto Kufi Arabic,
  mirrored, with no positive tracking so the letters stay joined.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. cyberdeck_ui depends on ui_core
^1.0.0 and re-exports it with Flutter's widgets, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the
`Raw*` parts come with the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Saira, Share Tech Mono and Noto Kufi Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are
in `THIRD_PARTY_NOTICES/`.
