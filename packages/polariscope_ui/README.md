# polariscope_ui

A design system for Flutter that looks like clear plastic with bands of rainbow colour in it, which bend and grow when
it is pressed. You see such colours in clear plastic between two polarising filters. Labels are on the clear middle,
where they are easy to read. It suits an app to play with, such as music, a puzzle or an exhibition.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_light.webp" width="71.9%" alt="Polariscope on a 1024 × 768 desktop in light mode: a board of tasks, those in work on clear plastic with bands of pale rainbow colour.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_light.webp" width="26%" alt="Polariscope on a 402 × 874 phone in light mode: the running timer on a plate of clear plastic that holds pale rainbow bands.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Polariscope on a 1024 × 768 desktop in dark mode: projects on clear plates that glow in bands of colour on black.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_dark.webp" width="26%" alt="Polariscope on a 402 × 874 phone in dark mode: the running timer on a plate that glows in bands of colour on black.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope) · [API reference](https://pub.dev/documentation/polariscope_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add polariscope_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill polariscope-ui-screens`

## A first app

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(const PolariscopeApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      const PolariscopeAppBar(title: Text('Books')),
      const PolariscopeListTile(title: Text('Middlemarch')),
      PolariscopeButton.primary(
        onPressed: () => showPolariscopeToast(context, const Text('Added')),
        child: const Text('Add a book'),
      ),
    ],
  );
}
```

`PolariscopeApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your
`MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => PolariscopeHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, rating, file upload, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, divider, scroll area, resizable panels, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

## Documentation

- [Polariscope's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/polariscope_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. The typefaces, Archivo and Azeret Mono, come with the package under the SIL Open Font License 1.1.
See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
