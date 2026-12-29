# Gloss

Skeuomorphic widgets for Flutter with glazed controls, recessed panels, accessible forms, navigation, and charts in coordinated light and dark themes.

Distinctive: for apps that want to stand out.

- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui)
- Source: [packages/gloss_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/gloss_ui)
- A whole app in it, a team planner: [site/study/gloss_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/gloss_ui)

## Add the package

```sh
flutter pub add gloss_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill gloss-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:gloss_ui/gloss_ui.dart';

void main() => runApp(
  const GlossApp(
    home: GlossScreen(
      topBar: GlossTopBar(
        title: Text('Books'),
        large: true,
      ),
      body: GlossWell(
        children: [
          GlossListTile(
            title: Text('Middlemarch'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/porcelain.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/presets/porcelain.dart), [`presets/grand_piano.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/presets/grand_piano.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/default.md): Skeuomorphic widgets for Flutter with glazed controls, recessed panels, accessible forms, navigation, and charts in coordinated light and dark themes.
- [Parlour](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/parlour.md): A front parlour: plum on cream, smaller corners and a deeper relief.
- [Toybox](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/toybox.md): A toy box: raspberry candy, the tallest and roundest keys, heavy words.
- [Instrument](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/instrument.md): A measuring instrument: steel blue on brushed metal, low keys and tight corners.
- [Tidepool](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/tidepool.md): A tide pool: clear blue candy with full corners on a pinstriped page.
- [Matte](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/matte.md): Unglazed clay: a dull warm brown on linen, a low relief and lighter words.
- [Grand piano](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/grand_piano.md): A concert grand: black lacquer and ivory keys, a narrow light on tight corners, brass, and red felt for what deletes.

Parlour, as an example:

```dart
import 'package:gloss_ui/gloss_ui.dart';

import 'presets/porcelain.dart' as preset;

GlossThemeData themeFor(
  Brightness brightness,
) => preset.parlourEdition(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Jade, Sapphire, Amethyst, Amber, Rose, Teal. Jade is Gloss’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/palettes.dart), to copy into the app. Grand piano keeps to its own colours.

Sapphire, as an example:

```dart
import 'package:gloss_ui/gloss_ui.dart';

import 'palettes.dart' as palettes;

GlossThemeData themeFor(
  Brightness brightness,
) => palettes.glossPalettes
    .firstWhere((p) => p.id == 'sapphire')
    .theme(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Gloss, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/gloss.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Gloss

- [GlossDialBead](https://pub.dev/documentation/gloss_ui/latest/gloss_parts/GlossDialBead-class.html): The pearl knob at the end of a field that opens a list.
- [GlossWell](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossWell-class.html): Rows in a hollow pressed into the porcelain.
