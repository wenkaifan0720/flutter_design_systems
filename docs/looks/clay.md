# Claymorphism

Claymorphism for Flutter: soft inflated controls, pastel colour, accessible forms, navigation and dialogs in coordinated light and dark themes.

Distinctive: for apps that want to stand out.

- Package: [`clay_ui`](https://pub.dev/packages/clay_ui)
- Source: [packages/clay_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/clay_ui)
- A whole app in it, a team planner: [site/study/clay_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/clay_ui)

## Add the package

```sh
flutter pub add clay_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill clay-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:clay_ui/clay_ui.dart';

void main() => runApp(
  const ClayApp(
    home: ClayScreen(
      topBar: ClayTopBar(
        title: Text('Books'),
      ),
      body: ClayGroup(
        children: [
          ClayListTile(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/clay_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/code/presets/clay_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/default.md): Claymorphism for Flutter: soft inflated controls, pastel colour, accessible forms, navigation and dialogs in coordinated light and dark themes.
- [Matte stone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/stone.md): A calm tool: chalky matte pieces in a low relief with grey shadows, tighter corners, compact controls.
- [Puffy toy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/toy.md): A toy box: the roundest, deepest clay, a strong light and a soft shadow, keys that squash under a finger.
- [Studio lavender](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/studio.md): A design tool: light straight from the top, a lighter shadow, wider filled keys with tracked words.
- [Glossy candy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/candy.md): A sweet shop: glazed pieces with a bright streak, shadows in the key's own hue, pill keys, a deeper relief.
- [Paper cut](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/paper.md): Layers of card: a thin relief with crisp dark shadows, light from the top, small corners, a hairline round every piece, keys that stay put.
- [Cushion](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/cushion.md): A stitched cushion: a crisp seam along the top and the bottom of every piece, a wide soft shadow under it, very round corners and pale colours with dark words.

Matte stone, as an example:

```dart
import 'package:clay_ui/clay_ui.dart';

import 'presets/clay_presets.dart'
    as preset;

ClayThemeData themeFor(
  Brightness brightness,
) => preset.stoneStyle(
  preset.stoneColors(brightness),
);

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Cushion, after [1st-Pouf](https://1st-pouf.worksonmy.dev) (MIT)

## Palettes

Clay, Mint, Sky, Butter, Peach, Lavender. Clay is Claymorphism’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/code/palettes.dart), to copy into the app. Cushion has palettes of its own instead, in the same file as the style.

Mint, as an example:

```dart
import 'package:clay_ui/clay_ui.dart';

import 'palettes.dart' as palettes;

ClayThemeData themeFor(
  Brightness brightness,
) => palettes.mint.theme(brightness);

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Claymorphism, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/clay.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Claymorphism

- [ClaySurface](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClaySurface-class.html): A volume of clay with something on it.
- [ClayWell](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayWell-class.html): A hollow pressed into the page: what fields and tracks are made of.
