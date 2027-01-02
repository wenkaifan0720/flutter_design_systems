# mac_os_9_ui

A design system for Flutter in the style of Mac OS 8 and 9: warm grey windows, rounded buttons and letters made of
pixels. Every line is a whole number of device pixels, so it is sharp on every screen. The light colour is yours: it
lies on what is chosen, on sliders and on progress bars. It suits a tool with windows, lists and menus, and an app or a
game set in those years.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/desktop_light.webp" width="71.9%" alt="Stint on a 1024 × 768 desktop in light mode: a project's talk in a grey window with tabs, beside a window of places, on a violet desktop.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/phone_light.webp" width="26%" alt="Stint on a 402 × 874 phone in light mode: the running timer in a grey box, and questions from agents in a list with a lit row.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Stint on a 1024 × 768 desktop in dark mode: the Today window with the timer, a list with columns and a menu bar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/phone_dark.webp" width="26%" alt="Stint on a 402 × 874 phone in dark mode: projects as coloured folders with bars for the hours used.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9) · [API reference](https://pub.dev/documentation/mac_os_9_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=mac_os_9&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/mac_os_9_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add mac_os_9_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill mac-os-9-ui-screens`

## A first app

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(const MacOs9App(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Scaffold(
    appBar: const MacOs9AppBar(title: Text('Books')),
    body: Column(
      spacing: 16,
      children: [
        const MacOs9ListTile(title: Text('Middlemarch')),
        MacOs9Button(
          isDefault: true,
          onPressed: () => showMacOs9Toast(context, const Text('Added')),
          child: const Text('Add a book'),
        ),
      ],
    ),
  );
}
```

`MacOs9App` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => MacOs9Host(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, money field, phone field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, filter editor, rating, file upload, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field, wizard (a form in steps) |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, data grid, divider, scroll area, resizable panels, carousel, reorderable list, board, schedule (events by days and hours), animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It has windows, a help button and a bevel button besides, 20 icons, and typefaces of its own for Latin letters; others come
from the device.

## Documentation

- [Mac OS 9's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9/): its windows, menus, sizes and
  colours, and how to build an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/mac_os_9_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Its typefaces were drawn for it, but for four that are DejaVu Sans and DejaVu Sans Mono redrawn in whole pixels,
under the licence of Bitstream Vera in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

This package is not made by Apple and has no connection with it. Mac OS is a trademark of Apple. No picture, sound, font or
code of the original system is in it: everything is drawn anew.
