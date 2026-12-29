# Terminal

Terminal widgets for Flutter: an app drawn on a character grid, with box-drawn panes, bracketed buttons, inverse selection and keys beside every action.

Themed: for apps with a creative or fun theme.

- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui)
- Source: [packages/terminal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/terminal_ui)
- A whole app in it, a team planner: [site/study/terminal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/terminal_ui)

## Add the package

```sh
flutter pub add terminal_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill terminal-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    home: TermScreen(
      title: Text('books'),
      body: TermListTile(
        title: Text('stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/soft_shell.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/soft_shell.dart), [`presets/phosphor.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/phosphor.dart), [`presets/operator.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/operator.dart), [`presets/bbs.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/bbs.dart), [`presets/modern_tui.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/presets/modern_tui.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/default.md): Terminal widgets for Flutter: an app drawn on a character grid, with box-drawn panes, bracketed buttons, inverse selection and keys beside every action.
- [Soft shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/soft_shell.md): A friendly shell: rounded frames, round brackets, a bar cursor, airy lines and two-line controls.
- [Phosphor](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/phosphor.md): One glowing colour on a black tube in dark mode, the printer's paper with green bars in light mode: heavy frames, bigger letters, a steady block cursor and no second hue anywhere.
- [Operator](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/operator.md): A dense console: double-line frames, an underline cursor, small type on tight lines and a 44-point finger floor.
- [BBS](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/bbs.md): A dial-up board: ASCII frames and glyphs, angle brackets, a line spinner, # bars and bigger letters.
- [Modern TUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/terminal/modern_tui.md): Today's terminal apps: block buttons without brackets, round switches and chips, a steady bar cursor and two-line controls.

Soft shell, as an example:

```dart
import 'package:terminal_ui/terminal_ui.dart';

import 'presets/soft_shell.dart' as preset;

TermThemeData themeFor(
  Brightness brightness,
) => preset.softShell.theme(brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Standard, Harbour, Dusk, Mono, Phosphor, Amber. Standard is Terminal’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/code/palettes.dart), to copy into the app. Phosphor has palettes of its own instead, in the same file as the style.

Harbour, as an example:

```dart
import 'package:terminal_ui/terminal_ui.dart';

import 'palettes.dart' as palettes;

TermThemeData themeFor(
  Brightness brightness,
) => palettes.termPaletteTheme(
  palettes.harbor,
  brightness,
);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Terminal, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/terminal.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `reorderable-list`, `board`, `animated-rows`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Terminal

- [TermPane](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermPane-class.html): A box-drawn frame with a title in its top line: the card and the window.
- [TermFramePainter](https://pub.dev/documentation/terminal_ui/latest/terminal_parts/TermFramePainter-class.html): Paints that frame, for a part of your own.
