# clay_ui

A claymorphic design system for Flutter: soft, round controls that look like clay on a pale background, with one accent
colour. What can be pressed stands up from the page, and what is filled in is pressed into it. It suits a friendly app
for every day, such as habits, plants, food or something for children.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_light.webp" width="71.9%" alt="Claymorphism on a 1024 × 768 desktop in light mode: projects on soft blue, green and yellow clay cards with bars for their hours.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_light.webp" width="26%" alt="Claymorphism on a 402 × 874 phone in light mode: the running timer on a coral clay card, questions from agents on white ones.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Claymorphism on a 1024 × 768 desktop in dark mode: the running timer on a coral clay card, over questions from agents.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_dark.webp" width="26%" alt="Claymorphism on a 402 × 874 phone in dark mode: the week's hours as clay bars in pressed-in channels, over the entries of each day.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay) · [API reference](https://pub.dev/documentation/clay_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add clay_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill clay-ui-screens`

## A first app

```dart
import 'package:clay_ui/clay_ui.dart';

void main() => runApp(const ClayApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => ClayScreen(
    topBar: const ClayTopBar(title: Text('Books')),
    body: const ClayGroup(children: [ClayListTile(title: Text('Middlemarch'))]),
    footer: ClayButton.filled(
      onPressed: () => showClayToast(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`ClayApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => ClayHost(child: child!),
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

It also has `ClaySurface`, a raised or recessed surface for something of your own, and `ClayWell`, a simple recessed
one.

## Documentation

- [Claymorphism's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/clay_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Rubik and Sono come with the package under the SIL Open Font License 1.1, and the icons are Lucide's
(ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
