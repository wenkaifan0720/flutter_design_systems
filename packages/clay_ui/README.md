# clay_ui

Clay is a claymorphic design system for Flutter: soft, inflated controls of matte clay that float a little above a
pale background, lit from the top and shaded below, with one accent, across a full set of navigation, forms, lists,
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
      topBar: ClayTopBar(title: Text('Books')),
      body: ClayGroup(children: [ClayListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`ClayApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ClayApp.router` for a router, `locale`, `builder` and
the rest, as `CupertinoApp` does) and Clay's own: `theme`, `darkTheme`, `palette`, `brightness` (null follows the
device) and `density`.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with Clay's palette and two of the app's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, scaffold, screen, top bar, destination, navigation bar, navigation rail, sidebar, tab bar, split view, menu bar, breadcrumb, pagination, page dots and more |
| Forms | button, icon button, button group, toggle, toggle group, split button, link, form, form field, text field, text area, password field, search field, number field, otp field, input group, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | group, list tile, section header, groove, card, icon tile, description list, disclosure, disclosure group, swipe row, reorderable list, pull to refresh, tree, timeline, carousel, data table, accordion, message bubble and more |
| Overlays | dialog, sheet page, menu, context menu, popover, hover card, tooltip, tour |
| Feedback | banner, state view, tag, badge, skeleton, progress bar, progress ring, spinner, meter |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, heatmap, gauge, stat |

## Colour

Clay ships one palette, its own, by day and by night: white clay on a pale lilac background with a coral key
(`ClayColors.light`, `ClayColors.dark`, `ClayThemeData.clay(brightness)`).

- **Your brand's key.** `ClayThemeData.from(accent:, brightness:)` moulds Clay round one colour.
- **Every colour your own.** Start from `ClayColors.light()` or `ClayColors.dark()` (Clay's danger, success and
  pastels) and `copyWith` the background, the clay, the well, the text colours and the key; `ClayThemeData(colors:)`
  wears them.
- **A palette menu.** `ClayThemeData.defaultPalette` is Clay's own as a `RawNamedPalette` (an `id` to store, a `label`
  to show, `swatchesFor(brightness)`, its key first).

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

## Make it yours

Every value Clay draws is open.

- **Light and dark.** `ClayApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it.
- **Density.** `ClayDensity.standard` (the look's own, the tallest controls), `.comfortable` (one step in) and
  `.compact` (two steps in).
- **Corners and depth.** `ClayThemeData.shapeScheme` is the one source of Clay's corners and relief, drawn as given.
- **Relief.** `relief: ClayRelief(light:, shade:, shadow:, softness:)`, each a factor of Clay's own (1).
- **Sheen.** `sheen: ClaySheen.satin` (Clay's soft light, the default), `.matte` (chalky: the light spreads wide and
  dim) or `.gloss` (glazed: a bright streak across the lit side; `ClaySheen(kind:, strength:)` sets how bright).
- **Light.** `light: ClayLight.topStart` (the default, mirrored right to left), `.top` (straight down: the lit band
  runs along the top) or `.topEnd`.
- **Press.** `press: ClayPress.sink` (a pressed part sinks into the background and dents, the default), `.squash` (it
  shrinks a little where it stands) or `.none` (only its colours answer).
- **Typeface.** `typeface:` on `ClayThemeData` (and `ClayThemeData.from`, `.clay`, `.light` and `.dark`) takes
  ui_core's `RawTypeface(family:, package:, fallback:, capHeight:)`; `ClayThemeData.rubik` is the look's own.
- **Motion.** `motion: ClayMotion(press:, lift:, slide:, color:, panel:)`: how a press, a lift, a thumb or selection,
  a change of colour and a panel move, each a `RawMotion` (`RawMotion.spring`, `.timed` or `.none`).
- **One part, or one subtree.** Every part takes a `style:` (`ClayStyle`) over its part theme in `ClayThemeData`;
  `ClayTheme.of(context)` reads the theme in scope.
- **Presets.** `example/lib/presets/clay_presets.dart` builds five from the public API, as code to copy: Matte stone,
  Puffy toy, Studio lavender, Glossy candy and Paper cut.

## Surfaces

A group's slab tells the rows on it where they stand: `ClaySlabCorner.maybeOf(context)` gives its corner
(`radius`) and its outline (`shape`, when a style gives one), null off a slab. A row's plate and an open swipe row's
actions keep concentric with it, and a disclosure in a `ClayDisclosureGroup` stands on the group's slab. That is a
choice, `ClayMerge`: `separate` stands a part as it does on the background, in Clay's own corners or on a slab of
its own. Choose it for a subtree or one part (`ClayMergeScope`), or by kind of part in the theme. An app's own
container wraps its content in a `ClaySlabCorner`, and the rows inside keep to it as they do on a group's slab:

```dart
ClayThemeData.clay(Brightness.light).copyWith(
  merges: const ClayMerges(byKind: {ClayDisclosure: ClayMerge.separate}),
);

ClaySlabCorner(
  radius: 28,
  child: Column(children: [ClayListTile(title: const Text('Wi-Fi'), onTap: () {})]),
)
```

## Good to know

- **Imports.** `package:clay_ui/clay_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core types
  the parts take, so a page needs no other import; name icons from `package:lucide_icons_flutter/lucide_icons.dart`.
  `package:clay_ui/clay_parts.dart` carries what a part is built from, for parts of your own.
- **The app and the host.** `ClayApp` is the one mount: `ClayHost` (the theme for the brightness in force, the layer
  toasts show in, which `showClayToast` needs, and the background), Clay's page change, Clay's thin scroll bar on a
  desktop (`ClayScrollBehavior`), the default text style, ui_core's words and Flutter's widget words in the reader's
  language. Material or Cupertino widgets of your own under it read their own words: give `ClayApp` their localization
  delegates.
- **The shell.** `ClayScaffold` puts its destinations (`ClayDestination`s) in a floating dock along a phone's foot, a
  rail from 600 wide (`ClayMetrics.railBreakpoint`) and a sidebar from 1024.
- **Pages and rows.** A `ClayScreen` holds its body, its top bar and its `footer` to `maxWidth` from the start of the
  page's column (`ClayMetrics.readingWidth`, 640, for a form or a record), so the bar's actions end where the fields
  do.
- **Forms.** `ClayForm` is ui_core's `RawForm`. On a page with no text field, such as Settings, give each
  `ClayFormField` `inset: false`, so its label starts at its control's edge rather than where a field's words would.
- **Dialogs and toasts.** `showClayDialog` returns what each `ClayDialogAction` pops with; Escape, a tap beside it or
  system back give null.
- **Keyboard and focus.** Keyboard focus brings a 2 px rim of the focus colour up inside a part's own edge.
- **Touch and motion.** Every target is at least 40 dp, ui_core's minimum, for a finger and a pointer.
- **Contrast and text size.** Words read clearly on every surface by day and by night, and scale with the platform's
  text size.
- **Languages and right to left.** The light falls from the top start corner in either direction.
- **Dates.** A `ClayDatePicker` with a null `value` is an optional date; a chosen day prints in the app's locale (Oct
  2, 2026 in English, 2 Oct 2026 with `Locale('en', 'GB')` in `supportedLocales`), as
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)` writes it elsewhere on the page.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.7.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
