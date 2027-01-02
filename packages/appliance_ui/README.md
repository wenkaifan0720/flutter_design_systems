# appliance_ui

A design system for Flutter that looks like a household appliance: warm plastic, buttons that go down, small lamps and
displays behind glass. The main button is orange, and lamps show what is on. It suits an app that controls or measures
something, such as heating, a timer or a home.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_light.webp" width="71.9%" alt="Appliance on a 1024 × 768 desktop in light mode: the running timer on a pale green display, an orange Stop button, and questions from agents on cards.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_light.webp" width="26%" alt="Appliance on a 402 × 874 phone in light mode: the week's hours as bars on a display, over a printed slip with the entries of each day.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Appliance on a 1024 × 768 desktop in dark mode: three projects, each with a dial for the hours used, beside buttons for Today, Tasks and Time.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_dark.webp" width="26%" alt="Appliance on a 402 × 874 phone in dark mode: the running timer on a dark display, an orange Stop button, and a row of buttons for the five main pages.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance) · [API reference](https://pub.dev/documentation/appliance_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add appliance_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill appliance-ui-screens`

## A first app

```dart
import 'package:appliance_ui/appliance_ui.dart';

void main() => runApp(const ApplianceApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => ApplianceScreen(
    topBar: const ApplianceAppBar(title: Text('Books')),
    body: const ApplianceListGroup(
      children: [ApplianceListTile(title: Text('Middlemarch'))],
    ),
    footer: ApplianceButton.filled(
      onPressed: () => showApplianceToast(context, 'Added'),
      child: const Text('Add a book'),
    ),
  );
}
```

`ApplianceApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your
`MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => ApplianceHost(child: child!),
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

It also has `ApplianceKnob`, a knob to turn, and `ApplianceHousing`, the plastic background of a page or a bar.

## Documentation

- [Appliance's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/appliance_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Barlow and Overpass Mono come with the package under the SIL Open Font License 1.1, and the icons are
Lucide's (ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
