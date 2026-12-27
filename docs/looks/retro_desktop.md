# Retro Desktop

Retro Desktop for Flutter: the pixel-era desktop of square windows, one-pixel bevels and striped title bars, in two appearances, in light and dark mode, in your colours.

Themed: for apps with a creative or fun theme.

- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui)
- Source: [packages/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/retro_desktop_ui)
- A whole app in it, a team planner: [site/study/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/retro_desktop_ui)

## Add the package

```sh
flutter pub add retro_desktop_ui
```

## First app

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    home: RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(
        title: Text('Books'),
      ),
      body: RetroDesktopListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default, Teal desk, Graphite, One-bit, Workstation, Paper. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/presets/presets.dart).

Teal desk, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'presets/presets.dart' as preset;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => preset.presetTheme(
  preset.tealDesk,
  brightness,
);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Classic, Lagoon, Berry, Marmalade, Slate, Lime. Classic is Retro Desktop’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/palettes.dart), to copy into the app.

Lagoon, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart' as palettes;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => palettes.lagoon.theme(brightness);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Retro Desktop, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/retro_desktop.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `reorderable-list`, `board`, `animated-rows`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Retro Desktop

- [RetroDesktopWindow](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopWindow-class.html)
- [RetroDesktopDesktop](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDesktop-class.html)
