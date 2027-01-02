# spectrum_ui

A design system for Flutter based on Adobe's Spectrum 2: a grey frame round white panels, black headings and rounded
buttons. Only the main button and what people make have colour. It suits an app in which people create or manage things,
such as an editor or a library of pictures.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/desktop_light.webp" width="71.9%" alt="Adobe Spectrum on a 1024 × 768 desktop in light mode: a chat with an agent on a white sheet over a grey workspace, faint coloured light in the message field.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/phone_light.webp" width="26%" alt="Adobe Spectrum on a 402 × 874 phone in light mode: the running timer on a grey card with a black Stop button, and questions from agents.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Adobe Spectrum on a 1024 × 768 desktop in dark mode: the week's hours as bars on a near-black sheet, today's in blue.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/phone_dark.webp" width="26%" alt="Adobe Spectrum on a 402 × 874 phone in dark mode: projects on near-black cards, each with a bar for its hours and the people and agents on it.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum/) · [Try the sample app](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum) · [API reference](https://pub.dev/documentation/spectrum_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum), a sample app for planning a team's work, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

Not affiliated with or endorsed by Adobe.

## Install

```sh
flutter pub add spectrum_ui
```

For a coding agent there is a [skill](https://pub.dev/packages/skills), instructions that it reads:
`dart run skills@ get --skill spectrum-ui-screens`

## A first app

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(const SpectrumApp(home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      const SpectrumAppBar(title: Text('Books')),
      const SpectrumListTile(title: Text('Middlemarch')),
      SpectrumButton(
        variant: SpectrumButtonVariant.accent,
        onPressed: () => showSpectrumToast(context, const Text('Added')),
        child: const Text('Add a book'),
      ),
    ],
  );
}
```

`SpectrumApp` takes the place of `MaterialApp`, with the theme, page transitions and toasts. To keep your `MaterialApp`:

```dart
MaterialApp(
  builder: (context, child) => SpectrumHost(child: child!),
  home: const Placeholder(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, money field, phone field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, filter editor, rating, file upload, date picker, date range picker, month picker, time picker, time range picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, colour picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, table of contents, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, data grid, divider, scroll area, resizable panels, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, go to a row, followed list (stays at its end), arriving text (as it streams in), code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark (a task's state), swap (one for another), meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It comes with 374 icons and 86 pictures for empty pages.

## Documentation

- [Adobe Spectrum's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum/): how to change its colours and shapes, and build
  an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/spectrum_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. What comes from Adobe's open-source Spectrum is under the Apache License 2.0, and the typefaces are under the
SIL Open Font License 1.1. See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES). Adobe and Spectrum are trademarks of Adobe.
Its logos and its typeface are not in this package.
