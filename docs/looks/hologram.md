# Hologram

Flutter controls drawn as projected light: one hue rising from emitter lines, lit edges over faint planes, a fine scan raster and crisp solid words, in dark or light mode.

Themed: for apps with a creative or fun theme.

- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui)
- Source: [packages/hologram_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/hologram_ui)
- A whole app in it, a team planner: [site/study/hologram_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/hologram_ui)

## Add the package

```sh
flutter pub add hologram_ui
```

The package carries a skill for coding agents: with it an agent picks the right parts, writes their names as they are and keeps to the look.

```sh
dart run skills@ get --skill hologram-ui-screens
```

In an app with no folder of your agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

## First app

```dart
import 'package:hologram_ui/hologram_ui.dart';

void main() => runApp(
  HologramApp(
    title: 'Hello',
    theme: HologramThemeData.light(),
    darkTheme: HologramThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: HologramButton.primary(
          onPressed: () =>
              showHologramToast(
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

Default is the package’s own. The others are Dart recipes to copy into the app, all in [`presets/hologram_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/presets/hologram_presets.dart), each alone behind its link.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/default.md): Flutter controls drawn as projected light: one hue rising from emitter lines, lit edges over faint planes, a fine scan raster and crisp solid words, in dark or light mode.
- [Full projection](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/full_projection.md): A deep raster, a cone of light under every surface, split edges and deeper parallax.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/plain.md): The identity alone: light edges on faint planes over their emitters, no raster, no jitter.

Full projection, as an example:

```dart
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? HologramThemeData.dark(
        effects:
            HologramEffects.fullProjection,
      )
    : HologramThemeData.light(
        effects:
            HologramEffects.fullProjection,
      );

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Cyan, Jade, Violet, Rose, Amber, Ice. Cyan is Hologram’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/palettes.dart), to copy into the app.

Jade, as an example:

```dart
import 'package:hologram_ui/hologram_ui.dart';

import 'palettes.dart' as palettes;

HologramThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? HologramThemeData.dark(
        colors: palettes
            .hologramPaletteColors(
              'jade',
              brightness,
            ),
      )
    : HologramThemeData.light(
        colors: palettes
            .hologramPaletteColors(
              'jade',
              brightness,
            ),
      );

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Hologram, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/hologram.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Hologram

- [HologramSurface](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSurface-class.html)
- [HologramLight](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramLight-class.html)
