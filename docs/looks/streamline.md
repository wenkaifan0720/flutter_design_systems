# Streamline

Flutter controls in 1930s-50s streamline chrome: polished bezels, enamel panels and cast catalin keys that travel when pressed, in light mode and a Space-age dark mode.

Themed: for apps with a creative or fun theme.

- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui)
- Source: [packages/streamline_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/streamline_ui)
- A whole app in it, a team planner: [site/study/streamline_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/streamline_ui)

## Add the package

```sh
flutter pub add streamline_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill streamline-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  StreamlineApp(
    title: 'Hello',
    theme: StreamlineThemeData.light(),
    darkTheme: StreamlineThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: StreamlineButton.primary(
          onPressed: () =>
              showStreamlineToast(
                context,
                const Text('Saved'),
              ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/streamline_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/code/presets/streamline_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/default.md): Flutter controls in 1930s-50s streamline chrome: polished bezels, enamel panels and cast catalin keys that travel when pressed, in light mode and a Space-age dark mode.
- [Vivid](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/vivid.md): More of everything the chrome does: brighter reflections and a stronger lamp.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/quiet.md): Satin chrome with soft reflections.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/plain.md): Brushed chrome with no reflection and no ornament.
- [Brushed](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/brushed.md): Brushed aluminium: grey satin panels, small corners, no ornament and one signal colour.

Vivid, as an example:

```dart
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? StreamlineThemeData.dark(
        effects: StreamlineEffects.vivid,
      )
    : StreamlineThemeData.light(
        effects: StreamlineEffects.vivid,
      );

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Streamline, Pullman, Diner, Bakelite, Coral, Zephyr. Streamline is Streamline’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/code/palettes.dart), to copy into the app.

Pullman, as an example:

```dart
import 'package:streamline_ui/streamline_ui.dart';

import 'palettes.dart' as palettes;

StreamlineThemeData themeFor(
  Brightness brightness,
) => palettes.streamlinePalettes
    .firstWhere((p) => p.id == 'pullman')
    .theme(brightness);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Streamline, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/streamline.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
