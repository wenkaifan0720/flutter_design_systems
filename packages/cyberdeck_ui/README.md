# cyberdeck_ui

Cyberdeck is a design system for Flutter cut like a cyberdeck: every part a flat box with its corners cut off at 45°,
sized to the part, condensed capitals for words, a chosen thing inverted to a block of the fill colour and the
keyboard's focus as small pips at the cut corners, across navigation, forms, lists, overlays and charts, night first,
each night with its day.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_light.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by day: a side column of places, the book list beside the open book's form, boxes cut at 45°, a yellow Save on a pale background.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_light.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by day: the book list with cut-corner status tags on a pale background, above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by night: the same list and form on near-black, their edges lit in yellow and cyan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_dark.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by night: the book list and the navigation bar on near-black.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=cyberdeck) · [API
reference](https://pub.dev/documentation/cyberdeck_ui/latest/)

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
      topBar: CyberdeckAppBar(title: Text('Books')),
      body: CyberdeckListTile(title: Text('Stoner')),
    ),
  ),
);
```

`CyberdeckApp` is the whole app: Cyberdeck's theme by night and by day, its page change, its words and each language's
reading direction, with no other import.

`example/lib/main.dart` grows this into Shelf, the app in the pictures, in one file: three destinations, a book list
that opens each book beside it on a wide window and on its own page on a phone, a form that checks its answers and
takes a date, a dialog answered, and settings with Cyberdeck's palette and Shelf's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, page, scaffold, screen, app bar, status strip, readout, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, command palette |
| Forms | button, icon button, button group, toggle group, split button, link, kbd, text field, search field, password field, input group, otp field, number field, select, combobox, tag input, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | card, hazard, list tile, data frame, list header, section header, disclosure, table, data table, divider, scroll area, split view, carousel, reorderable list, swipe actions, refresh indicator, accordion, message bubble and more |
| Overlays | dialog, sheet, side sheet, action sheet, popover, hover card, tooltip, menu, context menu, tour |
| Feedback | toaster, banner, empty state, status view, badge, tag, progress bar, spinner, skeleton, meter |
| Charts | line chart, bar chart, area chart, donut chart, sparkline, heatmap, gauge, stat |

## Colour

Cyberdeck ships one palette, its own, acid: an acid-yellow `fill` for the main action and whatever is chosen, a cyan
`line` for outlines and focus, a magenta `mark` for charts and counts, on near-black by night and on pale paper by
day.

- **Your own palette.** Give `CyberdeckApp(palette:)` a `RawNamedPalette` of your own, such as `const
  RawNamedPalette(id: 'neon', label: 'Neon', swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)])`.
- **A picker.** `CyberdeckPaletteSwatch(palette: palette)` draws a palette as a settings choice shows it. The
  example's settings offer Cyberdeck's palette and Shelf's own, the swatch after each name as a
  `CyberdeckRadioGroup<RawNamedPalette>`'s `secondaryOf`.

## Make it yours

Every value Cyberdeck draws is open.

- **Night and day.** `CyberdeckApp(brightness:)` left null follows the device; `Brightness.dark` or `Brightness.light`
  pins it.
- **Your own colours.** `CyberdeckThemeData.from(brightness:, fill:, line:)` builds a theme on a brand's colours, used
  as given; `colors.copyWith(...)` sets any other, the background and the surfaces included.
- **Your own typeface.** `CyberdeckThemeData.from(typeface: RawTypeface(family:, package:, capHeight:, fallback:))`
  sets the type in an app's typeface (`CyberdeckTextTheme.saira` is Cyberdeck's own).
- **Motion.** `motion: CyberdeckMotion(state:, toggle:, strip:, pips:, travel:)` sets each token as ui_core's
  `RawMotion`, a time on a curve or a spring.
- **Cuts.** `cutStyle:` takes any of ui_core's `RawCornerStyle`s for every part: `.bevel` (Cyberdeck's 45° cut, the
  default), `.notch`, `.step`, `.concave`, `.round` or `.continuous`.
- **Edges.** `lineStyle:` draws every part's edge `CyberdeckLineStyle.solid` (the default), `.dashed` (dashes spaced
  evenly round the cut), `.doubled` (two lines a stroke apart; a part under 24 px across keeps one), `.brackets` (the
  corners alone), `.rail` (a bar down the side at the reading start) or `.glow` (a tight bloom in the line's own
  colour, as strong as `lineGlow:` says, 1 by default), at `shapeScheme`'s `stroke` (1 by default).
- **Selection.** `selection: CyberdeckSelection.invert` (a chosen row, chip, tab or segment becomes a block of the
  fill colour, the default), `.underline` (a bar along its foot) or `.bracket` (a bracket the whole height of each
  end), the last two over a tint of the fill colour.
- **Focus.** `focusIndicator: CyberdeckFocus.pips` (corner pips, the default), `.outline` or `.bracket`, shown for the
  keyboard only; `.none` for an app that marks focus its own way.
- **One part, or one subtree.** Every part takes `style:` (a `CyberdeckStyle`, ui_core's `RawStyle`) over its part
  theme (`buttonStyle`, `cardStyle`, `tagStyle` and the rest; each part's documentation names its part theme).
- **Presets.** `example/lib/presets/cyberdeck_presets.dart` builds five from the public API, as code to copy: Quiet
  ops, Blueprint, Salvage, Neon line and Clean room.

## Good to know

- **Imports.** `package:cyberdeck_ui/cyberdeck_ui.dart` holds every part and re-exports Flutter's widgets and the
  ui_core types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:cyberdeck_ui/cyberdeck_parts.dart` carries what a part is
  built from, for parts of your own.
