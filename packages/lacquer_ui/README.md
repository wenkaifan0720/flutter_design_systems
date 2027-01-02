# lacquer_ui

An Art Deco design system for Flutter: black lacquer, thin brass lines, stepped corners and letters like those over a
grand hotel. One framed card is the showpiece of a page, and the rest are plain rows. It suits an app for an occasion,
such as a hotel, a theatre or a wedding.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_light.webp" width="71.9%" alt="Art Deco on a 1024 × 768 desktop in light mode: a clock and the running timer in a stepped brass frame, a red Stop button, and questions from agents.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_light.webp" width="26%" alt="Art Deco on a 402 × 874 phone in light mode: the week's hours as a skyline of brass towers, today's in red, in a stepped frame on cream.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Art Deco on a 1024 × 768 desktop in dark mode: three projects in brass frames on black, each with a fan that fills with the hours used.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_dark.webp" width="26%" alt="Art Deco on a 402 × 874 phone in dark mode: a clock and the running timer in a stepped brass frame on black, over a brass Stop button.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer) · [API reference](https://pub.dev/documentation/lacquer_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add lacquer_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill lacquer-ui-screens`

## A first app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(const LacquerApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => LacquerScreen(
    topBar: const LacquerAppBar(title: Text('Books')),
    body: const LacquerListTile(title: Text('Middlemarch')),
    footer: LacquerButton.primary(
      onPressed: () => showLacquerToast(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`LacquerApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => LacquerHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, rating, file upload, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, divider, scroll area, resizable panels, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It also has `LacquerMonogram`, the first letter of a name in a square, and `LacquerSeal`, a red mark for an error.

## Documentation

- [Art Deco's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/lacquer_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Marcellus, Jost, Courier Prime and Amiri come with the package under the SIL Open Font License 1.1, and
the icons are Lucide's (ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
