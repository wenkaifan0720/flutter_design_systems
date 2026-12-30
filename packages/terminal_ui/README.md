# terminal_ui

A design system for Flutter that looks like a program in a terminal: one typeface on a grid, frames drawn with lines and
buttons in brackets. The selected row has its text and background colours swapped, and actions show their keyboard
shortcut. It suits a tool for people who like the keyboard, such as logs, a build server or a database.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_light.webp" width="71.9%" alt="Terminal on a 1024 × 768 desktop in light mode: the running timer, questions from agents and a status line, in panes drawn with box lines.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_light.webp" width="26%" alt="Terminal on a 402 × 874 phone in light mode: the week's hours as bars, dots for what is left, and the entries of each day in a pane.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Terminal on a 1024 × 768 desktop in dark mode: a project's chat with times and names in columns, three pictures, and a box that asks before it sends.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_dark.webp" width="26%" alt="Terminal on a 402 × 874 phone in dark mode: tasks in panes by week, each with a coloured mark for its project, over a bar of main pages.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal) · [API reference](https://pub.dev/documentation/terminal_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add terminal_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill terminal-ui-screens`

## A first app

```dart
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(const TermApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => TermScreen(
    title: const Text('Books'),
    body: const TermListTile(title: Text('Middlemarch')),
    actions: [
      TermButton.filled(
        label: const Text('Add a book'),
        onPressed: () => showTermToast(context, message: 'Added'),
      ),
    ],
  );
}
```

`TermApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => TermHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, rating, file upload, date picker, date range picker, time picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, divider, scroll area, resizable panels, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, followed list (stays at its end), arriving text (text that streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (the state of a task), swap (one thing changes into another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It also has `TermPane`, a frame with its title in the top line, and `TermStatusLine`, the line at the bottom of a page
with what is going on.

## Documentation

- [Terminal's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/terminal_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. JetBrains Mono and Liberation Mono come with the package under the SIL Open Font License 1.1.
See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
