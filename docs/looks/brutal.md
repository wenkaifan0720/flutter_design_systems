# Brutalism

Brutalism for Flutter, a neo-brutalist design system: heavy black rules, square corners, a hard shadow under what you can press and one flat colour block a screen.

Distinctive: for apps that want to stand out.

- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui)
- Source: [packages/brutal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/brutal_ui)
- A whole app in it, a team planner: [site/study/brutal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/brutal_ui)

## Add the package

```sh
flutter pub add brutal_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill brutal-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:brutal_ui/brutal_ui.dart';

void main() => runApp(
  const BrutalApp(
    home: BrutalScreen(
      topBar: BrutalAppBar(
        title: Text('Books'),
      ),
      body: BrutalListGroup(
        children: [
          BrutalListTile(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/brutal_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/code/presets/brutal_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/default.md): Brutalism for Flutter, a neo-brutalist design system: heavy black rules, square corners, a hard shadow under what you can press and one flat colour block a screen.
- [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/ledger.md): A quiet working tool: a short shadow in the blue block, compact controls that don't move when pressed, a focus outline.
- [Billboard](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/billboard.md): Louder than the default: capitals tracked wide, a 4 px rule, a 10 px striped shadow.
- [Newsprint](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/newsprint.md): Ink and paper only, its identity in its colours (shown in them first): a 3 px double rule and a halftone shadow.
- [Pop sticker](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/sticker.md): 16 px corners and pill buttons and chips, a heavy hatched shadow, controls that lift.
- [Building blocks](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/brutal/building_blocks.md): A box of toy bricks: pieces with small round corners and a short black shadow on a pale coloured page.

Ledger, as an example:

```dart
import 'package:brutal_ui/brutal_ui.dart';

import 'presets/brutal_presets.dart'
    as preset;

BrutalThemeData themeFor(
  Brightness brightness,
) => preset.ledgerStyle(
  preset.ledgerColors(brightness),
);

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Building blocks, after [Neobrutalism components](https://www.neobrutalism.dev) (MIT)

## Palettes

Raw, Poster, Zine, Riso, Blueprint, Acid. Raw is Brutalism’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/code/palettes.dart), to copy into the app. Building blocks has palettes of its own instead, in the same file as the style.

Poster, as an example:

```dart
import 'package:brutal_ui/brutal_ui.dart';

import 'palettes.dart' as palettes;

BrutalThemeData themeFor(
  Brightness brightness,
) => palettes.poster.theme(brightness);

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Brutalism, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/brutal.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Brutalism

- [BrutalBlock](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalBlock-class.html): A square panel with a thick rule: the card.
- [BrutalRule](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalRule-class.html): A line in the design system’s own thickness, across or down.
