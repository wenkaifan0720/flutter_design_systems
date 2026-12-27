# Minimal

A precise, quiet design system for Flutter: hairlines, dense rows, mono tabular figures and one primary colour, in light and dark mode, in its own palette or yours.

General: for apps that follow an established design language.

- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui)
- Source: [packages/minimal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/minimal_ui)
- A whole app in it, a team planner: [site/study/minimal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/minimal_ui)

## Add the package

```sh
flutter pub add minimal_ui
```

## First app

```dart
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Books',
    home: MinimalScaffold(
      topBar: MinimalAppBar(title: 'Books'),
      body: MinimalListTile(
        title: Text('Middlemarch'),
      ),
    ),
  ),
);
```

## Style presets

Default, Console, Paper, Bento, Magazine, Flip phone, Dairy. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/minimal_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/presets/minimal_presets.dart).

Console, as an example:

```dart
import 'package:minimal_ui/minimal_ui.dart';

import 'presets/minimal_presets.dart'
    as preset;

MinimalThemeData themeFor(
  Brightness brightness,
) => preset.consoleStyle(
  preset.consoleColors(brightness),
);

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Bento, after [HeroUI](https://heroui.com) (Apache-2.0)
- Magazine, after [shadcn/ui’s Sera](https://ui.shadcn.com) (MIT)
- Flip phone, after [Astryx’s Y2K theme](https://astryx.atmeta.com) (MIT)
- Dairy, after [Astryx’s Butter theme](https://astryx.atmeta.com) (MIT)

- Magazine sets its headings in Bodoni Moda: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa-OFL.txt)).
- Dairy sets its headings in Outfit: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit-OFL.txt)).

## Palettes

Standard, Graphite, Ember, Iris, Lagoon, Berry. Standard is Minimal’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/palettes.dart), to copy into the app. Paper, Bento, Magazine, Flip phone and Dairy have palettes of their own instead, in the same file as the style.

Graphite, as an example:

```dart
import 'package:minimal_ui/minimal_ui.dart';

import 'palettes.dart' as palettes;

MinimalThemeData themeFor(
  Brightness brightness,
) => palettes.minimalPaletteTheme(
  'graphite',
  brightness,
);

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Minimal, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/minimal.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Minimal

- [MinimalKitPanel](https://pub.dev/documentation/minimal_ui/latest/minimal_parts/MinimalKitPanel-class.html)
- [MinimalCodeBlock](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCodeBlock-class.html)
