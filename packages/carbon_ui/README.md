# carbon_ui

An independent Flutter implementation of IBM's Carbon Design System, not affiliated with or endorsed by IBM. carbon_ui
follows Carbon v11 as closely as Flutter allows: the White, Gray 10, Gray 90 and Gray 100 themes and their layers,
IBM Plex and Carbon's productive type, Carbon's icons, spacing, sizes, focus and motion, and each component's anatomy
and states, every value ported from Carbon's own packages and each part checked beside Carbon's React Storybook.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/desktop_light.webp" width="72.7%" alt="carbon_ui on a 1024 × 768 desktop in Carbon's White theme: the side nav, the list of books with a status tag at each row's end, and the open book beside it.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/phone_light.webp" width="25.2%" alt="carbon_ui on a 375 × 812 phone in Carbon's White theme: the list of books with their status tags, above the bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/desktop_dark.webp" width="72.7%" alt="carbon_ui on a 1024 × 768 desktop in Carbon's Gray 100 theme: the same side nav, list and open book on Carbon's dark background.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/phone_dark.webp" width="25.2%" alt="carbon_ui on a 375 × 812 phone in Carbon's Gray 100 theme: the list of books on Carbon's dark background, above the bar of places.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=carbon) · [API
reference](https://pub.dev/documentation/carbon_ui/latest/)

## Install

```sh
flutter pub add carbon_ui
```

That is all an app needs: IBM Plex and Carbon's icons (`CarbonIcons`, from @carbon/icons) come with the package, so no
icon package is needed. A project made from Flutter 3.50's template imports material_ui in `lib/main.dart`; replace that
file with the first app below.

## A first app

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() => runApp(
  const CarbonApp(
    home: CarbonScreen(
      topBar: CarbonAppBar(title: Text('Books')),
      body: CarbonListTile(title: Text('Stoner')),
    ),
  ),
);
```

`CarbonApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `CarbonApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Carbon's own: `theme`, `darkTheme` and `brightness` (null follows the
device). A widget test that draws text in Plex (a golden, say) calls `setUpAll(carbonLoadFonts)`.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three places in `CarbonScaffold.branches`, a
list of books that opens each book beside it on a wide window and on its own page on a phone, a removal asked in a
modal with Undo in a toast, a form in a `RawForm`, and settings for day or night and two interactive colours.
`example/lib/gallery.dart` has a page for every group of parts.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, scaffold, screen, UI shell header, side nav, navigation bar, rail, tabs, breadcrumb, pagination, progress indicator, menu bar, command palette, toolbar and more |
| Forms | button, icon button, button group, split button, link, checkbox, radio group, toggle, content switcher, text input, text area, password, search, number, select, combobox, date picker, time, slider, file uploader, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | contained list, list row, tile, accordion, table, data table, tree, timeline, swipe rows, reorderable list, carousel, avatar, message bubble and more |
| Overlays | modal, side and bottom sheets, action sheet, menu, context menu, popover, hover card, tooltip, tour |
| Feedback | inline and toast notifications, tag, badge, loading, skeleton, meter, progress bar |
| Charts | bar, line, area and pie charts, sparkline, heatmap, gauge, stat |

Each part carries Carbon's component under its Flutter name: `CarbonButton` is Carbon's Button (`.primary`,
`.tertiary` and `.text`, the ghost; `isDestructiveAction` the danger kind), `CarbonTextField` its TextInput,
`CarbonSelect` its Dropdown, `CarbonSwitch` its Toggle, `CarbonSegmentedButton` its ContentSwitcher, `CarbonDialog`
its Modal, `CarbonListGroup` its ContainedList, `CarbonCard` its Tile, and `CarbonAppBar` with
`CarbonSideNavigation` its UI shell. Parts Carbon's web library lacks (a bottom navigation bar, sheets, swipe rows, a
wheel picker, pull to refresh) are drawn from Carbon's tokens, as Carbon would have grown them for a phone.

## Colour

`CarbonColors` holds Carbon's colour tokens under their Carbon names (`background`, `layer01`..`layer03`,
`field01`, `borderSubtle01`, `textPrimary`, `interactive`, `focus`, `supportError` and the rest, with their hover,
active and selected states). The four themes are `CarbonThemeData.white()`, `.g10()`, `.g90()` and `.g100()`; White
by day and Gray 100 by night unless the app says otherwise.

- **Layers.** A `CarbonLayer` raises the level for what it holds, as Carbon's `<Layer>` does, and `CarbonCard`,
  `CarbonListGroup`, modals and menus raise it themselves; a part takes its fill, field and border from the level it
  stands on, so a field inside a tile is `field-02` with no work from the app.
- **Your brand's colour.** `CarbonThemeData.from(brightness:, primary:)` keeps Carbon's greys and layers and draws the
  interactive tokens (primary buttons, links, focus, selection) from it; `copyWith` changes any single token.
- **A palette menu.** `CarbonThemeData.defaultPalette` is Carbon's own as a ui_core `RawNamedPalette`, and
  `CarbonThemeData.fromPalette` builds a theme from it or from an app's own.

```dart
final app = CarbonApp(
  theme: CarbonThemeData.from(
    brightness: Brightness.light,
    primary: const Color(0xFF8A3FFC),
  ),
  darkTheme: CarbonThemeData.from(
    brightness: Brightness.dark,
    primary: const Color(0xFFA56EFF),
  ),
  home: const CarbonScreen(body: Text('Reports')),
);
```

## Make it yours

- **Light and dark.** `CarbonApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. `theme: CarbonThemeData.g10()` and `darkTheme: CarbonThemeData.g90()` pick Carbon's other two themes.
- **Type.** Words are set in IBM Plex Sans, code in Plex Mono and Arabic in Plex Sans Arabic, all bundled;
  `CarbonTextTheme` holds Carbon's productive tokens (`label01`, `helperText01`, `bodyCompact01`, `body01`,
  `headingCompact01`, `heading01`..`heading07` and the rest). `CarbonThemeData.from(typeface:)` sets an app's own
  typeface and keeps Carbon's layers, sizes and grid.
