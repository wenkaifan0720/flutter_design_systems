# liquid_glass_design_ui

A design system for Flutter in the style of Apple's Liquid Glass: controls of glass that bend and blur the page under
them. Only the controls are glass, not the page. It suits an app that should feel at home on a new iPhone.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_light.webp" width="71.9%" alt="Liquid Glass on a 1024 × 768 desktop in light mode: a project's chat with three pictures under glass tabs, beside a glass sidebar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_light.webp" width="26%" alt="Liquid Glass on a 402 × 874 phone in light mode: questions from agents on white cards, the running timer and the main pages on bars of glass over them.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Liquid Glass on a 1024 × 768 desktop in dark mode: the week's hours as blue bars, the running timer on a bar of glass, beside a glass sidebar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_dark.webp" width="26%" alt="Liquid Glass on a 402 × 874 phone in dark mode: tasks that show through the glass of the running timer and the bar of main pages.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass) · [API reference](https://pub.dev/documentation/liquid_glass_design_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

Not affiliated with or endorsed by Apple. Liquid Glass is Apple's name for the material of its own
platforms.

## Install

```sh
flutter pub add liquid_glass_design_ui
```

In a browser it needs WebAssembly: add `--wasm` to `flutter run` and to `flutter build web`. Without it the glass is a
plain colour.

On Windows the glass is a plain colour too: Impeller, which Flutter draws an app with there, can't compile its shaders yet.
To see the glass, switch Impeller off in `windows/runner/main.cpp`:

```cpp
flutter::DartProject project(L"data");
project.set_impeller_switch(flutter::ImpellerSwitch::Disabled);  // add this line
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill liquid-glass-design-ui-screens`

## A first app

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() => runApp(const GlassApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      const GlassNavigationBar(title: Text('Books')),
      const GlassListSection(
        children: [GlassListRow(title: Text('Middlemarch'))],
      ),
      GlassButton(
        onPressed: () =>
            GlassToaster.show(context, const RawToast(message: 'Added')),
        child: const Text('Add a book'),
      ),
    ],
  );
}
```

`GlassApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => GlassHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, rating, file upload, date picker, date range picker, time picker, date-time picker, inline calendar, wheel picker, ruler picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, followed list (stays at its end), arriving text (text that streams in), code block, sound bars, avatar, avatar group, count badge, tag, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (the state of a task), swap (one thing changes into another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It also has `Glass`, a pane of glass, `GlassGroup`, whose panes flow together, and `GlassUnfold`, a pane that opens out
of another. It has no icons.

## Documentation

- [Liquid Glass's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/): the glass, its colours, speed
  and the web.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/liquid_glass_design_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, macOS and the web. It is untested
on Linux, and hardly tested on Windows.

## Licence

BSD 3-Clause, in [LICENSE](LICENSE).
