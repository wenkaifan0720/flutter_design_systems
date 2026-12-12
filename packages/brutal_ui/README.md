# brutal_ui

Brutal is a neo-brutalist design system for Flutter: square controls on a 4-pixel grid, 2-pixel rules, one flat block
of colour a screen and hard shadows under what you can press, across a full set of navigation, forms, lists, overlays
and charts, in its own palette or yours, by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by day: the book list in 2 px ruled rows beside the open book's form, an orange Save on a hard shadow.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_light.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by day: the book list in ruled rows with flat colour tags, above the bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by night: the same list and form on a near-black page, rules and shadows kept.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by night: the book list and the bar of places on a near-black page.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=brutal) · [API
reference](https://pub.dev/documentation/brutal_ui/latest/)

## Install

```sh
flutter pub add brutal_ui
```

## A first app

```dart
import 'package:brutal_ui/brutal_ui.dart';

void main() => runApp(
  const BrutalApp(
    home: BrutalScreen(
      topBar: BrutalAppBar(title: Text('Books')),
      body: BrutalListGroup(children: [BrutalListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`BrutalApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `BrutalApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Brutal's own: `theme`, `darkTheme`, `palette`, `brightness` (null follows
the device) and `density`.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Brutal's palette and two of the app's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, app shell, shell action, screen, scaffold, app bar, split view, navigation bar, navigation rail, side navigation, tab bar, menu bar, breadcrumb, pagination and more |
| Forms | button, icon button, floating button, split button, button group, link, form field, field label, field message, text field, password field, search field, code field, input group, combobox, tag input, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | list group, list tile, section header, swipe row, reorderable list, table, data table, description list, tree, block, surface, disclosure, rule, media, carousel, avatar, accordion, message bubble and more |
| Overlays | dialog, menu, popover, tooltip, hover card, tour |
| Feedback | tag, badge, notice, state view, progress bar, spinner, skeleton, meter, timeline |
| Charts | line chart, bar chart, area chart, pie chart, sparkline, heatmap, gauge, stat |

## Colour

Brutal ships one palette, its own, by day and by night: a signal orange and a lime lead block on a white page, black
words on every block (`BrutalColors.light`, `BrutalColors.dark`, `BrutalThemeData.light()` and `.dark()`).

- **Your brand's signal.** `BrutalThemeData.from(signal:, lead:, brightness:)` builds Brutal round your signal (the
  main button's colour) and lead block, with `blue:`, `pink:` and `violet:` for the other blocks.
- **Every colour your own.** Start from `BrutalColors.light()` or `BrutalColors.dark()` and `copyWith` the page, the
  surface, the text colours, the signal, the danger and the blocks; `BrutalThemeData(colors:)` wears them.
- **A palette menu.** `BrutalThemeData.defaultPalette` is Brutal's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, its signal first).

```dart
final app = BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const BrutalScreen(body: Text('Shelf')),
);
```

## Make it yours

Every value Brutal draws is open.

- **Light and dark.** `BrutalApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it.
- **Density.** `BrutalDensity.standard` (48 px controls), `.comfortable` (44) and `.compact` (40), set by
  `BrutalApp(density:)` over both brightnesses, or by `BrutalThemeData.light(density:)` and its kin.
- **The rule.** `BrutalThemeData(borderWidth:)` (2 by default; 0 draws none), `borderColor:` (the text colour when
  null) and `borderLine:`, `BrutalBorderLine.single` or `.double` (two lines in the rule's width).
- **The hard shadow.** `shadow: BrutalShadow(offset:, color:, fill:, spacing:, angle:)`: any offset (4, 4 by default,
  mirrored right to left), any colour (the text colour when null; a block's for a coloured shadow), and a fill.
- **Shape.** Square by default.
- **Each part's style.** Every part reads its `style:`, then its part theme (`framedButtonStyle`, `checkboxStyle`,
  `chipStyle` and the rest), then Brutal's own, for everything it draws.
- **Press.** `press: BrutalPress.sink` (a pressed part sinks into its shadow, the default), `.lift` (it rises and the
  shadow grows) or `.none`.
- **Focus.** `focusStyle: BrutalFocusStyle(form:, color:, width:, gap:)`: an inset bar (`BrutalFocusForm.bar`, the
  default), an `.outline` round the part, or `.none` for an app that marks focus its own way.
- **Typeface.** `BrutalThemeData(typeface:)` and `BrutalThemeData.from(typeface:)` take ui_core's
  `RawTypeface(family:, package:, fallback:, capHeight:)` for every part and the Material theme under them;
  `BrutalThemeData.spaceGrotesk` is the look's own.
- **Motion.** `motion: BrutalMotion(press:, color:, move:, overlay:)`: how a press, a change of colour, a thumb or
  indicator and an overlay move, each a `RawMotion` (`RawMotion.spring`, `.timed` or `.none`).
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:brutal_ui/brutal_parts.dart`, the shared helpers; use `brutal_ui.dart` everywhere else.

## Good to know

- **Imports.** `package:brutal_ui/brutal_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:brutal_ui/brutal_parts.dart` carries what a part is built
  from, for parts of your own.
- **The app and the host.** `BrutalApp` is the one mount: `BrutalHost` (Brutal's theme by day and by night, the palette,
  the page, the toasts), Brutal's page change, Brutal's scroll bar on a desktop (`BrutalScrollBehavior`), the default
  text style, ui_core's words and Flutter's widget words in the reader's language. Material or Cupertino widgets of your
  own under it read their own words: give `BrutalApp` their localization delegates.
- **The shell.** `BrutalAppShell` puts its places (`BrutalDestination`s, each an `icon` widget and a `label`) in a bar
  at a phone's foot, in a rail down the start from 600 wide and in a side list from 1024, with the app's `brand` (a
  `BrutalBrand`) at its head.
- **Pages and rows.** A `BrutalScreen` is a top bar, a body in the page's margins no wider than 1200, and an optional
  `footer` fixed on a rule at its foot.
- **Buttons.** `BrutalButton.filled` is the screen's one main action (the signal colour on its hard shadow),
  `BrutalButton` (framed) any other, `BrutalButton.text` quiet words.
- **Forms.** Brutal has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit, as
  Flutter's `Form` does with `TextFormField`.
- **Keyboard and focus.** Every control reports its role, label, value and state.
- **Pointer.** Under a mouse pointer a part on a hard shadow slides half way into it, and the press takes it home. A
  flat part's rule goes heavy: a field, a chip or a checkbox takes a second rule round it, and a segment, a row or a
  day takes a rule inside its edges, as a menu's row does. Nothing is tinted: Brutal has two inks, and a held part
  turns them over.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's minimum); a
  `RawTapTargetScope` above the theme sets an app's own.
- **Languages and right to left.** Under a right-to-left language rows, fields, menus, charts and navigation turn, the
  hard shadow falls toward the end, and parameters say start and end.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.5.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Space Grotesk uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
