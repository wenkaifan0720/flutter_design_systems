# sketch_ui

Sketch is a design system for Flutter drawn in pencil on calm paper: every line, circle and icon drawn by a steady
hand (each frame round a regular shape: a box, a pill or a circle, never a blob), titles and keys hand-lettered, text
and numbers in a calm print, the main action, an error and the chosen option drawn twice, across navigation, forms,
lists, overlays and charts, in light and dark mode.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_light.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop in light mode: the book list in pencil-drawn boxes on paper beside the open book, hand-lettered headings, a blue Read button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_light.webp" width="25.2%" alt="Sketch on a 375 × 812 phone in light mode: the book list drawn in pencil on paper, with hatched status tags, above a row of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop in dark mode: the same list and open book drawn in light pencil on dark paper.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_dark.webp" width="25.2%" alt="Sketch on a 375 × 812 phone in dark mode: the pencil-drawn book list and its row of places on dark paper.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=sketch) · [API
reference](https://pub.dev/documentation/sketch_ui/latest/)

## Install

```sh
flutter pub add sketch_ui
```

That is all an app needs: `SketchApp` is the app, so it needs no other design system. A project made from
Flutter 3.50's template imports material_ui in `lib/main.dart`; replace that file with the first app below.
`SketchIcon(SketchIcons.bookOpen)` draws one of Lucide's icons by hand, as
Sketch's own parts draw theirs; `SketchIcons` holds about a hundred (navigation, actions, status), and they are
Lucide's `IconData`, so no icon package is needed for them. For the rest of Lucide, `flutter pub add
lucide_icons_flutter` and import `package:lucide_icons_flutter/lucide_icons.dart`: a `SketchIcon` draws any other
icon as given.

## A first app

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    home: SketchScreen(
      topBar: SketchAppBar(title: Text('Books')),
      body: SketchListTile(title: Text('Stoner')),
    ),
  ),
);
```

`SketchApp` is an app on Flutter's widgets layer, as `CupertinoApp` is: it lays Sketch's light and dark themes,
its page change for `home`, `routes` and named routes (push a `SketchPageRoute` for any other page), its scroll
behaviour, the toasts, and ui_core's localizations in the app's language (right to left in Arabic and Hebrew).

`example/lib/main.dart` grows this into Shelf, a reading list in one file to copy as the start of an app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, page, scroll behavior, scaffold, screen, app bar, navigation bar, navigation rail, side navigation, tab bar, breadcrumb, pagination, step progress, page dots, toolbar and more |
| Forms | button, icon button, button group, split button, link, kbd, text field, search field, password field, input group, otp field, number field, select, combobox, tag input, file upload, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | card, list tile, list group, section header, disclosure, table, data table, divider, scroll area, split view, carousel, reorderable list, swipe row, pull to refresh, tree, timeline, accordion, message bubble and more |
| Overlays | dialog, sheet, popover, hover card, tooltip, menu, context menu, tour |
| Feedback | toaster, banner, badge, tag, progress bar, spinner, skeleton, status view, meter |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, scatter chart, heatmap, gauge, stat |

## Colour

Sketch ships one palette, its own, in light and dark mode: warm paper, a graphite pencil and a blue pen
(`SketchColors.light` and `SketchColors.dark`, which `SketchThemeData.light()` and `.dark()` wear and `SketchApp` uses
when it is given no theme).

```dart
final day = SketchThemeData(
  colors: SketchColors.light.copyWith(accent: const Color(0xFF0F766E)),
);
final night = SketchThemeData(
  colors: SketchColors.dark.copyWith(
    accent: const Color(0xFF6FD1C4),
    onAccent: const Color(0xFF07211E),
  ),
);
runApp(SketchApp(theme: day, darkTheme: night, home: const SketchScreen(body: SizedBox())));
```

## Make it yours

Start from a preset below, or from Sketch's own theme, and change what you need.

- **Day and night.** `SketchApp(brightness:)` (or `SketchHost(brightness:)`) left null follows the device;
  `Brightness.light` or `Brightness.dark` pins it.
- **Your own colours and typefaces.** `SketchThemeData.from(brightness:, accent:)` builds the colours from a brand's
  colour and can set the typefaces, each apart, as `RawTypeface`s.
- **The pen.** `SketchThemeData.pen` is the tool every frame's line, its second pass and every rule is drawn with.
- **The paper.** `SketchThemeData.paper` is the sheet a `SketchScreen` stands on: `SketchPaper.plain` (the look's),
  `SketchPaper.ruled(gap:, margin:)`, `.grid(gap:)`, `.dots(gap:)` or `.image(DecorationImage)` (kraft, a board, a
  photo of a page).
- **Effects.** `SketchThemeData.effects` (or `SketchHost(effects:)`) holds the decorative layers.
- **Hatching.** `SketchEffects.hatch` is a `SketchHatch`: its `pattern` (`hachure`, the look's, `crossHatch`,
  `zigzag`, `dots`, `dashed` or `solid`, a flat tint), its strokes' `spacing` and `weight` (shares of each patch's
  own) and the `angle` they rise at.
- **A drawn shadow.** `SketchThemeData.shadow` (none by default: paper lies flat) gives raised parts (a card, a list
  group, a dialog, a sheet, a menu's panel, a toast) their outline again under them, `offset` toward the inline end
  and down (mirrored right to left), filled solid or hatched with a `SketchHatch`, in the part's line unless you give
  a `color`.
- **Corners.** Sketch's own corners are square: every step of its scale (`SketchShapes.scheme`) is 0, and only
  `RawCorner.full` rounds (a pill, a circle).
- **Sizes.** `SketchThemeData.metrics` holds the parts' heights and sizes (`SketchMetrics.standard`: 44 high keys, 48
  high fields, a 20 checkbox, a 50 by 28 switch...), each taken as given, and `density` moves the controls together.
- **Icons.** `SketchIcon` is an `Icon` that draws one of `SketchIcons` with the pencil (a line a little off its
  course, a circle not quite closed).
- **The pencil.** `SketchFrame` draws any widget's frame from a `SketchDecoration` (its paper, its line, a second pass, a
  tint, hatching and a drawn shadow), and `SketchRule` one line along a side.
