# frosted_ui

Frosted is a design system for Flutter made of frosted glass: translucent panes rimmed with light over a pale canvas
tinted with colour, one solid button for each page's main action, across a full set of navigation, forms, lists,
overlays, amounts and charts, in Opal's colours by day and by night or in a palette built from a colour of your own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_light.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by day: the book list in a glass panel beside the open book's form, over a pale canvas tinted with colour.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_light.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by day: the book list with status tags in a glass panel, above the floating glass tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by night: the same list and form as dark glass rimmed with light, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_dark.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by night: the book list and the glass tab bar on the dark canvas.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=frosted) · [API
reference](https://pub.dev/documentation/frosted_ui/latest/)

## Install

```sh
flutter pub add frosted_ui
```

The package carries a skill that tells a coding agent which part to use and what makes a screen Frosted:
`dart run skills@ get --skill frosted-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  const FrostedApp(
    home: FrostedScaffold(
      topBar: FrostedAppBar(title: Text('Books')),
      body: FrostedListTile(title: Text('Stoner'), meta: Text('John Williams')),
    ),
  ),
);
```

`FrostedApp` is the whole app: Frosted's theme by day and by night, its page motion, its thin scroll bar on a desktop,
its words and each language's reading direction, with no other import.

`example/lib/main.dart` grows this into Shelf, the app in the pictures.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | host, app shell, wordmark, scaffold, page, app bar, tab bar, navigation bar, navigation rail, navigation drawer, breadcrumb, pagination, step progress, page dots, menu bar, command |
| Forms | button, icon button, button row, button group, split button, toggle group, link, kbd, form field, text field, text form field, text area, password field, search field, number field, amount field, checkbox group, date-time picker, date range field, ruler picker, dial picker and more |
| Lists and data | row group, list section, list tile, settings group, form section, switch row, check row, value row, form row, picker row, description list, key value, swipe actions, reorderable list view, tree view, table, accordion, message bubble and more |
| Overlays | dialog, action sheet, context menu, popover, hover card, tooltip, tour |
| Feedback | toast, tag, badge, banner, empty state, error state, loading state, skeleton, linear progress indicator, circular progress indicator, meter, timeline |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, heatmap, gauge, stat |

## Colour

Opal is the default: `FrostedThemeData.opal(brightness)`, a solid button under pastel tints of colour on a pale canvas
by day and on deep glass by night, which `FrostedApp` and `FrostedHost` use when you give no theme.

```dart
FrostedApp(
  theme: FrostedThemeData.from(accent: const Color(0xFF00834A)),
  darkTheme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.dark,
  ),
  home: const FrostedScaffold(
    topBar: FrostedAppBar(title: Text('Books')),
    body: FrostedListTile(title: Text('Stoner')),
  ),
)
```

## Make it yours

Every value Frosted draws is open.

- **Light and dark.** `FrostedApp(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it.
- **Your own colours.** `FrostedThemeData.from(accent:, brightness:)` builds a palette from one accent, and
  `FrostedApp(theme:, darkTheme:)` (and `FrostedHost`'s) takes the two themes.
- **Glass.** `thickness:` (`FrostedGlassThickness.ultraThin` to `.ultraThick`) moves every glass's blur and tint
  together.
- **Backdrop and light.** `backdrop:` is what the glass shows: `FrostedBackdrop.dawn()` (the palette's three tints,
  the default), `.night()` (a night sky), `.plain([color])`, `.image(provider)` (your app's picture) or
  `.decoration(decoration)` (any `Decoration`: a gradient, a pattern).
- **Density.** `FrostedDensity.standard`, `.comfortable` (one step tighter, as Flutter's `VisualDensity` names it) and
  `.compact` (two steps); a positive step, `FrostedDensity(horizontal: 1, vertical: 1)`, is roomier.
- **Corners.** `shapeScheme` holds the corner steps (6, 10, 12, 18 and 22).
- **One part's corners and shape.** `FrostedStyle(corners:)` names a step per corner (`RawCorners` by start and end,
  so they turn right to left).
- **Type.** `typeface:` and `displayTypeface:` take a `RawTypeface` (family, package, cap height): a brand's own
  typefaces, or typefaces for a script the bundled ones lack.
- **Motion.** `motion: FrostedMotion(fast:, base:, slow:, curve:)` sets every timing; `FrostedMotion.still` stills
  them.
- **Words and glyphs as widgets.** Every label, title, message and glyph takes a widget.
- **Component themes and states.** Each part has its part theme in the theme's `components` (`copyWith(components:
  theme.components.copyWith(listTile: FrostedStyle(...)))`), or takes a `FrostedStyle` as its `style:`.
- **One subtree.** `FrostedTheme(data:)` themes a subtree, `AnimatedFrostedTheme` eases between two, and
  `FrostedTheme.of(context)` reads the theme in scope.
- **Presets.** `example/lib/presets/frosted_presets.dart` builds five from the public API, as code to copy: Studio,
  Wallpaper, Porcelain, Thick glass and Clear.

## Surfaces

Every glass face tells what stands on it that it is glass, and which: `FrostedOnGlass.maybeOf(context)` gives a card's
sheer glass, a section's pane, a sheet's or a dialog's slab, a bar's (`material`), null on the page. On glass, a
glass face is raised a step (its recipe's raised tint, no blur of its own), and a glass button is shaded into it with
no shadow. That is a choice, `FrostedMerge`: `separate` stands a part as on the page. Choose it on a face
(`merge:` on `FrostedGlass`), for a subtree or one part (`FrostedMergeScope`), or by kind in the theme
(`FrostedButton`, `FrostedGlass`). An app's own host that draws glass wraps its content in a `FrostedOnGlass`,
and the parts inside stand on it as on the look's card:

```dart
FrostedThemeData.opal().copyWith(
  merges: const FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate}),
);

