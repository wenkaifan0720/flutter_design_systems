# IBM Carbon

IBM Carbon for Flutter, an independent implementation of IBM's Carbon Design System: its four themes, layers, IBM Plex type, icons, sizes, focus and components.

General: for apps that follow an established design language.

An independent Flutter implementation of IBM's Carbon Design System, not affiliated with or endorsed by IBM.

- Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui)
- Source: [packages/carbon_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/carbon_ui)
- A whole app in it, a team planner: [site/study/carbon_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/carbon_ui)

## Add the package

```sh
flutter pub add carbon_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill carbon-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() => runApp(
  const CarbonApp(
    home: CarbonScreen(
      topBar: CarbonAppBar(
        title: Text('Books'),
      ),
      body: CarbonListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

White is the package’s own. The others are Dart code to copy into the app: [`presets/carbon_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/code/presets/carbon_presets.dart). Each link leads to one of them.

- [White](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/default.md): IBM Carbon for Flutter, an independent implementation of IBM's Carbon Design System: its four themes, layers, IBM Plex type, icons, sizes, focus and components.
- [Gray 10](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g10.md): Carbon’s Gray 10: white cards on a light grey page.
- [Gray 90](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g90.md): Carbon’s Gray 90: a dark grey page with lighter cards.
- [Gray 100](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g100.md): Carbon’s Gray 100: the darkest page.

Gray 10, as an example:

```dart
import 'package:carbon_ui/carbon_ui.dart';

import 'presets/carbon_presets.dart'
    as preset;

CarbonThemeData themeFor(
  Brightness brightness,
) => CarbonThemeData(
  colors: preset.g10Palette(brightness),
);

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Blue, Purple, Cyan, Teal, Magenta, Cool gray. Blue is IBM Carbon’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/code/palettes.dart), to copy into the app.

Purple, as an example:

```dart
import 'package:carbon_ui/carbon_ui.dart';

import 'palettes.dart' as palettes;

CarbonThemeData themeFor(
  Brightness brightness,
) => CarbonThemeData(
  colors: palettes.purple.colors(
    CarbonColors.of(brightness),
  ),
);

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in IBM Carbon, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/carbon.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in IBM Carbon

- [CarbonLayer](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonLayer-class.html): Says how many layers up from the page a part stands, so that its fill is one step apart.
- [CarbonFocusBorder](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonFocusBorder-class.html): Carbon’s focus border, for a part of your own.
