# Sketch

Flutter controls drawn in pencil on calm paper: every line, circle and icon by hand, hand-lettered labels, a default blue ink, and your own colours in a few lines.

Themed: for apps with a creative or fun theme.

- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui)
- Source: [packages/sketch_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/sketch_ui)
- A whole app in it, a team planner: [site/study/sketch_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/sketch_ui)

## Add the package

```sh
flutter pub add sketch_ui
```

## First app

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    home: SketchScreen(
      topBar: SketchAppBar(
        title: Text('Books'),
      ),
      body: SketchListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default, Marker, Draftsman, Print hand, Notebook, Blueprint, Charcoal, Screen print. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/sketch_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/code/presets/sketch_presets.dart).

Marker, as an example:

```dart
import 'package:sketch_ui/sketch_ui.dart';

import 'presets/sketch_presets.dart'
    as preset;

SketchThemeData themeFor(
  Brightness brightness,
) => preset.markerStyle(
  preset.markerPalette(brightness),
);

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Screen print, after [PlopUI](https://plopui.com) (MIT)

## Palettes

Blue, Graphite, Indigo ink, Sepia, Forest, Plum. Blue is Sketch’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/code/palettes.dart), to copy into the app. Screen print have palettes of their own instead, in the same file as the style.

Graphite, as an example:

```dart
import 'package:sketch_ui/sketch_ui.dart';

import 'palettes.dart' as palettes;

SketchThemeData themeFor(
  Brightness brightness,
) => (brightness == Brightness.dark
    ? palettes.graphite.nightTheme
    : palettes.graphite.dayTheme);

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Sketch, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/sketch.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Sketch

- [SketchDecoration](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchDecoration-class.html)
- [SketchFrame](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchFrame-class.html)