FrostedOnGlass(
  material: FrostedMaterial.sheer,
  child: FrostedButton.glass(onPressed: () {}, child: const Text('Share')),
)
```

## Good to know

- **Imports.** `package:frosted_ui/frosted_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:frosted_ui/frosted_parts.dart` carries what a part is
  built from, for parts of your own.
- **The app and the host.** `FrostedApp` (or `FrostedApp.router`) mounts `FrostedHost` over its navigator.
- **The shell.** `FrostedAppShell` puts its destinations (`FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home'))`,
  with a `selectedIcon` for the chosen one) in a floating glass tab bar at a phone's foot and in a sidebar from 1024
  wide.
- **Pages and rows.** A `FrostedScaffold` is a top bar, a body and a `footer` for the page's buttons; `maxWidth` holds
  all three to one column, in the middle of the window or next to the shell's sidebar.
- **Forms.** `FrostedTextFormField` is a Flutter `FormField`: in a `Form`, `validate()` shows its error under it, and
  `save()` and `reset()` reach it.
- **Dates and amounts.** `FrostedDateField` shows its day as "Nov 9, 2026" and opens Frosted's calendar.
- **Keyboard and focus.** Every control takes a `focusNode` and `autofocus`; Tab moves on, Enter and Space act, the
  arrow keys move a slider and a rating, and a radio group or a one-at-a-time toggle group is one Tab stop whose
  arrows choose.
- **Pointer and keyboard, said in glass.** Under a pointer a part's frost clears a little, its rim catches half the
  light and its face takes one step toward the middle; while the keyboard holds it the frost clears in full and the rim
  is lit, and by day it lifts a little. A link answers in its words, a page's dot and a slider's knob in their size. No
  colour and no ring of its own.
- **Contrast.** Words hold 4.5:1 on their glass (3:1 when large), by day and by night, focused or not.
- **Glass on the web.** Two parts blur what is behind them, each in its own clip: the navigation bar and the frost
  under the top bar.
- **Text size and motion.** Pages lay out up to 200% text and controls grow taller rather than cut their words.
- **Touch.** Targets are 40 px or more (ui_core's minimum, WCAG 2.2's minimum); chips in a group reach into the room
  between them.
- **Languages and right to left.** Under a right-to-left `Directionality` every part mirrors; figures, times, keycaps,
  the wordmark and charts' time axes stay left to right.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Bricolage Grotesque and DM Sans use the SIL Open Font License 1.1. Lucide
icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
