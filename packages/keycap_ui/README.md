# keycap_ui

Keycap is a design system for Flutter that draws an app's controls as keycaps on a mechanical keyboard: sculpted keys
that travel down when pressed, choices that latch, and lists and fields in wells cut into the case, across a full set
of navigation, forms, lists, overlays and charts, in Keycap's classic colourway or one of your own, in light and dark
mode.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_light.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop in light mode: the book list in a well cut into the case beside the open book's form, a cobalt Save key.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_light.webp" width="25.2%" alt="Keycap on a 375 × 812 phone in light mode: the book list in a well with status tags, above a row of keys for the places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop in dark mode: the same list and form on a dark keyboard case, legends lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_dark.webp" width="25.2%" alt="Keycap on a 375 × 812 phone in dark mode: the book list and the row of place keys on the dark case.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=keycap) · [API
reference](https://pub.dev/documentation/keycap_ui/latest/)

## Install

```sh
flutter pub add keycap_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:keycap_ui/keycap_ui.dart';

void main() => runApp(
  const KeycapApp(
    home: KeycapScreen(
      topBar: KeycapAppBar(title: Text('Books')),
      body: KeycapListGroup(children: [KeycapListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`KeycapApp` is the whole app: Keycap's theme in light and dark mode, its case, its toasts, its page motion (the iOS swipe
back included), its localized strings and each language's reading direction, with no other import.

`example/lib/main.dart` grows this into Shelf, the app in the pictures.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, page, scaffold, destination, screen, app bar, page title, section header, split view, navigation bar, navigation rail, side navigation, tab bar, menu bar, toolbar and more |
| Forms | button, icon button, shortcut, split button, link, legend key, field, field label, field message, text field, password field, search field, otp field, input group, combobox, tag input, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | list group, list tile, swipe actions, reorderable list, table, data table, description list, tree, card, well, panel, cap, animated keycap cap, disclosure, divider, media, accordion, message bubble and more |
| Overlays | dialog, sheet, side sheet, action sheet, menu, context menu, popover, hover card, tooltip, tour |
| Feedback | toaster, tag, badge, banner, status view, empty state, progress bar, spinner, skeleton, meter, timeline |
| Charts | line chart, bar chart, area chart, donut chart, sparkline, scatter chart, heatmap, gauge, stat |

## Colour

Keycap's own colours are the default: Classic, cool grey alphas (the letter keys), slate modifiers and a cobalt key on
a pale case in light mode and the same keyboard in low light in dark mode (`KeycapThemeData.light()` and
`KeycapThemeData.dark()`, or `KeycapThemeData.of(brightness)`), which `KeycapApp` and `KeycapHost` use when you give
no theme.

```dart
KeycapApp(
  theme: KeycapThemeData.from(
    brightness: Brightness.light,
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
  ),
  darkTheme: KeycapThemeData.from(
    brightness: Brightness.dark,
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
  ),
  home: const KeycapScreen(
    topBar: KeycapAppBar(title: Text('Books')),
    body: KeycapListGroup(children: [KeycapListTile(title: Text('Stoner'))]),
  ),
)
```

## Make it yours

Every value Keycap draws is open.

- **Light and dark.** `KeycapApp(brightness:)` left null follows the platform; `Brightness.light` or `Brightness.dark`
  pins it.
- **Density.** `RawDensity.standard` (48 px keys), `.comfortable` (44) and `.compact` (40); `KeycapDensity` is the
  same type under Keycap's name.
- **Profile.** `profile:` sets every cap's walls and top.
- **Legends.** `legend:` prints a key button's text `KeycapLegendPlacement.centred` (the default), `.topStart` (as a
  keyboard's letters are) or `.bottomStart` (as its modifiers are).
- **Finish.** `finish:` sets the plastic on every cap's top: `KeycapFinish.smooth` (the default), `.pbt` (a fine matte
  grain), `.abs` (a gloss across the top) or any `KeycapFinish(sheen:, grain:)`.
- **Wells.** `wellDepth:` sets how deep the fields, the cards and the slots are cut into the case, 2 px by default.
- **Backlight.** `backlight:` lights `KeycapBacklight.accent` (the accent key's foot in dark mode, the default), `.off`,
  `.under` (every key's foot) or `.legends` (through every legend), in the colourway's light or any `color`, at any
  `strength`.
- **Corners.** `shapeScheme:` gives every cap, well and panel its corners.
- **Your own typeface.** `KeycapThemeData.from(typeface: RawTypeface(family:, package:, capHeight:, fallback:))` sets
  the type in an app's typeface (`KeycapTextTheme.rubik` is Keycap's own).
- **Glyphs.** Every glyph a part draws (the chevrons, a check, a close, a search, an empty state's mark) is drawn by
  role from `glyphs:`, ui_core's `RawGlyphs`.
- **Motion.** `motion: KeycapMotion(press:, release:, latch:, colour:, panel:, sheet:, theme:)` sets each token as
  ui_core's `RawMotion`, a spring or a time on a curve.
- **One part, or one subtree.** Every part has a part theme (`buttonStyle`, `selectStyle`, `wellStyle`, `treeStyle`
  and the rest) and takes a `KeycapStyle` of its own.
- **Words and pictures.** Every label, title and message takes a widget.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:keycap_ui/keycap_parts.dart`, the shared helpers; use `keycap_ui.dart` everywhere else.
- **Presets.** `example/lib/presets/keycap_presets.dart` builds six from the public API, as code to copy: Studio,
  Arcade, Console, Retro, Low profile and Typewriter.

## Good to know

- **Imports.** `package:keycap_ui/keycap_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:keycap_ui/keycap_parts.dart` carries what a part is built
  from, for parts of your own.
- **The app and the host.** `KeycapApp` is a `WidgetsApp` with Keycap installed, as `CupertinoApp` is Cupertino's.
- **The shell.** `KeycapScaffold` puts its destinations (`KeycapDestination`s) in a row of keys at a phone's foot, in
  a rail down the start from 600 wide and in a side column from 1024, with the app's `header` at its head
  (`KeycapScaffold.modeFor` says which).
- **Pages and rows.** A `KeycapScreen` is a top bar, a body in the page's margins as wide as `maxWidth` at most, and
  an optional `footer` of keys on the body's column.
- **Keys.** `KeycapButton` is a light key for a neutral action, `.modifier` a darker key for a secondary one,
  `.accent` the coloured key for the screen's main action, `.text` a label printed on the case with no key under them,
  and `KeycapIconButton` a square key that latches when `isSelected`.
- **Forms.** Keycap has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit, as
  Flutter's `Form` does with `TextFormField`.
- **Dialogs and toasts.** A `KeycapDialog` is a panel over the keyboard, its keys at its foot with the main one last.
- **Keyboard and focus.** Keyboard focus is the keyboard's own backlight: a band of light round a focused key's foot,
  and a lit band inside a field's well.
- **Pointer.** A key shows no hover: a real key does not answer a finger resting over it, so a key is pressed or it is
  not. The pointer says what presses by turning to a hand. Only the rows of an open menu, select or list light under
  the pointer, as the highlight moves through them.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's minimum).
- **Languages and right to left.** In a right-to-left locale keys, menus, charts and the side column read from the
  right. `KeycapApp` carries ui_core's localized strings and Flutter's widgets words: give it `supportedLocales:
  RawWidgetsLocalizations.supportedLocales` for the controls' own strings (a pager's "next page", a tag's "remove", a
  search's "no results") in ui_core's 30 languages, Arabic and Hebrew right to left, and your own delegates in
  `localizationsDelegates`.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0
and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself, as the
5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
