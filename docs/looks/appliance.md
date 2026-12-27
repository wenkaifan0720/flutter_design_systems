# Appliance

Flutter controls inspired by household appliances, with moulded keys, indicator lights, recessed displays and responsive navigation in light and dark themes.

Distinctive: for apps that want to stand out.

- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui)
- Source: [packages/appliance_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/appliance_ui)
- A whole app in it, a team planner: [site/study/appliance_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/appliance_ui)

## Add the package

```sh
flutter pub add appliance_ui
```

## First app

```dart
import 'package:appliance_ui/appliance_ui.dart';

void main() => runApp(
  const ApplianceApp(
    home: ApplianceScreen(
      topBar: ApplianceAppBar(
        title: Text('Books'),
      ),
      body: ApplianceListGroup(
        children: [
          ApplianceListTile(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default, Lab bench, Toy radio, Mixing desk, Pocket calculator, Bakelite. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/appliance_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/code/presets/appliance_presets.dart).

Lab bench, as an example:

```dart
import 'package:appliance_ui/appliance_ui.dart';

import 'presets/appliance_presets.dart'
    as preset;

ApplianceThemeData themeFor(
  Brightness brightness,
) => preset.labStyle(
  preset.labColors(brightness),
);

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Bakelite, after [Bevel](https://bevel-ui.vercel.app) (MIT)

## Palettes

Warm, Mint, Butter, Powder, Blush, Slate. Warm is Appliance’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/code/palettes.dart), to copy into the app. Bakelite have palettes of their own instead, in the same file as the style.

Mint, as an example:

```dart
import 'package:appliance_ui/appliance_ui.dart';

import 'palettes.dart' as palettes;

ApplianceThemeData themeFor(
  Brightness brightness,
) => palettes.mint.theme(brightness);

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Appliance, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/appliance.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Appliance

- [ApplianceHousing](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHousing-class.html)
- [ApplianceKnob](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceKnob-class.html)
- [ApplianceControlLamp](https://pub.dev/documentation/appliance_ui/latest/appliance_parts/ApplianceControlLamp-class.html)
