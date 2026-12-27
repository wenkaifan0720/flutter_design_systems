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

Default, Daily strip, Saturday adventure, Studio press, Manga screentone, Noir pulp. Default is the package’s own. The others are Dart recipes to copy into the app: [`presets/daily_strip.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/daily_strip.dart), [`presets/saturday_adventure.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/saturday_adventure.dart), [`presets/studio_press.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/studio_press.dart), [`presets/manga_screentone.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/manga_screentone.dart), [`presets/noir_pulp.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/code/presets/noir_pulp.dart).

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

- [ComicStamp](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicStamp-class.html)
- [ComicChapterPanel](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicChapterPanel-class.html)
