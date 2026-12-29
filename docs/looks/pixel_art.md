# Pixel

Flutter controls drawn as pixel art: one chunky grid snapped to the device's pixels, stepped corners, hard bevels, dithered light, pixel fonts and icons, in its palette or yours.

Themed: for apps with a creative or fun theme.

- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui)
- Source: [packages/pixel_art_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/pixel_art_ui)
- A whole app in it, a team planner: [site/study/pixel_art_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/pixel_art_ui)

## Add the package

```sh
flutter pub add pixel_art_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill pixel-art-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  PixelApp(
    title: 'Hello',
    theme: PixelThemeData.light(),
    darkTheme: PixelThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: PixelButton(
          onPressed: () => showPixelToast(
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

Default is the package’s own. The others are Dart code to copy into the app: [`presets/pixel_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/code/presets/pixel_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/default.md): Flutter controls drawn as pixel art: one chunky grid snapped to the device's pixels, stepped corners, hard bevels, dithered light, pixel fonts and icons, in its palette or yours.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/quiet.md): Keys keep their bands and bevels; windows are flat, with no light and no drop.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/plain.md): Flat faces and outlines on the pixel grid: no bands, bevels or light.
- [Chunky](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/chunky.md): Pixels half as large again: lines, letters, icons and gaps all grow with them.
- [Handheld](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/handheld.md): The four greens of a handheld console's screen, on flat windows.
- [One ink](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/one_ink.md): A receipt printer: one ink on bare paper. What is chosen is printed solid, everything else is an outline.

Quiet, as an example:

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? PixelThemeData.dark(
        effects: PixelEffects.quiet,
      )
    : PixelThemeData.light(
        effects: PixelEffects.quiet,
      );

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- One ink, after [dotgrain](https://dotgrain.space) (MIT)

## Palettes

Twilight, Meadow, Ember, Dusk, Lagoon, Slate. Twilight is Pixel’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/code/palettes.dart), to copy into the app. One ink has palettes of its own instead, in the same file as the style.

Meadow, as an example:

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'palettes.dart' as palettes;

PixelThemeData themeFor(
  Brightness brightness,
) => palettes.pixelPalettes
    .firstWhere((p) => p.id == 'meadow')
    .theme(brightness);

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Pixel, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/pixel_art.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