- **Presets.** `example/lib/presets/sketch_presets.dart` builds five from the public API, as code to copy: Marker,
  Draftsman, Print hand, Notebook and Blueprint.

## Good to know

- **Imports.** `package:sketch_ui/sketch_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:sketch_ui/sketch_parts.dart` carries what a part is built
  from, for parts of your own.
- **Icons are `IconData`.** Sketch draws its icons itself: a part that shows a glyph (a destination, a menu item, a
  segment, a chip, a banner) takes the glyph's `IconData` and draws it in pencil through `SketchIcon`, so the same
  wobble, weight and plain-effects setting reach every icon on the page.
- **On MaterialApp.** An app that keeps `MaterialApp` (or `CupertinoApp`, or `WidgetsApp`) puts `SketchHost` in its
  `builder` above the navigator.
- **Fonts.** Caveat (the hand) and Shantell Sans (the print) come with the package and need no setup.
- **The shell.** `SketchScaffold` puts its destinations (`SketchDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024.
- **Pages and rows.** A `SketchScreen` holds its top bar, its body (held to `maxWidth` from the start edge) and its
  `footer`.
- **Row actions.** `SketchSwipeRow` holds a row's actions behind it; in a `SketchListGroup` it slides inside the
  group's line, which stays whole.
- **Forms.** `SketchTextField` (one line or many) and `SketchPasswordField` are form fields themselves and validate
  themselves.
- **Menus, tooltips and the palette.** A `SketchTooltip` round a `SketchMenu`'s or a `SketchPopover`'s key stays
  hidden while the menu or the popover is open, and hides when its control is pressed until the pointer or the focus
  leaves it.
- **Focus and accessibility.** Focus after a key is drawn in the part, never a ring.
- **Languages and right to left.** Give `SketchApp` the locales the app speaks (`supportedLocales`).

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.5.0 and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself,
as the 5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Caveat, Shantell Sans and Noto Sans Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license; `SketchIcons`
carries the strokes of 105 Lucide icons, redrawn by the pencil, under the same notices. Full notices are in
`THIRD_PARTY_NOTICES/`.
