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

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill minimal-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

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

Default is the package’s own. The others are Dart code to copy into the app: [`presets/minimal_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/presets/minimal_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/default.md): A precise, quiet design system for Flutter: hairlines, dense rows, mono tabular figures and one primary colour, in light and dark mode, in its own palette or yours.
- [Console](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/console.md): A terminal of a tool: cyan on slate, Geist Mono for every word, square corners, 28 px controls, 14 px checks and cards set into the page.
- [Paper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/paper.md): A sheet of warm paper: a cream page, terracotta, 12 px corners, roomy 44 px controls, 22 px choices and rows apart by space.
- [Bento](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/bento.md): A lunch box: no lines, white boxes on a grey tray, every group of rows in its own box, and buttons as pills.
- [Magazine](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/magazine.md): A printed page: large headings in Bodoni Moda, square corners, wide air, black ink, and fields that are a line to write on.
- [Flip phone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/flip_phone.md): A phone menu from 2003: square white boxes in thin dark outlines on lavender, with lime for the second button.
- [Dairy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/dairy.md): A milk carton: one ink prints every heading, label and button in round Outfit on butter.
- [Merge](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/merge.md): A code review: lists in framed boxes under a grey head row, an orange line under the chosen tab, blue links, and green for the one button that finishes it.
- [Swiss poster](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/swiss_poster.md): A concert poster from Zürich: one heavy grotesque set very large, a whole side printed in one red, and a thick rule where others draw a box.
- [Metro map](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/metro_map.md): The map in the station: one thick coloured line runs past every page, what stands on it is outlined in its colour, and a choice is a stop.
- [Pinboard](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/pinboard.md): A board of pins: soft boxes the colour of sand on white, no line anywhere, black where you are, and a single red.
- [Control room](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/control_room.md): Screens that are watched all day: a dark side, a grey page, white panels with small corners, and much on them.
- [Data centre](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/data_centre.md): The console of a large computer service: a dark bar across the window, white panels with round corners, and pills drawn in blue.
- [E-reader](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/e_reader.md): A screen of paper and ink: a book typeface, firm outlines, no shadow and no motion, and what is chosen printed in reverse.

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
- Merge, after [GitHub Primer](https://primer.style) (MIT)
- Metro map, after [Grommet](https://grommet.io) (Apache-2.0)
- Pinboard, after [Gestalt](https://gestalt.pinterest.systems) (Apache-2.0)
- Control room, after [Blueprint](https://blueprintjs.com) (Apache-2.0)
- Data centre, after [Cloudscape](https://cloudscape.design) (Apache-2.0)

- Magazine sets its headings in Bodoni Moda: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa-OFL.txt)).
- Dairy sets its headings in Outfit: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit-OFL.txt)).
- Swiss poster sets everything in Inter Tight: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/InterTight.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/InterTight-OFL.txt)).
- Metro map sets everything in Cabin: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Cabin.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Cabin-OFL.txt)).
- Pinboard sets everything in Plus Jakarta Sans: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/PlusJakartaSans.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/PlusJakartaSans-OFL.txt)).
- Data centre sets everything in Open Sans: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/OpenSans.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/OpenSans-OFL.txt)).
- E-reader sets everything in Literata: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Literata.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Literata-OFL.txt)).

## Palettes

Standard, Graphite, Ember, Iris, Lagoon, Berry. Standard is Minimal’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/palettes.dart), to copy into the app. Paper, Bento, Magazine, Flip phone, Dairy, Merge, Swiss poster, Metro map, Pinboard, Control room, Data centre and E-reader have palettes of their own instead, in the same file as the style.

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

- [MinimalKitPanel](https://pub.dev/documentation/minimal_ui/latest/minimal_parts/MinimalKitPanel-class.html): The floating panel that menus and popovers stand on.
- [MinimalCodeBlock](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCodeBlock-class.html): A block of code, a command or a key, with a button that copies it.
