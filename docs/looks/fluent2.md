# Fluent

Fluent for Flutter, after Microsoft's Fluent 2: forms, navigation, data grids and charts in Fluent's colours or your brand's, in light and dark mode, on acrylic with Fluent icons.

General: for apps that follow an established design language.

An independent Flutter implementation of Microsoft's Fluent 2, not affiliated with or endorsed by Microsoft.

- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui)
- Source: [packages/fluent2_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/fluent2_design_ui)
- A whole app in it, a team planner: [site/study/fluent2_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/fluent2_design_ui)

## Add the package

```sh
flutter pub add fluent2_design_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill fluent2-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(
    home: Fluent2Scaffold(
      topBar: Fluent2AppBar(
        title: Text('Books'),
      ),
      body: Fluent2ListItem(
        title: Text('Middlemarch'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/fluent2_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/presets/fluent2_presets.dart), [`presets/high_contrast.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/presets/high_contrast.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/default.md): Fluent for Flutter, after Microsoft's Fluent 2: forms, navigation, data grids and charts in Fluent's colours or your brand's, in light and dark mode, on acrylic with Fluent icons.
- [Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/desktop.md): At home on Windows: its own typeface, a deeper blue, tighter corners and compact controls.
- [Brand portal](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/portal.md): A customer’s portal in the brand’s green: corners twice as round, roomy controls and filled icons.
- [Data desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/desk.md): Tables all day: indigo, compact controls, small corners, a flat page and no motion.
- [Editorial](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/editorial.md): For long reading: larger type, more space, smooth corners and one deep red.
- [Square](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/square.md): A hard-edged tool: no rounding anywhere, heavier lines, plum and filled icons.
- [High contrast](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/fluent2/high_contrast.md): For people with low vision: white lines and words on black, bright blue for what is chosen, yellow links and no shadow.

Desktop, as an example:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'presets/fluent2_presets.dart'
    as preset;

Fluent2ThemeData themeFor(
  Brightness brightness,
) => preset.desktopTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- High contrast, after [Fluent’s high-contrast theme](https://github.com/microsoft/fluentui) (MIT)

## Palettes

Lapis, Iris, Juniper, Pumpkin, Berry, Flint. Lapis is Fluent’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/code/palettes.dart), to copy into the app. High contrast keeps to its own colours.

Iris, as an example:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'palettes.dart' as palettes;

Fluent2ThemeData themeFor(
  Brightness brightness,
) => palettes.fluent2Palettes
    .firstWhere((p) => p.id == 'iris')
    .theme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Fluent, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/fluent2.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Fluent

- [Fluent2Plate](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Plate-class.html): The surface that cards, menus and dialogs are made of.
- [Fluent2WinSurface](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_parts/Fluent2WinSurface-class.html): What floats over a page on Windows, in acrylic.
