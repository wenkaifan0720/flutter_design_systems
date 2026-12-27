# Art Deco

Art Deco for Flutter: controls in black lacquer inlaid with brass, stepped cards, inlaid focus lines and lacquers of your own, in light and dark mode.

Distinctive: for apps that want to stand out.

- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui)
- Source: [packages/lacquer_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/lacquer_ui)
- A whole app in it, a team planner: [site/study/lacquer_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/lacquer_ui)

## Add the package

```sh
flutter pub add lacquer_ui
```

## First app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(
  const LacquerApp(
    home: LacquerScreen(
      topBar: LacquerAppBar(
        title: Text('Library'),
      ),
      body: LacquerListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default, Salon, Brand house, Deco office, Silver. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/lacquer_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/presets/lacquer_presets.dart).

Salon, as an example:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

import 'presets/lacquer_presets.dart'
    as preset;

LacquerThemeData themeFor(
  Brightness brightness,
) => preset.salon(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis. Laque noire is Art Deco’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/palettes.dart), to copy into the app.

Laque rouge, as an example:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

import 'palettes.dart' as palettes;

LacquerThemeData themeFor(
  Brightness brightness,
) => palettes.lacquerPreset(
  'rouge',
  brightness,
);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Art Deco, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/lacquer.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Art Deco

- [LacquerMonogram](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerMonogram-class.html)
- [LacquerSeal](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSeal-class.html)
