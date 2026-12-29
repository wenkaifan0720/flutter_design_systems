# Comic

A Flutter design system drawn as a printed comic page: inked panels, speech balloons and Ben-Day dots in flat inks, every change of state a quick cut or pop.

Themed: for apps with a creative or fun theme.

- Package: [`comic_ui`](https://pub.dev/packages/comic_ui)
- Source: [packages/comic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/comic_ui)
- A whole app in it, a team planner: [site/study/comic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/comic_ui)

## Add the package

```sh
flutter pub add comic_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill comic-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(
    home: ComicScaffold(
      topBar: ComicAppBar(
        title: Text('Books'),
      ),
      body: ComicListSection(
        children: [
          ComicListTile(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/daily_strip.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/daily_strip.dart), [`presets/saturday_adventure.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/saturday_adventure.dart), [`presets/studio_press.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/studio_press.dart), [`presets/manga_screentone.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/manga_screentone.dart), [`presets/noir_pulp.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/noir_pulp.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/default.md): A Flutter design system drawn as a printed comic page: inked panels, speech balloons and Ben-Day dots in flat inks, every change of state a quick cut or pop.
- [Daily strip](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/daily_strip.md): A fine nib, line shading, a shallow print and a ring for focus, compact and small-cornered.
- [Saturday adventure](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/saturday_adventure.md): A fat marker, flat colour, a deep print straight down, rounder corners, jagged balloons and hand-lettered titles.
- [Studio press](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/studio_press.md): Stipple, a light pen, the main button's colour printed a touch off register, cloud balloons and roomy rows.
- [Manga screentone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/manga_screentone.md): Black ink on white paper (its colours are its identity), fine dots, a brush line, square panels and oval balloons.
- [Noir pulp](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/comic/noir_pulp.md): Crosshatch, a heavy brush and a print thrown toward the start, off register, on aged paper.

Daily strip, as an example:

```dart
import 'package:comic_ui/comic_ui.dart';

import 'presets/daily_strip.dart' as preset;

ComicThemeData themeFor(
  Brightness brightness,
) => preset.dailyStrip.theme(brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Offset, Reprint, Newsstand, Pulp, Sunday, Cosmic. Offset is Comic’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/palettes.dart), to copy into the app.

Reprint, as an example:

```dart
import 'package:comic_ui/comic_ui.dart';

import 'palettes.dart' as palettes;

ComicThemeData themeFor(
  Brightness brightness,
) => palettes.printRunTheme(
  'reprint',
  brightness,
);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Comic, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/comic.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Comic

- [ComicStamp](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicStamp-class.html): A rubber stamp with a word or two, for a status such as Paid.
- [ComicChapterPanel](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicChapterPanel-class.html): A band of art with a caption and a heading, and its rows under it.
