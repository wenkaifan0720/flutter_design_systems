# clay_ui

Clay is a claymorphic design system for Flutter: soft, inflated controls of matte clay that float a little above a
pale ground, lit from the top and shaded below, with one accent, across a full kit of navigation, forms, lists,
overlays and charts, by day and by night, in Clay's own colours or your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_light.webp" width="72.7%" alt="Clay on a 1024 × 768 desktop by day: a sidebar, the book list on a soft clay slab beside the open book's form, puffy fields, a coral Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_light.webp" width="25.2%" alt="Clay on a 375 × 812 phone by day: the book list on a clay slab with status tags, above a floating dock.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Clay on a 1024 × 768 desktop by night: the same list and form moulded in dark clay, a coral Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_dark.webp" width="25.2%" alt="Clay on a 375 × 812 phone by night: the book list and the floating dock in dark clay.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay) · [API
reference](https://pub.dev/documentation/clay_ui/latest/)

## Install

```sh
flutter pub add clay_ui
```

## A first app

```dart
import 'package:clay_ui/clay_ui.dart';

void main() => runApp(
  const ClayApp(
    home: ClayScreen(
      topBar: ClayTopBar(title: 'Books'),
      body: ClayGroup(children: [ClayListTile(title: 'Stoner')]),
    ),
  ),
);
```

`ClayApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ClayApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Clay's own: `theme`, `darkTheme`, `palette`, `brightness` (null follows the
device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in its pubspec: swap
`MaterialApp` for `ClayApp`, drop the material_ui import, and remove the dependency if nothing else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with Clay's palette and two of the app's own. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Steady, a habit tracker built from Clay's parts, then every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ClayApp` (`.router`), `ClayHost`, `ClayPageRoute`, `ClayScaffold` (`.branches`), `ClayScreen`, `ClayTopBar`, `ClayDestination`, `ClayNavigationBar`, `ClayNavigationRail`, `ClaySidebar`, `ClayTabBar`, `ClaySplitView`, `ClayMenuBar`, `ClayBreadcrumb`, `ClayPagination`, `ClayPageDots`, `ClayStepProgress`, `showClayCommandPalette` |
| Forms | `ClayButton` (`.filled`), `ClayIconButton`, `ClayButtonGroup`, `ClayToggle`, `ClayToggleGroup`, `ClaySplitButton`, `ClayLink`, `ClayForm`, `ClayFormField`, `ClayTextField`, `ClayTextArea`, `ClayPasswordField`, `ClaySearchField`, `ClayNumberField`, `ClayOtpField`, `ClayInputGroup`, `ClaySelect`, `ClayCombobox`, `ClayTagInput`, `ClayFileDrop`, `ClayCheckbox`, `ClayRadio`, `ClayRadioGroup`, `ClaySwitch`, `ClaySegmentedButton`, `ClayChip`, `ClaySlider`, `ClayRangeSlider`, `ClayRating`, `ClayColorPicker`, `ClayDatePicker`, `ClayDateRangePicker`, `ClayCalendar`, `ClayTimePicker`, `ClayTimeField`, `ClayWheelPicker` |
| Lists and data | `ClayGroup`, `ClayListTile`, `ClaySectionHeader`, `ClayGroove`, `ClayCard`, `ClayIconTile`, `ClayDescriptionList`, `ClayDisclosure`, `ClayDisclosureGroup`, `ClaySwipeRow`, `ClayReorderableList`, `ClayPullToRefresh`, `ClayTree`, `ClayTimeline`, `ClayCarousel`, `ClayDataTable`, `ClayTable`, `ClayAvatar`, `ClayAvatarGroup`, `ClayMedia`, `ClayKbd`, `ClayScrollArea`, `ClaySurface`, `ClayWell` |
| Overlays | `ClayDialog`, `showClayDialog`, `showClayBottomSheet`, `showClaySideSheet`, `showClayActionSheet`, `ClaySheetPage`, `ClayMenu`, `ClayContextMenu`, `ClayPopover`, `ClayHoverCard`, `ClayTooltip` |
| Feedback | `showClayToast`, `ClayBanner`, `ClayStateView`, `ClayTag`, `ClayBadge`, `ClaySkeleton`, `ClayProgressBar`, `ClayProgressRing`, `ClaySpinner`, `ClayMeter` |
| Charts | `ClayLineChart`, `ClayAreaChart`, `ClayBarChart`, `ClayPieChart`, `ClaySparkline` |

## Colour

Clay ships one palette, its own, by day and by night: white clay on a pale lilac ground with a coral key
(`ClayColors.light`, `ClayColors.dark`, `ClayThemeData.clay(brightness)`). `ClayApp` and `ClayHost` take it when given
no theme or palette.

- **Your brand's key.** `ClayThemeData.from(accent:, brightness:)` moulds Clay round one colour: the key keeps the
  brand's colour wherever Clay's dark or light words read on it at 4.5:1, its text ink and focus rim move to the
  nearest tones that keep AA, and icon tiles take the pastel nearest its hue (`ClayColors.paletteTint`).
- **Every colour your own.** Start from `ClayColors.light()` or `ClayColors.dark()` (Clay's danger, success and
  pastels) and `copyWith` the ground, the clay, the well, the inks and the key; `ClayThemeData(colors:)` wears them.
- **A palette menu.** `ClayThemeData.defaultPalette` is Clay's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, its key first). List it with the app's own in a `ClayRadioGroup`, with
  `ClayPaletteSwatch` (a ball of raised clay in the key, an icon's size) in `leadingOf`, as the example's settings
  do, and hand the chosen one to `ClayApp(palette:)`: `ClayThemeData.fromPalette` gives Clay's own for the default
  and moulds Clay round an own palette's first swatch.

```dart
final app = ClayApp(
  theme: ClayThemeData.from(
    accent: const Color(0xFF2F9E8F),
    brightness: Brightness.light,
  ),
  darkTheme: ClayThemeData.from(
    accent: const Color(0xFF3FB8A6),
    brightness: Brightness.dark,
  ),
  home: const ClayScreen(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. clay_ui's own suite runs them over Clay's palette and five more built this way, which
the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) gives as code to copy (mint,
sky, butter, peach and lavender).

## Make it yours

- **Light and dark.** `ClayApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. A change of brightness or palette moves across, as a Material app's theme change does.
- **A palette with your own settings.** `ClayApp(density:)` stands beside `palette` over the themes by day and by
  night; a `theme` or `darkTheme` you give is used as it is, the one you leave out being the palette's. The window's
  width changes neither: the parts follow it themselves.
- **Density.** `ClayDensity.standard` (the look's own, the tallest controls), `.comfortable` (one step in) and
  `.compact` (two steps in); left null, a palette's theme follows the platform, not the window's width: compact on
  macOS, Windows and Linux (a browser on one included), standard on Android and iOS.
- **Corners and depth.** `ClayThemeData.shapeScheme` is the one source of Clay's corners and relief: bars the extra
  small step (6, held to 4 to 8), a checkbox and a tag the small (9, 6 to 12), controls the medium (16, 12 to 20),
  groups, cards and menus the large (24, 18 to 30), dialogs and sheets the extra large (32, 24 to 40); balls, pills
  and the dock's destinations stay round. `depth` (1, held to 0.75 to 1.5) scales how far a part stands above the
  ground and how far a press sinks it. A value past its band is held at its end (a debug build says so); the
  continuous corner style is fixed, and there is no stroke. A style's `corners` takes one step on every corner
  (`RawCorners.all`), never square; Clay rounds evenly, so corners that differ are set aside, and a style's `shape`
  wins as given.
- **Typeface.** `ClayThemeData.from(fontFamily:)` sets another face; give its cap height over its size in
  `capHeightFactor:` (Rubik's is 0.70) so labels stay centred on their pills.
- **One part, or one subtree.** Every part takes a `style:` (`ClayStyle`) over its part theme in `ClayThemeData`;
  `ClayTheme.of(context)` reads the theme in scope. `ClaySurface` with `ClayFace` (and `AnimatedClaySurface`,
  `ClayWell`) draws parts of your own in the same clay.
- **Pages.** Under `ClayApp` every route takes Clay's page change, each platform's (the iOS swipe back included);
  push a page of your own with `ClayPageRoute(builder:)`. Under a `MaterialApp`, give it `theme:
  ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders: clayPageTransitions))`.

## Good to know

- **Imports.** `package:clay_ui/clay_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawForm`, `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a page of Clay's
  parts needs no other import. material_ui and cupertino_ui come with it as dependencies (a field is Flutter's Material
  text field underneath), not re-exported. Clay's parts draw
  Lucide's glyphs; for the app's own icons (a destination's) add lucide_icons_flutter and pass `LucideIcons`.
- **The app and the host.** `ClayApp` is the one mount: `ClayHost` (the theme for the brightness in force, the layer
  toasts show in, which `showClayToast` needs, and the ground), Clay's page change, Clay's thin scroll bar on a
  desktop (`ClayScrollBehavior`), the default text style, ui_core's words and the Material and Cupertino words a text
  field's menu needs. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `ClayHost` in its
  `builder`, above the navigator, and gets the same Clay, the page change aside (see Pages). Call
  `await clayLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is
  set in Rubik, the bundled face.
- **The shell.** `ClayScaffold` puts its destinations (`ClayDestination`s) in a floating dock along a phone's foot, a
  rail from 600 wide (`ClayMetrics.railBreakpoint`) and a sidebar from 1024; pass the current one in `selectedIndex`
  and change it in `onDestinationSelected`. `ClayScaffold.branches` keeps each destination's pages: a pushed page
  stands beside the rail or the sidebar while the dock steps away, back pops it, and choosing the destination again
  returns to its first page; the arrow keys move between destinations. Inside a branch, `Navigator.of(context)` is that
  destination's own navigator, so `popUntil((route) => route.isFirst)` brings a page two deep back to its first page. An `action`, the app's one key, stands at the
  dock's end and under the `brand` on a rail or a sidebar; the `brand` keeps its own size, so a rail (96 wide) shows a
  mark alone and a sidebar (264) its name beside it. `package:clay_ui/clay_host.dart` holds `ClayAppShell`, a frame
  round one page that a router or a preview chooses.
- **Pages and rows.** A `ClayScreen` holds its body, its top bar and its `footer` to `maxWidth` from the start of the
  page's column (`ClayMetrics.readingWidth`, 640, for a form or a record), so the bar's actions end where the fields
  do. A `ClayGroup` of `ClayListTile`s stands on one slab of clay, each pushing its own page; `selected: true` marks
  the row whose book is open beside the list, and a tile's `trailing` holds a tag or a control that keeps its own tap.
  A tag's four tones (`neutral`, `accent`, `success`, `danger`) stand apart by colour in every palette, by day and by
  night, as well as by their words. An icon tile with no tint of its own (the shell's brand mark, a row's `leading`)
  takes the palette's own pastel, so it follows the palette a reader chooses. A pushed page's top bar takes its way
  back from `ClayTopBar.autoLeading`: a back ball on a page, a close ball on a sheet. A list with nothing in it shows a
  `ClayStateView(state: ClayState.empty, ...)` in its place. A page with two keys (Edit and Delete) stacks them the
  page's width under 600 (`ClayMetrics.railBreakpoint`) and sets them side by side from there, as the example's book
  page does.
- **Row actions.** A `ClaySwipeRow` round a tile in the same group holds its actions behind it, the slab clipping the
  open row at its round outline; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but
  nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing
  menu or key (the example's open book also has Delete in its bar).
- **Forms.** `ClayForm` is ui_core's `RawForm`. `ClayTextField` is not a form field itself: wrap it in a
  `RawFormField` under a `ClayForm` and its `validator` and `onSaved` take part when the form's `submit()` checks and
  saves the fields and when its `reset()` puts them back; a failed submit shows every error, focuses the first and
  rechecks each as it is put right. `reset()` takes the errors away and restores each field's `initialValue` but
  leaves a controller's text, so clear the controllers after it. `ClaySelect`, `ClayDatePicker`,
  `ClaySegmentedButton`, `ClayRadioGroup`, `ClayCheckbox`, `ClaySwitch` and `ClaySlider` keep their own value: they
  take a value and `onChanged` from the app's state, and the app puts them back itself. Or check the answers on save
  without a form: each problem to its field's `errorText`, in words, and the focus to the first. Fields stand in a
  `Column` with `ClaySpacing.large` between them and take the column's width; a control that is not a field (a
  segmented button, a slider, a switch) takes its label and help from a `ClayFormField`, its words starting where a
  field's do (a yes-or-no answer may instead stand as a `ClayListTile` in a `ClayGroup`, the switch its `trailing` and
  `toggled:` set, so the whole row turns it, as the example's form does); a segmented button takes `expanded: true` to stand as wide as the fields. On a page with no text field,
  such as Settings, give each `ClayFormField` `inset: false`, so its label starts at its control's edge rather than
  where a field's words would. A slider says its value as a percentage unless given a `semanticFormatterCallback`. The
  page's one coral key stands in `ClayScreen.footer`: across a phone's foot, the page's width, in the thumb's reach;
  from 600 wide as wide as its words at the start of the page's column, right under the form's last field, and at the
  window's foot once the form is taller than the window.
- **Dates.** A `ClayDatePicker` with a null `value` is an optional date; a chosen day prints in the app's locale (Oct
  2, 2026 in English, 2 Oct 2026 with `Locale('en', 'GB')` in `supportedLocales`), as
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)` writes it elsewhere on the page.
- **Dialogs and toasts.** `showClayDialog` returns what each `ClayDialogAction` pops with; Escape, a tap beside it or
  system back give null. A destructive action takes the danger red (`isDestructiveAction`). `showClayToast` says what
  happened, with a way back (`actionLabel`, `onAction`) where there is one. It stands 4 seconds, 10 with an action
  (time to reach its key), and `persist: true` keeps it until it is dismissed; `duration:` sets another time.
  `ClayDialog(icon:)` sets a glyph over the title.
- **Icons are widgets.** A destination's `icon` and `selectedIcon`, a toolbar key's, a toggle's, a swipe action's, a
  tag's, a banner's, a status view's, a sheet action's, a menu item's and a command's icon, and a tree's `iconOf`, take
  a widget (`Icon(LucideIcons.sun)`, an image, a mark of the app's own), drawn at the part's icon size in its ink.
  Labels and titles stay `String`s: Clay centres them on their capitals in its own face (`RawCapCenter`).
- **Keyboard and focus.** Keyboard focus brings a 2 px rim of the focus colour up inside a part's own edge. Tab
  reaches each control; a radio group, a segmented button and a one-choice toggle group are one Tab stop whose arrows
  choose. A screen reader hears a checkbox, a radio and a switch as one, with its state, and a selected toggle as a
  selected button. A tooltip shows on focus as on a pointer's rest.
- **Touch and motion.** Every target is at least 40 dp, ui_core's floor, for a finger and a pointer. Dialogs, sheets,
  tabs, toasts and the navigation respect reduced motion. The soft shading is drawn from small masks blurred once and
  cached, so scrolling and pressing never blur anew.
- **Contrast and text size.** Text meets WCAG AA on every surface by day and by night, and scales with the platform.
- **Languages and right to left.** The light falls from the top start corner in either direction. Give `ClayApp`
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the controls' own words come in ui_core's 30
  languages, a right-to-left language lays out from the right, and figures write the reader's digits, Arabic-Indic in
  Arabic. A text field's menu (Copy, Paste) is in English; for it in the reader's language, add material_ui's
  `GlobalMaterialLocalizations.delegates` to `localizationsDelegates`, so no `flutter_localizations` is needed.
- **Testing.** Pump the page in a `ClayApp(home: ...)` (or under `ClayHost` in another app's `builder`) and `await
  clayLoadFonts()` in `setUpAll`. Icon-only keys
  are found by their tooltip (`find.byTooltip('Back')`), a destination as a tab in its set
  (`find.bySemanticsLabel('Books\nTab 1 of 3')`). The default 800 by 600 test surface is rail width and a page's body
  scrolls, so `ensureVisible` a key before tapping it.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. clay_ui depends on ui_core ^1.0.1
and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
