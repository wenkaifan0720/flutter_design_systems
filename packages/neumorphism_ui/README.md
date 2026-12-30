# neumorphism_ui

A soft design system for Flutter: every component has the colour of the page and stands out by light and shadow alone,
with one accent colour. What can be pressed is raised, what holds something or is chosen is pressed in, and the accent
colour shows what is on. It suits an app with a few large controls, such as a timer, a player or a heating control.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_light.webp" width="71.9%" alt="Neumorphism on a 1024 × 768 desktop in light mode: the running timer on a round dial with a blue arc, questions from agents on pressed-in panels.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_light.webp" width="26%" alt="Neumorphism on a 402 × 874 phone in light mode: the week's total on a round dial, and the days as bars in pressed-in channels.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Neumorphism on a 1024 × 768 desktop in dark mode: projects on raised panels, each with a round dial for the hours used.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_dark.webp" width="26%" alt="Neumorphism on a 402 × 874 phone in dark mode: the running timer on a round dial, over questions from agents.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism) · [API reference](https://pub.dev/documentation/neumorphism_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add neumorphism_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill neumorphism-ui-screens`

## A first app

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(const NeumorphicApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicScaffold(
    topBar: const NeumorphicAppBar(title: Text('Books')),
    body: const NeumorphicListTile(title: Text('Middlemarch')),
    footer: NeumorphicButton.filled(
      onPressed: () => showNeumorphicSnackBar(context, message: 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`NeumorphicApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your
`MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => NeumorphicHost(child: child!),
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

It also has dials: `NeumorphicDial` for the most important value of a page, `NeumorphicMiniDial` to show a value and
`NeumorphicKnob` to turn.

## Documentation

- [Neumorphism's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/neumorphism_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Manrope and Red Hat Mono come with the package under the SIL Open Font License 1.1, and the icons are
Lucide's (ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
