# Cyberpunk

Cyberpunk for Flutter: flat boxes with corners cut at 45°, narrow capitals and small marks at the corners of what has the focus, dark at first, in its colours or yours.

Themed: for apps with a creative or fun theme.

- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui)
- Source: [packages/cyberdeck_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/cyberdeck_ui)
- A whole app in it, a team planner: [site/study/cyberdeck_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/cyberdeck_ui)

## Add the package

```sh
flutter pub add cyberdeck_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill cyberdeck-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() => runApp(
  const CyberdeckApp(
    home: CyberdeckScreen(
      topBar: CyberdeckAppBar(
        title: Text('Books'),
      ),
      body: CyberdeckListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/cyberdeck_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/code/presets/cyberdeck_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/default.md): Cyberpunk for Flutter: flat boxes with corners cut at 45°, narrow capitals and small marks at the corners of what has the focus, dark at first, in its colours or yours.
- [Quiet ops](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/quiet_ops.md): A calm operations desk: small cuts, a faint dot grid, words as written.
- [Neon line](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/neon_line.md): Lit tubes after dark: glowing edges, cards held by their corner brackets, a hex grid under scanlines.
- [Clean room](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/clean_room.md): A lab console: square corners, a heavier line, no HUD layers.

Quiet ops, as an example:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'presets/cyberdeck_presets.dart'
    as preset;

CyberdeckThemeData themeFor(
  Brightness brightness,
) => preset.quietOpsStyle(
  preset.quietOpsPalette(brightness),
);

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Acid, Ice, Magenta, Toxic, Amber, Flare. Acid is Cyberpunk’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/code/palettes.dart), to copy into the app.

Ice, as an example:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'palettes.dart' as palettes;

CyberdeckThemeData themeFor(
  Brightness brightness,
) => palettes.cyberdeckPreset(
  'ice',
  brightness,
);

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Cyberpunk, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/cyberdeck.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Cyberpunk

- [CyberdeckDataFrame](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDataFrame-class.html): A frame with clamped corners round a group of rows.
- [CyberdeckCutBorder](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCutBorder-class.html): The cut corners of every part, as a border you can use anywhere.
