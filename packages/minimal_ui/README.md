# minimal_ui

A quiet design system for Flutter in the style of shadcn/ui: neutral greys, thin lines in place of boxes, small text and
one accent colour. It suits an app that people work in for hours, with lists, tables and forms. Order and weight show
what matters most, not frames or colours.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_light.webp" width="71.9%" alt="Minimal on a 1024 × 768 desktop in light mode: a chat with an agent on plain white, its question on a card with thin lines and one blue button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_light.webp" width="26%" alt="Minimal on a 402 × 874 phone in light mode: the running timer between thin lines, and questions from agents with one blue button each.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Minimal on a 1024 × 768 desktop in dark mode: a week's report as a plain table, who worked on what, the hours in even columns.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_dark.webp" width="26%" alt="Minimal on a 402 × 874 phone in dark mode: the week's hours as thin bars, over the entries of each day.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal) · [API reference](https://pub.dev/documentation/minimal_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add minimal_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill minimal-ui-screens`

## A first app

```dart
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(const MinimalApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => MinimalScaffold(
    topBar: const MinimalAppBar(title: 'Books'),
    body: const MinimalListTile(title: Text('Middlemarch')),
    footer: MinimalButton(
      onPressed: () => showMinimalSnackBar(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`MinimalApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => MinimalHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, text editor (with flutter_quill), search field, password field, input group, one-time code, number field, money field, phone field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, filter editor, rating, file upload, image cropper, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, ruler picker, dial picker, colour picker, form field, wizard (a form in steps) |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, data grid, divider, scroll area, resizable panels, docked panels (arranged by dragging, as in an editor), carousel, reorderable list, board, schedule (events by days and hours), animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, drag and drop, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, player controls, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, chart overview, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

## Documentation

- [Minimal's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/minimal_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Geist and Geist Mono come with the package under the SIL Open Font License 1.1, and the icons are Lucide's
(ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
