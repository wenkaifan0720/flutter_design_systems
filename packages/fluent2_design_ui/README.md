# fluent2_design_ui

A design system for Flutter based on Microsoft's Fluent 2: white cards on soft grey, small quiet controls and one blue.
The main button is blue, and people are shown by their faces. It suits an app for work with others, such as mail, a
calendar, tasks or files.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_light.webp" width="71.9%" alt="Fluent on a 1024 × 768 desktop in light mode: questions from agents with blue buttons, the running timer beside them, and a bar of commands above.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_light.webp" width="26%" alt="Fluent on a 402 × 874 phone in light mode: the week's hours as blue bars, then the entries of each day with the icons of their projects.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Fluent on a 1024 × 768 desktop in dark mode: a list of chats beside an open one, where an agent asks which projects two entries belong to.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_dark.webp" width="26%" alt="Fluent on a 402 × 874 phone in dark mode: the running timer over a blue Stop button, and questions from agents on cards.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2) · [API reference](https://pub.dev/documentation/fluent2_design_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

Not affiliated with or endorsed by Microsoft.

## Install

```sh
flutter pub add fluent2_design_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill fluent2-design-ui-screens`

## A first app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(const Fluent2App(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Scaffold(
    topBar: const Fluent2AppBar(title: Text('Books')),
    body: const Fluent2ListItem(title: Text('Middlemarch')),
    footer: Fluent2Button(
      appearance: Fluent2ButtonAppearance.primary,
      onPressed: () => showFluent2Toast(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`Fluent2App` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => Fluent2Host(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, number field, money field, phone field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, filter editor, rating, file upload, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, data grid, divider, scroll area, resizable panels, carousel, reorderable list, board, schedule (events by days and hours), animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

`Fluent2Icons` has Fluent's icons, regular and filled.

## Documentation

- [Fluent's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/): how to change its colours and shapes, and build
  an app with it.
- [Coming from fluent_ui](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/coming-from-fluent-ui/): which
  component of `fluent_ui` is which here.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/fluent2_design_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. What comes from Fluent UI and WinUI, with the icons, is under Microsoft's MIT License, and the
typefaces, Fluent2 Text and Cascadia Mono, are under the SIL Open Font License 1.1. Full texts are in
[LICENSE](LICENSE) and [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES). Fluent and the names of Microsoft's products are
its trademarks.
