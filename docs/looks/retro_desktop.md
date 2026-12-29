# Retro Desktop

Retro Desktop for Flutter: the pixel-era desktop of square windows, one-pixel bevels and striped title bars, in two appearances, in light and dark mode, in your colours.

Themed: for apps with a creative or fun theme.

- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui)
- Source: [packages/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/retro_desktop_ui)
- A whole app in it, a team planner: [site/study/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/retro_desktop_ui)

## Add the package

```sh
flutter pub add retro_desktop_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill retro-desktop-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    home: RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(
        title: Text('Books'),
      ),
      body: RetroDesktopListTile(
        title: Text('Stoner'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/presets/presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/default.md): Retro Desktop for Flutter: the pixel-era desktop of square windows, one-pixel bevels and striped title bars, in two appearances, in light and dark mode, in your colours.
- [Teal desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/teal-desk.md): The chiselled appearance on a teal dither: the title in a band at the start with buttons at the end, arrows at both ends of a scroll bar, the compact density and the PC's 13-point checks and radios.
- [Graphite](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/graphite.md): Greys with no hue anywhere, built fine: a hairline bevel, sharper buttons under heavier rings, 14-point checks and radios, the compact density, capsule tags, a wide focus ring, a pencil hatch on the desk, dithered title bars and the scroll arrows together at the end.
- [One-bit](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/one-bit.md): Its colours are the point: black and white only, every edge in ink. Its style: square corners on a checkered desk, solid title bars, heavy rings, 12-point checks and radios and a dotted focus rectangle inside the part. An app with a pixel typeface of its own puts it in RetroDesktopTypeface.chrome.
- [Workstation](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/workstation.md): A Unix workstation of the nineties: warm clay plates with a hard two-pixel bevel that sinks when pressed, wells of darker clay, an orange frame and an orange title bar on the window in use, teal keys, a woven teal desk, square corners and a bold sans in place of the pixel face.
- [Paper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/paper.md): Rounder corners, a deeper soft bevel, a plain title bar, one reading typeface for every word and figure, the comfortable density, 20-point checks and radios and controls at least 40 high, on a woven desk; its own colours are warm paper and a terracotta accent.

Teal desk, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'presets/presets.dart' as preset;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => preset.presetTheme(
  preset.tealDesk,
  brightness,
);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Workstation, after [CDE](https://sourceforge.net/projects/cdesktopenv/) (LGPL-2.0)

## Palettes

Classic, Lagoon, Berry, Marmalade, Slate, Lime. Classic is Retro Desktop’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/palettes.dart), to copy into the app.

Lagoon, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart' as palettes;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => palettes.lagoon.theme(brightness);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Retro Desktop, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/retro_desktop.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `reorderable-list`, `board`, `animated-rows`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Retro Desktop

- [RetroDesktopWindow](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopWindow-class.html): A window with a title bar: every section of a page is one.
- [RetroDesktopDesktop](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDesktop-class.html): The desktop behind the windows; it says which one is in use.
