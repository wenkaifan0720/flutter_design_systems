# lacquer_ui

Lacquer is a design system for Flutter in Art Deco lacquer, black and red lacquer, eggshell and shagreen strung with
brass as its only line: cards and dialogs step twice at each corner inside a double brass border that holds their
ornament, buttons, chips and fields stay square with a brass trim at the rim, and keyboard focus is inlaid in brass
inside the part rather than a ring, across a full kit of navigation, forms, lists, overlays and charts, by night and
by day, in Laque noire or a lacquer of your own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_light.webp" width="72.7%" alt="Lacquer on a 1024 × 768 desktop by day: Folio's library on sycamore, a side column of places, the book being read framed in brass lines, red tabs.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_light.webp" width="25.2%" alt="Lacquer on a 375 × 812 phone by day: the book being read framed in brass lines, red tabs and the reading list, above a bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Lacquer on a 1024 × 768 desktop by night: the same library in black lacquer, brass lines round its cards, a brass button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_dark.webp" width="25.2%" alt="Lacquer on a 375 × 812 phone by night: the framed book, the tabs and the list in black lacquer and brass, above a bar of places.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer) · [API reference](https://pub.dev/documentation/lacquer_ui/latest/)

## Install

```sh
flutter pub add lacquer_ui
```

## A first app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(
  const LacquerApp(
    home: LacquerScreen(
      topBar: LacquerAppBar(title: 'Library'),
      body: LacquerListTile(title: 'Stoner'),
    ),
  ),
);
```

`LacquerApp` is the whole app: Lacquer's theme by night and by day, its page change, its toasts, its words and each
language's reading direction, with no other import. On Flutter 3.50 or later a new project's `lib/main.dart` imports
material_ui and builds a `MaterialApp`; replace it with this. Under an app of another kind, put `LacquerHost` in its
`builder:`.

`example/lib/main.dart` grows this into a small app of three places to copy from: a list, a book's page, a form with a
date and a switch row, and settings with Laque noire and a lacquer of the app's own, each with its swatch. `example/lib/gallery.dart` (`flutter run
-t lib/gallery.dart`) is Folio, a reading log and the app in the pictures (its Library): the Overview, the Library, a
book's page, the form that adds one (and the same form with an error), Notes, Settings, removing a book, moving it to
another shelf and the reader's progress in charts. The Overview ends in a page for every group of parts and the
Inventory. Folio speaks English and Arabic: `?lang=ar` (or `?dir=rtl`) opens it in Arabic, right to left.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `LacquerApp`, `LacquerHost`, `LacquerPageRoute`, `LacquerPage`, `LacquerScaffold` (`.branches`), `LacquerScreen`, `LacquerAppBar`, `LacquerNavigationBar`, `LacquerNavigationRail`, `LacquerNavigationDrawer`, `LacquerTabBar`, `LacquerBreadcrumb`, `LacquerPagination`, `LacquerStepProgress`, `LacquerPageDots`, `LacquerMenuBar`, `LacquerCommandPalette` |
| Forms | `LacquerButton` (`.primary`, `.text`), `LacquerIconButton`, `LacquerButtonGroup`, `LacquerToggleGroup`, `LacquerSplitButton`, `LacquerLink`, `LacquerKbd`, `LacquerTextField`, `LacquerTextArea`, `LacquerSearchField`, `LacquerPasswordField`, `LacquerInputGroup`, `LacquerOtpField`, `LacquerNumberField`, `LacquerSelect`, `LacquerCombobox`, `LacquerTagInput`, `LacquerFileDrop`, `LacquerField`, `LacquerCheckbox`, `LacquerCheckboxListTile`, `LacquerRadio`, `LacquerRadioGroup`, `LacquerPaletteSwatch`, `LacquerSwitch`, `LacquerSwitchListTile`, `LacquerChip`, `LacquerChipGroup`, `LacquerSegmentedButton`, `LacquerSlider`, `LacquerRangeSlider`, `LacquerRating`, `LacquerDatePicker`, `LacquerDateRangePicker`, `LacquerTimeField`, `LacquerCalendar`, `LacquerWheelPicker`, `LacquerTimePicker`, `LacquerColorPicker` |
| Lists and data | `LacquerCard`, `LacquerListTile`, `LacquerListGroup`, `LacquerSectionHeader`, `LacquerDisclosure`, `LacquerDisclosureGroup`, `LacquerTable`, `LacquerDataTable`, `LacquerDivider`, `LacquerScrollArea`, `LacquerSplitView`, `LacquerCarousel`, `LacquerReorderableList`, `LacquerSwipeRow`, `LacquerPullToRefresh`, `LacquerTree`, `LacquerTimeline`, `LacquerAvatar`, `LacquerAvatarGroup`, `LacquerMedia`, `LacquerDescriptionList`, `LacquerFrameBand`, `LacquerFan`, `LacquerSpeedLines`, `LacquerZigzagBand`, `LacquerEggshellBand`, `LacquerLozenge`, `LacquerSeal`, `LacquerDecoBorder` |
| Overlays | `LacquerDialog`, `showLacquerDialog`, `LacquerPanel`, `LacquerSheet`, `showLacquerBottomSheet`, `showLacquerSideSheet`, `showLacquerActionSheet`, `LacquerPopover`, `LacquerHoverCard`, `LacquerTooltip`, `LacquerMenu`, `LacquerContextMenu`, `showLacquerCommandPalette` |
| Feedback | `LacquerToaster`, `showLacquerToast`, `LacquerBanner`, `LacquerBadge`, `LacquerTag`, `LacquerProgressBar`, `LacquerSpinner`, `LacquerSkeleton`, `LacquerStatusView`, `LacquerMeter` |
| Theme | `LacquerTheme`, `AnimatedLacquerTheme`, `LacquerThemeData`, `LacquerColors`, `LacquerTextTheme`, `LacquerOrnament` |
| Charts | `LacquerLineChart`, `LacquerAreaChart`, `LacquerBarChart`, `LacquerPieChart`, `LacquerSparkline` |

## Colour

Lacquer ships one lacquer, **Laque noire** (`LacquerThemeData.defaultPalette`): black lacquer by night, sycamore by
day, strung with brass and choosing in red lacquer. `LacquerThemeData.of(brightness)` is its theme.

A lacquer of your own is three colours, by day and by night: the page's lacquer, the brass and the red lacquer of the
main action. Write it as a `RawNamedPalette` (an `id` to store, a `label` to show, its swatches in that order) and
`LacquerThemeData.fromPalette(palette, brightness)` builds its theme; `LacquerApp(palette:)` and `LacquerHost(palette:)`
take it as they are. The ground's hue and tone carry the cards, the dialogs, the sunk well and the hairlines, each its
own step from the page; the words keep their ivory and step only until they read; the brass, the lacquer and the
status inks are toned only as far as they must be to hold 4.5:1 for words and 3:1 for marks. `LacquerColors.from`
takes the same three colours one by one (`ground:`, `metal:`, `lacquer:`), any left out staying Laque noire's.

```dart
const indigo = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
);
```

To let a reader choose, give a `LacquerRadioGroup` the palettes, with `secondaryOf` putting each one's
`LacquerPaletteSwatch` at its row's end, as the example's settings do: a 40 by 16 cut plate of its inks, ground first,
strung apart in brass and rimmed 3:1 or more on its lacquer, by night and by day. Each row stays one radio to a screen
reader, named by its words. The docs site shows five more lacquers after the Deco lacquerers' materials (Laque rouge,
Coquille, Galuchat, Macassar and Lapis), each written this way.

## Make it yours

- **Night and day.** `LacquerApp(brightness:)` (or `LacquerHost(brightness:)`) left null follows the device;
  `Brightness.dark` or `Brightness.light` pins it, and the change moves on a calm spring. `theme` and `darkTheme`
  given to the app are used as they are.
- **Your own lacquer and face.** `LacquerThemeData.from(brightness:, ground:, metal:, lacquer:, fontFamily:)` builds a
  theme from a brand's colours and its face (see Colour); a page reads its colours from
  `context.lacquerTheme.colors`.
- **Ornament.** `LacquerThemeData.ornament` (or `LacquerHost(ornament:)`) sets how much ornament an app wears.
  `LacquerOrnament.full` (the default) is the look as drawn: ribbed stringing on cards, dialogs, sheets and the band
  under the app bar, restrained trim on the small parts, speed lines after a section's title, a press that polishes
  toward brass, the switch in grained ebony and shagreen. `.quiet` keeps the frame's two strings alone, the restrained
  trim and the section rules, with half the polish and flat materials. `.plain` is the identity alone: the two
  strings, no trim, no section rules, a press that shades without polishing. `copyWith` sets one layer: `frame`
  (`ribbed`, `chevron`, `pearl`, `meander`, `rope`, `stepped`, `scallop`, `plain`), `trim` (`restrained`, `rich`, `none`), `sectionRules`, `polish` (1 down to
  0) and `grain`. The brass line, the lacquer fill, the turned hardware and the inlaid focus stay in every setting, as
  do the contrast, the touch floor and right to left. The ornament animates with the theme (`AnimatedLacquerTheme`):
  the polish moves, the other layers switch half way.
- **Corners.** Lacquer keeps ui_core's shape scheme (`LacquerThemeData.shapeScheme`) inside its own bands
  (`LacquerThemeData.shapeLimits`), a value outside brought to the nearest edge: extra small 1 (0 to 4) for a checkbox
  and the plaque under the chosen tab, small 2 (0 to 6) for buttons, chips and fields, medium 12 (6 to 14) for a
  card's stepped corner, two steps of 6, and large 16 (8 to 18) for a dialog's and a sheet's, two steps of 8; extra
  large 18 (10 to 22) is held for later. The stroke is 1 (to 1.5). Lacquer is flat: relief is a sheen and a rim, never
  a raised shadow, and the radio, the switch and the slider's turned thumb are fixed. A part's `style` takes one step
  on all four corners (`RawCorners.all`), from none to medium; corners that differ are brought back to one. A
  style's `shape` is held the same way: a rounded rectangle keeps its radius up to medium's, and a pill, a circle or
  uneven corners draw the part's own outline in the shape's side.
- **One part, or one subtree.** A part's look comes from, first to last: its own `style` (`LacquerStyle`), its kind's
  style on the theme (`buttonStyle`, `textFieldStyle`, `toggleStyle`, `tagStyle`, `tabStyle`, `sliderStyle`,
  `progressStyle`, `navigationStyle` and the rest), the theme, and Lacquer's own drawing. These parts take a
  `style`: `LacquerAppBar`, `LacquerButton`, `LacquerButtonGroup`, `LacquerCard`, `LacquerCheckbox`, `LacquerChip`,
  `LacquerCombobox`, `LacquerDatePicker`, `LacquerDateRangePicker`, `LacquerDialog`, `LacquerIconButton`,
  `LacquerInputGroup`, `LacquerLink`, `LacquerListTile`, `LacquerNumberField`, `LacquerOtpField`,
  `LacquerPasswordField`, `LacquerProgressBar`, `LacquerRangeSlider`, `LacquerSearchField`, `LacquerSectionHeader`,
  `LacquerSegmentedButton`, `LacquerSelect`, `LacquerSheet`, `LacquerSlider`, `LacquerSplitButton`, `LacquerSwitch`,
  `LacquerTabBar`, `LacquerTag`, `LacquerTagInput`, `LacquerTextArea`, `LacquerTextField`, `LacquerTimeField`,
  `LacquerToaster` and `LacquerToggleGroup`. The navigation takes the theme's `navigationStyle`. Each part's `style`
  says which of its fields it reads; a `shape` or `corners` is held to Lacquer's corners (above). `LacquerTheme` (or
  `AnimatedLacquerTheme`, which moves to the new theme on a spring) re-themes a subtree, as a dark card on a light page.
- **Pages.** `LacquerApp` pushes every page with Lacquer's page change, and `LacquerPageRoute` (as
  `MaterialPageRoute` is Material's) and `LacquerPage` (for a router) push one by hand; under Reduce Motion a page
  change is a fade. Under a `MaterialApp`, give its theme `PageTransitionsTheme(builders: lacquerPageTransitions)`.

## Good to know

- **Imports.** `package:lacquer_ui/lacquer_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so `Widget`, `Text` and `Column` come with it. It holds every part and re-exports ui_core (`RawForm`,
  `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so an app on `LacquerApp` needs no other import.
  lacquer_ui depends on material_ui and cupertino_ui for its text field's copy and paste menu and re-exports neither.
  Lacquer's parts draw Lucide's glyphs; for icons of your own add lucide_icons_flutter
  (`flutter pub add lucide_icons_flutter`) and `import 'package:lucide_icons_flutter/lucide_icons.dart';` beside the
  look's import. `package:lacquer_ui/lacquer_parts.dart` holds `LacquerInventory.registry`, every shared component
  with a live specimen, and the helpers a component copied out of the package needs;
  `package:lacquer_ui/lacquer_host.dart` holds the host's pieces. Both follow semantic versioning with the main
  library, so until 1.0.0 a minor release may break any of the three and says how to move.
- **The host.** `LacquerHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, the ornament and the layer toasts show in (`showLacquerToast` needs it). A `CupertinoApp` or a
  `WidgetsApp` takes it in the same place. Call `await lacquerLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Marcellus and Jost.
- **The shell.** `LacquerScaffold` puts its destinations (`LacquerDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024; pass the current one in `selectedIndex` and change it in `onDestinationSelected`.
  `LacquerScaffold.branches` keeps a stack of pages for each destination. The current destination and the chosen tab
  stand on a lacquer plaque. The scaffold's and `LacquerNavigationDrawer`'s `header` stands in the title's face, its
  first baseline on the app bar title's beside it, so `Text('Shelf')` is enough; the app bar's band keeps to the page,
  and the side column is its own lacquer, closed by its brass string. A bottom sheet stands on the bar of destinations
  on a phone, covering a screen's footer, and opens as the dialog on a desktop (from 1024).
- **Pages and rows.** A `LacquerScreen` holds its top bar, its body (held to `maxWidth`; give a form's screen
  `maxWidth: 640` on a desk) and its `footer`; the body starts 24 px under the app bar's band, so a page needs no top
  inset of its own. A `LacquerAppBar` takes an `onBack` for a pushed page. `LacquerListTile`s stand in a ruled
  `LacquerListGroup`, each pushing its page with Flutter's own route, `selected` marking the open one. On a wide
  screen a `LacquerDescriptionList` stands each term's small capitals on the baseline of the words beside it. A
  screen's one main action stays on the page, as the primary button or in the app bar: Lacquer has every shared
  component but the floating action button.
- **Row actions.** `LacquerSwipeRow` holds a row's actions behind it; confirm a removal in a dialog. A pointer drags
  the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a visible
  action for the same command too: a trailing menu or key.
- **Forms.** `LacquerTextField`, `LacquerTextArea`, `LacquerPasswordField` and `LacquerInputGroup` are form fields
  themselves and validate themselves. Put them in ui_core's `RawForm(onSubmitted: ...)` and have Save call
  `RawForm.of(context).submit()` from a `Builder` under the form (or keep a `GlobalKey<RawFormState>`): `submit()`
  runs every `validator`, and when all are fine runs each `onSaved` and then `onSubmitted`; otherwise it shows each
  error, moves the focus to the first wrong field and tells a screen reader how many need attention. `reset()` puts
  the fields back. `LacquerSelect`, `LacquerDatePicker`, `LacquerCheckbox`, `LacquerRadioGroup`, `LacquerSwitch`,
  `LacquerSegmentedButton` and `LacquerSlider` keep their own value: they take a value and a change callback from the
  app's state, and the app checks and puts them back itself. `LacquerField` gives a label, help and error round any
  control. `LacquerSwitchListTile` and `LacquerCheckboxListTile` keep a list row's inset, 14 in from both ends; among
  a form's fields give them `contentPadding: EdgeInsets.zero`, so the words stand on the labels' edge and the switch
  on the fields' end.
- **Dates.** A date field writes the day in the app's locale ("Nov 23, 2026" in English); write a day the same way in
  your own words with `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
- **Charts.** Hover, a finger or the arrow keys pick a point, and a screen reader hears the data.
- **Dialogs, menus and loading.** From 600 wide a `LacquerDialog`'s actions follow its words: centred under a
  `crown`ed dialog's centred title, at the row's end when `crown` is false (as on a desk's bottom sheet); below 600
  they share the row. A `LacquerTooltip` hides when its control takes a press until the pointer or the focus leaves
  it, and stays hidden while the `LacquerMenu` or `LacquerPopover` its key opened is open. `LacquerCommandPalette`
  lights only the row the keys are on; a row under the pointer takes the lit row's faint polish without its brass end
  lines. A `LacquerSkeleton` breathes in the hairline's tone, never louder than a row's own line.
- **Accessibility.** Every part answers its keys, pointer and screen reader, at a 44 px control height and a 40 px
  touch floor, with text up to 200%. Focus shows under the keyboard alone, as slim brass lines inside the part,
  nothing behind words.
- **Languages and right to left.** Give `LacquerApp` the languages it speaks in `supportedLocales`: it brings
  ui_core's words, dates and digits in 30 languages (Arabic's ١٢٣ in Arabic) and each language's reading direction.
  Under a `MaterialApp`, give it `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]`. Right to left, the light
  comes from the top start, the ornament mirrors and Lacquer sets its words without tracking so Arabic's letters join;
  Marcellus and Jost have no Arabic, so Lacquer bundles Amiri, a naskh face, as the fallback of every style it gives.
  Words in the platform's face fall back as the platform does. A name set inside a sentence goes in the locale's
  quotation marks («» in Arabic, “” in English) and between a first-strong isolate (U+2068) and its pop (U+2069), so
  it keeps its own order. A `LacquerOtpField` with no name of its own is named by ui_core's words ("One-time code" in
  English) in the app's language.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. lacquer_ui depends on ui_core
^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; the main library carries Flutter's widgets too. It builds on material_ui, cupertino_ui and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Marcellus, Jost and Amiri use the SIL Open Font License 1.1. Lucide icons
use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
