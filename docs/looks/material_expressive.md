# Material 3 Expressive

Unofficial Material 3 Expressive for Flutter, ported from Compose: shapes that morph on springs, a 35-shape library, tonal colour and motion that overshoots.

General: for apps that follow an established design language.

An independent Flutter implementation of Google's Material 3 Expressive, not affiliated with or endorsed by Google.

- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui)
- Source: [packages/material_expressive_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/material_expressive_ui)
- A whole app in it, a team planner: [site/study/material_expressive_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/material_expressive_ui)

## Add the package

```sh
flutter pub add material_expressive_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill material-expressive-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(
    title: 'Books',
    home: ExpressiveScaffold(
      topBar: ExpressiveAppBar(
        title: Text('Books'),
      ),
      body: ExpressiveListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/expressive_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/code/presets/expressive_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/default.md): Unofficial Material 3 Expressive for Flutter, ported from Compose: shapes that morph on springs, a 35-shape library, tonal colour and motion that overshoots.
- [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/ledger.md): A quiet working tool: small corners, hairline outlines on cards and list rows, closer rows, calm standard motion and semibold titles.
- [Playground](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/playground.md): Louder than the default: the largest corners, looser rows, Jost throughout, a sunny button and clover avatars.
- [Reader](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/reader.md): For long reading: corners a step smaller than the default's, calm standard motion, light headings and roomy body lines.
- [Monochrome](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/monochrome.md): Ink on paper, its identity in its colours (greys only): square small corners, a Jost display, chosen parts filled in ink.
- [Vivid](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/vivid.md): Colour first (full orange): rounder corners, heavy tight headings, a cookie button and avatars.

Ledger, as an example:

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'presets/expressive_presets.dart'
    as preset;

ExpressiveThemeData themeFor(
  Brightness brightness,
) => preset.ledgerStyle(
  preset.ledgerColors(brightness),
);

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Baseline, Slate, Bloom, Grove, Ember, Tide. Baseline is Material 3 Expressive’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/code/palettes.dart), to copy into the app.

Slate, as an example:

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palettes.dart' as palettes;

ExpressiveThemeData themeFor(
  Brightness brightness,
) => palettes.expressivePalettes
    .firstWhere((p) => p.id == 'slate')
    .theme(brightness);

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Material 3 Expressive, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/material_expressive.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Material 3 Expressive

- [ExpressiveMaterialShapeBorder](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMaterialShapeBorder-class.html): One of Material’s shapes as a border, to clip a picture with.
- [ExpressiveShapes](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveShapes-class.html): The corners of a theme, from none to full.
