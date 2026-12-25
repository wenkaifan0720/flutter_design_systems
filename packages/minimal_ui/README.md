# minimal_ui

Minimal is a design system for Flutter in the manner of shadcn/ui: neutral surfaces, hairlines instead of boxes,
tabular figures and one accent colour, across a full set of navigation, forms, dense lists and tables, overlays and
charts, in light and dark mode, in its own palette or one you build.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Minimal on a 1024 × 768 desktop in light mode: the book list on hairlines beside the open book's form, and the sidebar with its destinations.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_light.webp" width="25.2%" alt="Minimal on a 375 × 812 phone in light mode: the book list with status tags on hairline rows, above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Minimal on a 1024 × 768 desktop in dark mode: the same list and form on near-black neutrals with one blue accent.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Minimal on a 375 × 812 phone in dark mode: the book list and the tab bar on near-black neutrals.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal) · [API
reference](https://pub.dev/documentation/minimal_ui/latest/)

## Install

```sh
flutter pub add minimal_ui
```

## A first app

```dart
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Books',
    home: MinimalScaffold(
      topBar: MinimalAppBar(title: 'Books'),
      body: MinimalListTile(title: Text('Middlemarch')),
    ),
  ),
);
```

On Flutter 3.50 and later, `flutter create` writes a `main.dart` that imports material_ui and builds a `MaterialApp`:
replace both with the import and the `MinimalApp` above.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings that choose between Minimal's palette and the app's own green.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, app shell, shell action, layout, scaffold, page, sheet page, page route, fade route, app bar, action bar, tab bar, navigation bar, navigation rail, navigation drawer, toolbar and more |
| Forms | button, icon button, button group, split button, toggle group, link, kbd, form, form field, form section, form row, text field, text form field, text area, password field, search field, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | list section, list tile, meta row, divider, dismissible, refresh indicator, scroll area, resizable, reveal, data table, section, section header, swipe actions, property, description list, table, accordion, message bubble and more |
| Overlays | dialog, sheet, bottom sheet, action sheet, menu, popover, hover card, tooltip, tour |
| Feedback | snack bar, toaster, status view, segment bar, week dots, tag, badge, status badge, status icon, priority icon, banner, empty state, error state, loading state, skeleton, linear progress indicator and more |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, heatmap, scatter chart, gauge, stat, minimal chart palette |

## Colour

Minimal ships one palette, designed in light and dark mode: a blue accent on neutral greys.

```dart
MinimalApp(
  light: MinimalThemeData.from(primary: const Color(0xFF2F7D5B)),
  dark: MinimalThemeData.from(
    primary: const Color(0xFF5FB98E),
    brightness: Brightness.dark,
  ),
  home: const MinimalScaffold(
    topBar: MinimalAppBar(title: 'Books'),
    body: MinimalListTile(title: Text('Middlemarch')),
  ),
)
```

## Make it yours

Three levels, each over the one before it: the theme's values change every part at once, a part theme in
`MinimalThemeData.components` changes one kind of part across the app, and a part's own `style:` changes that part.

- **Light and dark.** `MinimalApp(brightness:)` (and `MinimalHost`'s) left null follows the platform;
  `Brightness.light` or `Brightness.dark` pins it.
- **Your own colours.** Build them as Colour shows and hand them to `light:` and `dark:`; one left null stays
  Minimal's.
- **Density.** `MinimalDensity.standard` (32 px controls, 44 px rows), `.comfortable` (one step tighter) and
  `.compact` (two steps, 28 px controls), or any `MinimalDensity(horizontal:, vertical:)`.
- **Corners.** `MinimalThemeData.shapeScheme` holds the corners every part reads (4, 8, 10, 14 and 18, and round), and
  `MinimalThemeData.shapeRanges` names the bands Minimal's own design keeps each step in, from square up to the most a
  control takes before it reads as a pill (8, 12, 14, 20 and 24).
- **Lines.** `hairline` is the rule between rows and under bars (1), `borderWidth` the border round a control, a field or a card
  (1), and `focusWidth` the focus ring (2).
- **Cards.** `cardTreatment` sets every card's: `outlined` (Minimal's, the card fill in a hairline border), `flat` (the
  muted fill inside the border), `inset` (the sunken fill inside the border), `raised` (the smallest shadow, no border) or `tinted`
  (the accent's tint, no border).
- **Depth.** `elevation` is the shadow under what floats (menus, popovers, toasts, sheets, dialogs):
  `MinimalElevation.of(brightness)` is Minimal's, `MinimalElevation.none` casts none.
- **Typeface and type.** `MinimalTypeface.app(sans:, mono:)` sets your fonts in place of the bundled Geist and Geist
  Mono; `MinimalTypeface(sans:, mono:)` takes ui_core `RawTypeface`s, cap heights and all.
- **Icons and your own marks.** A part takes its glyph as a widget.
- **Every style property, on every part.** `MinimalStyle` is ui_core's `RawStyle`: `fill`, `foreground`, `iconColor`,
  `edge`, `overlay`, `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  `textStyle`, `iconSize`, `mouseCursor` and `depth`, each resolved with the part's states (hovered, pressed, focused,
  selected, disabled, error, dragged).

One style over any theme, colours kept:

```dart
MinimalThemeData brand(MinimalThemeData theme) => theme.copyWith(
  shapeScheme: const MinimalShapes(radius: 10).scheme,
  density: MinimalDensity.comfortable,
  hairline: .5,
  cardTreatment: MinimalCardTreatment.flat,
  dividers: const MinimalDividers.rules(
    indent: EdgeInsetsDirectional.only(start: 52),
  ),
  components: theme.components.copyWith(
    primaryButton: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
    ),
    checkbox: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(20)),
    ),
  ),
);
```

One part in its own fill and room:

```dart
Widget saveButton(VoidCallback onSave) => MinimalButton(
  onPressed: onSave,
  style: MinimalStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? const Color(0xFF0B5F59)
          : const Color(0xFF0F766E),
    ),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(20)),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  ),
  child: const Text('Save'),
);
```
- **Presets.** `example/lib/presets/minimal_presets.dart` builds five from the public API, as code to copy: Console,
  Paper, Studio, Print and Folio.

## Good to know

- **Imports.** `package:minimal_ui/minimal_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:minimal_ui/minimal_parts.dart` carries what a part is
  built from, for parts of your own.
- **The app.** `MinimalApp` is the app, as `CupertinoApp` is Cupertino's.
- **On MaterialApp or CupertinoApp.** An app that keeps `MaterialApp` (from material_ui), `CupertinoApp` (from
  cupertino_ui) or a bare `WidgetsApp` mounts the host in its builder: `builder: (context, child) =>
  MinimalHost(child: child!)`. Minimal needs no Material or Cupertino words; an app with Material or Cupertino
  widgets gives theirs (`localizationsDelegates: GlobalMaterialLocalizations.delegates`).
- **The shell.** `MinimalAppShell` puts its destinations (`MinimalNavItem`s) in a tab bar at a phone's foot, in a rail
  from 600 wide and in a sidebar from 960.
- **Pages and rows.** A `MinimalScaffold` is a top bar, a body and a `footer` for the page's buttons.
- **Forms.** `MinimalTextFormField` is the form field: in a `MinimalForm`, `MinimalForm.submit(context)` checks every
  field, shows each error under its field and moves focus to the first, or saves each field and calls `onSubmitted`.
- **Which choice control.** One of two to four short words, all in view: `MinimalSegmentedButton` (one short word a
  segment).
- **Dialogs and toasts.** `showMinimalDialog` completes with the answer the dialog pops with: a `MinimalDialog` with a
  confirm and a cancel pops true or false, and null when dismissed.
- **Keyboard and focus.** Tab moves between controls; the arrow keys choose tabs, step through a chart's values and
  move in menus.
- **Touch and motion.** Every control reaches ui_core's tap target (`RawTapTargets.of(context).floorOn()`): 40 × 40
  for a finger, 24 × 24 for a pointer.
- **Languages and right to left.** Controls follow the reading direction.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Geist and Geist Mono use the SIL Open Font License 1.1. Lucide icons use
the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
