# One UI

Flutter controls for one hand: a page rests with its name in an empty upper third, white groups on pale grey stand below, and round buttons float over them.

General: for apps that follow an established design language.

An independent Flutter design system after One UI 9, not affiliated with or endorsed by Samsung.

- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui)
- Source: [packages/one_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/one_design_ui)
- A whole app in it, a team planner: [site/study/one_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/one_design_ui)

## Add the package

```sh
flutter pub add one_design_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill one-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:one_design_ui/one_design_ui.dart';

const tasks = [
  'Water the plants',
  'Call the printer',
];

void main() => runApp(
  OneApp(
    title: 'Hello',
    home: OneScreen(
      appBar: const OneSliverAppBar(
        title: Text('Today'),
      ),
      slivers: [
        OneSliverListGroup(
          itemCount: tasks.length,
          itemBuilder: (context, index) =>
              OneListTile(
                title: Text(tasks[index]),
              ),
        ),
      ],
    ),
  ),
);
```

## Style presets

Default is the package’s own.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/one_ui/default.md): Flutter controls for one hand: a page rests with its name in an empty upper third, white groups on pale grey stand below, and round buttons float over them.
- [Compact](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/one_ui/compact.md): Smaller corners, titles without the room over them, and a bar that stays in its place.

Compact, as an example:

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      feel: const OneFeel(
        corners: 0.6,
        headroom: 0,
      ),
      bar: OneBarPlace.fixed,
    ),
    darkTheme: OneThemeData.dark(
      feel: const OneFeel(
        corners: 0.6,
        headroom: 0,
      ),
      bar: OneBarPlace.fixed,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Blue, Meadow, Clay, Plum, Rose, Slate. Blue is One UI’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui/code/palettes.dart), to copy into the app.

Meadow, as an example:

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      colors: OneColors.from(
        const Color(0xFF3F8F5B),
        page: true,
      ),
    ),
    darkTheme: OneThemeData.dark(
      colors: OneColors.from(
        const Color(0xFF3F8F5B),
        brightness: Brightness.dark,
        page: true,
      ),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in One UI, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/one_ui.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
