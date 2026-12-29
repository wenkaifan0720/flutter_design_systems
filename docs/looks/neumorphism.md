# Neumorphism

Neumorphism for Flutter: every part is moulded from one wall colour, raised or pressed in by paired light and shadow, with one pigment marking what acts.

Distinctive: for apps that want to stand out.

- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui)
- Source: [packages/neumorphism_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/neumorphism_ui)
- A whole app in it, a team planner: [site/study/neumorphism_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/neumorphism_ui)

## Add the package

```sh
flutter pub add neumorphism_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill neumorphism-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  const NeumorphicApp(
    title: 'Books',
    home: NeumorphicScaffold(
      topBar: NeumorphicAppBar(
        title: Text('Books'),
      ),
      body: NeumorphicListTile(
        title: Text('Stoner'),
        subtitle: Text('John Williams'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/neumorphic_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/code/presets/neumorphic_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/default.md): Neumorphism for Flutter: every part is moulded from one wall colour, raised or pressed in by paired light and shadow, with one pigment marking what acts.
- [Pillow](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/pillow.md): Soft and round: capsule keys, chips and fields, swelling faces, a wider blur, roomy controls and an unhurried press.
- [Console](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/console.md): A working instrument: compact controls, tight corners, a shallow crisp relief and quick motion.
- [Pebble](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/pebble.md): Smooth stones: round domed checks and radios, tall domed keys, convex chips, a deep relief.
- [Linen](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/linen.md): Quiet print, calm and roomy: tall controls, small corners, a low relief in soft light, slim checks and switch.
- [Moonstone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/moonstone.md): Dark-first: keys, fields and round icon keys dished into the stone, under a cool blue accent.
- [Hairline](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/hairline.md): The relief let down until almost nothing is left of it, and a fine line round every part in its place.

Pillow, as an example:

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'presets/neumorphic_presets.dart'
    as preset;

NeumorphicThemeData themeFor(
  Brightness brightness,
) => preset.pillowStyle(
  preset.pillowColors(brightness),
);

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Porcelain, Pompeii, Verona, Siena, Tyrian, Capri. Porcelain is Neumorphism’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/code/palettes.dart), to copy into the app.

Pompeii, as an example:

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'palettes.dart' as palettes;

NeumorphicThemeData themeFor(
  Brightness brightness,
) => palettes.neumorphicPaletteTheme(
  'pompeii',
  brightness,
);

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Neumorphism, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/neumorphism.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Neumorphism

- [NeumorphicSurface](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicSurface-class.html): The soft surface that slabs and wells are made of.
- [NeumorphicKnob](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicKnob-class.html): A round knob for a level, on a scale of ticks that light up.
