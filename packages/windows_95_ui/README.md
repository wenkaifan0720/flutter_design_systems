# windows_95_ui

A design system for Flutter in the style of Windows 95 and 98: grey windows, edges one pixel wide and letters made of
pixels. Every line is a whole number of device pixels, so it is sharp on every screen. One accent is yours: it colours
the title bar, what is chosen and the progress bars. It suits a tool with windows, lists and menus, and an app or a game
set in those years.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/desktop_light.webp" width="71.9%" alt="Stint on a 1024 × 768 desktop in light mode: the Today window with the timer, questions from agents and the day's plan, on a teal desktop.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/phone_light.webp" width="26%" alt="Stint on a 402 × 874 phone in light mode: the running timer in green digits, and a question from an agent in a small window.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Stint on a 1024 × 768 desktop in dark mode: a project's talk with three pictures, beside a tree of projects and chats.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/phone_dark.webp" width="26%" alt="Stint on a 402 × 874 phone in dark mode: projects as yellow folders with rows of blue blocks for the hours used.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95) · [API reference](https://pub.dev/documentation/windows_95_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=windows_95&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/windows_95_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add windows_95_ui
```

A [skill](https://pub.dev/packages/skills) for coding agents:
`dart run skills@ get --skill windows-95-ui-screens`

## A first app

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(const Win95App(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Win95Scaffold(
    appBar: const Win95AppBar(title: Text('Books')),
    body: Column(
      spacing: 16,
      children: [
        const Win95List(children: [Win95ListTile(title: Text('Middlemarch'))]),
        Win95Button(
          isDefault: true,
          onPressed: () => showWin95Toast(context, const Text('Added')),
          child: const Win95AccessText('&Add a book'),
        ),
      ],
    ),
  );
}
```

`Win95App` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => Win95Host(child: child!),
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

It has windows, message boxes, a list box and a group box besides, and typefaces of its own for Latin, Greek and Cyrillic
letters; others come from the device.

## Documentation

- [Windows 95's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95/): windows, menus, sizes
  and colours.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/windows_95_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Its typeface, Win95 Sans, was drawn for it, but for the larger sizes for a finger and the one for code: those are
Liberation Sans and Liberation Mono, redrawn in whole pixels, under the SIL Open Font License 1.1 in
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

This package is not made by Microsoft and has no connection with it. Windows is a trademark of Microsoft. No picture, sound,
font or code of the original system is in it: everything is drawn anew.
