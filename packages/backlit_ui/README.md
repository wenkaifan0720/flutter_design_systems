# backlit_ui

**Backlit is discontinued and gets no new versions.** This one goes on working with `ui_core` 3.

Backlit is a design system for Flutter lit from behind: buttons and panels stand in front of a wall with a lamp behind
them, and fields, sliders and switches are openings in it with light inside.

[API reference](https://pub.dev/documentation/backlit_ui/latest/) · [Source](https://github.com/wenkaifan0720/flutter_design_systems/tree/backlit_ui-v0.3.1/packages/backlit_ui)

## Install

```sh
flutter pub add backlit_ui
```

## A first app

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: Center(
      child: BacklitButton.primary(onPressed: () {}, child: const Text('Save')),
    ),
  ),
);
```

`BacklitApp` is the whole app, with no other import. `BacklitEffects` says how much light there is: `full`, `quiet`,
`plain` with none, or values of your own, for the app, for one kind of component or for a single one.

## Components

| Group | Components |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Actions | button, icon button, floating action button, button group, toggle group, split button, link |
| Forms | text field, search, password, number, one-time code and tag fields, select, combobox, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented button, chip, file upload, colour picker, and pickers for a date, a range of dates and a time |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, scroll area, split view, carousel, reorderable list, swipe actions, tree, timeline, chat bubble, avatar and more |
| Overlays | dialog, sheets, action sheet, popover, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter |
| Chats and work | arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

## Requirements

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. The typefaces, Hanken Grotesk and Overpass Mono, come with the package under the SIL Open Font License
1.1; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