- **Icons.** Cyberdeck draws no icons of its own, so every part that shows one takes a `Widget` (an `Icon`, an SVG, a
  painted glyph), sized and coloured by the part, as Material's parts do. The parts are drawn for Lucide's glyphs: add
  lucide_icons_flutter (`flutter pub add lucide_icons_flutter`) for `LucideIcons.library`, `LucideIcons.settings` and
  the rest, as the example does.
- **The app.** `CyberdeckApp` mounts Cyberdeck over the app, as `CupertinoApp` mounts Cupertino.
- **Under another app.** An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts `CyberdeckHost` in
  its `builder`, above the navigator.
- **The shell.** `CyberdeckScaffold` puts its destinations in a navigation bar under 600 wide, a rail to 1024 and a
  side column past it (`modeForWidth` changes where).
- **Pages and rows.** A `CyberdeckScreen` holds its top bar, its body (held to `maxWidth`, 1040 by default) and its
  `footer`; a `CyberdeckAppBar` takes an `onBack` for a pushed page.
- **Forms.** `CyberdeckTextField` is a form field itself: under ui_core's `RawForm` its `validator`, `onSaved` and
  `autovalidateMode` take part when the form's `submit()` checks and saves the fields and when `reset()` puts them
  back, and an `errorText` you give wins over the form's.
- **Focus and motion.** Focus shows as corner pips for the keyboard only (Tab, a hardware keyboard, switch access),
  never after a tap or a click.
- **Pointer and press.** A part under the pointer is outlined in the line's ink and takes a little of the text's
  ink; a press deepens it until release. The chosen part keeps its inverted block.
- **Touch.** Every target is at least 40 by 40 for a finger and 24 by 24 for a pointer by default.
- **Languages and right to left.** Give `CyberdeckApp` the locales it speaks in `supportedLocales`: it brings
  ui_core's words, dates and digits and Flutter's widget words in 30 languages, each read in its own direction.
- **Reading the theme.** Under the app or the host, `context.cyberdeckTheme` (or `CyberdeckTheme.of(context)`) is the
  theme in force: `colors` holds the colours (`fill`, `line`, `mark`, `text` and the rest) and `colors.brightness` says
  night or day; `textTheme` holds the type (`title`, `heading`, `body`, `mono`, `caption` and the rest) for an app's
  own widgets, and `effects` the HUD layers.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Saira, Share Tech Mono and Noto Kufi Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are
in `THIRD_PARTY_NOTICES/`.