- **Sizes and targets.** Every part keeps Carbon's size under a finger as under a pointer (a small field 32, a medium
  one 40, a button 48, a tag 24). An app that wants larger targets raises them for everything under one ui_core
  `RawTapTargetScope`; the parts keep their look and grow only their target.
- **Metrics, motion, glyphs.** `CarbonThemeData.metrics` (`CarbonMetrics`: the button, field, tag and tab heights),
  `motion` (`CarbonMotion`, or `CarbonMotion.off`), `density`, and `glyphs` for the icons the parts draw (close,
  back, chevrons).
- **One part, or one subtree.** Every part takes a `style` (a `CarbonStyle`, ui_core's `RawStyle`) over the theme's
  style for it, per state; the theme carries one for each part (`buttonStyle`, `textFieldStyle`, `tabStyle`...).
- **Presets.** `example/lib/presets/carbon_presets.dart` lists Carbon's four themes, each with its pair for the other
  brightness.

```dart
final theme = CarbonThemeData.white().copyWith(
  metrics: CarbonMetrics.standard.copyWith(buttonHeight: 40),
  motion: CarbonMotion.off,
);
```

## Good to know

- **Imports.** `package:carbon_ui/carbon_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import. `CarbonIcon(CarbonIcons.add)` draws one of the icons from
  @carbon/icons that `CarbonIcons` holds. `package:carbon_ui/carbon_parts.dart` carries what a part is built from.
- **The app and the host.** `CarbonApp` is the one mount: `CarbonHost` (the theme for the brightness in force and
  the toasts `showCarbonToast` needs), Carbon's page change, `CarbonScrollBehavior`, ui_core's words and Flutter's
  widget words in the reader's language. Material or Cupertino widgets of your own under it read their own words:
  give `CarbonApp` their localization delegates.
- **The shell.** `CarbonScaffold` puts its destinations at a phone's foot, in a rail from 600 wide and in Carbon's side
  nav from 1024; `CarbonScaffold.branches` keeps a stack of pages for each. `CarbonAppBar` is Carbon's 48 px header.
- **Forms.** `CarbonTextField` and `CarbonPasswordField` validate themselves: put them in ui_core's `RawForm` and
  call `submit()` on Save. An error shows as Carbon shows it: a 2 px `support-error` border, the warning icon inside
  the field and the message below.
- **Focus and accessibility.** Carbon's 2 px `focus` border inside the part, shown after a key. Every part answers its
  keys, pointer and screen reader, holds up at 200% text, and stays still under Reduce Motion.
- **Where it departs from Carbon.** A badge's square is Red 60 in every theme: Carbon's badge indicator takes
  `support-error`, Red 50 in Gray 90 and Gray 100, where its white figure reads 3.4:1; a count is text and keeps
  4.5:1.
- **Languages and right to left.** Give `CarbonApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`: it
  brings ui_core's words, dates and digits in its 30 languages and reads Arabic, Hebrew, Persian and Urdu right to
  left.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence and notices

carbon_ui is an independent Flutter implementation of IBM's Carbon Design System, not affiliated with or endorsed by
IBM, and it carries no IBM logo. The package uses the BSD 3-Clause License. It ports material from Carbon's packages
(@carbon/themes, @carbon/colors, @carbon/layout, @carbon/type, @carbon/motion, @carbon/styles and @carbon/icons),
Copyright IBM Corp. and licensed under the Apache License 2.0; Carbon's icons are converted from their SVG files into
the bundled `CarbonIcons` font. IBM Plex Sans, IBM Plex Mono and IBM Plex Sans Arabic are Copyright IBM Corp. with
Reserved Font Name "Plex", bundled unmodified under the SIL Open Font License 1.1. The full notices are in
`THIRD_PARTY_NOTICES/`.
