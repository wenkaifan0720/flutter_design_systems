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

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill lacquer-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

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

Default is the package’s own. The others are Dart code to copy into the app: [`presets/lacquer_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/presets/lacquer_presets.dart), [`presets/ocean_drive.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/presets/ocean_drive.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/default.md): Art Deco for Flutter: controls in black lacquer inlaid with brass, stepped cards, inlaid focus lines and lacquers of your own, in light and dark mode.
- [Salon](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/salon.md): A grand room: oxblood lacquer and gold on warm ebony, a Greek key round every panel, the rich trim, everything a size up.
- [Brand house](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/brand_house.md): A brand's own typefaces and green, a setback fret, a wider main button.
- [Deco office](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/deco_office.md): The quietest lacquer, for tools: slate and pewter, plain strings, square notched corners, small square switches, no motion.
- [Silver](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/silver.md): Silver laid in for brass; in light mode a cool paper, the main button in black and red only for what stops or deletes.
- [Ocean Drive](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/ocean_drive.md): The hotels at the beach of Miami: pastel walls and awnings in light mode, their stepped lines in neon in dark mode.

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

- Salon sets its headings in Playfair Display: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay-OFL.txt)).
- Brand house sets its headings in Playfair Display: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay-OFL.txt)).
- Brand house sets its words in Inter: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter-OFL.txt)).
- Deco office sets its words in Inter: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter-OFL.txt)).
- Ocean Drive sets its titles and figures in Poiret One: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PoiretOne.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PoiretOne-OFL.txt)).

## Palettes

Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis. Laque noire is Art Deco’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/palettes.dart), to copy into the app. Ocean Drive has palettes of its own instead, in the same file as the style.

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

- [LacquerMonogram](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerMonogram-class.html): A tile with one letter, at the start of a row.
- [LacquerSeal](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSeal-class.html): The red seal at the end of a field with an error.
