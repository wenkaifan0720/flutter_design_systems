# Polariscope

Flutter controls moulded in clear plastic and seen between polarisers: stress shows as interference colours under each press, on a dark field or a light one.

Themed: for apps with a creative or fun theme.

- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui)
- Source: [packages/polariscope_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/polariscope_ui)
- A whole app in it, a team planner: [site/study/polariscope_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/polariscope_ui)

## Add the package

```sh
flutter pub add polariscope_ui
```

## First app

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  PolariscopeApp(
    title: 'Hello',
    theme: PolariscopeThemeData.light(),
    darkTheme: PolariscopeThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: PolariscopeButton.primary(
          onPressed: () =>
              showPolariscopeToast(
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

Default, Vivid, Quiet, Plain, Amber. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/polariscope_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/code/presets/polariscope_presets.dart).

Vivid, as an example:

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? PolariscopeThemeData.dark(
        effects: PolariscopeEffects.vivid,
      )
    : PolariscopeThemeData.light(
        effects: PolariscopeEffects.vivid,
      );

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Analyser, Sodium, Cobalt, Jade, Violet, Graphite. Analyser is Polariscope’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/code/palettes.dart), to copy into the app.

Sodium, as an example:

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

import 'palettes.dart' as palettes;

PolariscopeThemeData themeFor(
  Brightness brightness,
) => palettes.polariscopePalettes
    .firstWhere((p) => p.id == 'sodium')
    .theme(brightness);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Polariscope, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/polariscope.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
