# Frosted Glass

Frosted Glass for Flutter: translucent panels with bright edges over a softly coloured background, and one solid button for the main action, in light and dark mode.

General: for apps that follow an established design language.

- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui)
- Source: [packages/frosted_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/frosted_ui)
- A whole app in it, a team planner: [site/study/frosted_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/frosted_ui)

## Add the package

```sh
flutter pub add frosted_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill frosted-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  const FrostedApp(
    home: FrostedScaffold(
      topBar: FrostedAppBar(
        title: Text('Books'),
      ),
      body: FrostedListTile(
        title: Text('Stoner'),
        meta: Text('John Williams'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/frosted_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/code/presets/frosted_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/default.md): Frosted Glass for Flutter: translucent panels with bright edges over a softly coloured background, and one solid button for the main action, in light and dark mode.
- [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/studio.md): A work tool: a plain ground, faint light, compact controls 36 tall, small square checks, tighter corners, one typeface, quick motion, tinted chosen rows.
- [Wallpaper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/wallpaper.md): Glass over a picture: the thickest frost and a coarse grain, the light from the upper left, roomy controls 56 tall with large choices, Bricolage throughout, rounder corners.
- [Porcelain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/porcelain.md): Solid panes on a plain ground, in porcelain blue, corners half as round, square-cut checks and switch, edged fields and chips, the chosen row in the accent's tint: glass where it helps, none where it doesn't.
- [Thick glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/thick.md): Heavy, frosted panes with a fine grain, a soft rim, moulded corners and checks, tall controls lifted deeper: calm and tactile.
- [Clear](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/clear.md): The thinnest glass with a bright rim over a smooth sweep of the palette's light, glowing over the night's ground after dark, small choices and slim controls with half the lift: crisp and airy.

Studio, as an example:

```dart
import 'package:frosted_ui/frosted_ui.dart';

import 'presets/frosted_presets.dart'
    as preset;

FrostedThemeData themeFor(
  Brightness brightness,
) => preset.studioStyle(
  preset.quartzPalette(brightness),
);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Opal, Quartz, Garnet, Glacier, Jade, Copper. Opal is Frosted Glass’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/code/palettes.dart), to copy into the app.

Quartz, as an example:

```dart
import 'package:frosted_ui/frosted_ui.dart';

import 'palettes.dart' as palettes;

FrostedThemeData themeFor(
  Brightness brightness,
) => palettes.frostedPalettes
    .firstWhere((p) => p.id == 'quartz')
    .theme(brightness);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Frosted Glass, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/frosted.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Frosted Glass

- [FrostedBackdropView](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBackdropView-class.html): The light behind the glass, laid over its box.
- [FrostedPanel](https://pub.dev/documentation/frosted_ui/latest/frosted_parts/FrostedPanel-class.html): The floating glass panel that menus stand on.
