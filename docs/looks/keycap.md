# Keycap

Flutter widgets that look and press like the keys of a mechanical keyboard, in light and dark mode, with ready-made colour sets or your own colours.

Themed: for apps with a creative or fun theme.

- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui)
- Source: [packages/keycap_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/keycap_ui)
- A whole app in it, a team planner: [site/study/keycap_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/keycap_ui)

## Add the package

```sh
flutter pub add keycap_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill keycap-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:keycap_ui/keycap_ui.dart';

void main() => runApp(
  const KeycapApp(
    home: KeycapScreen(
      topBar: KeycapAppBar(
        title: Text('Books'),
      ),
      body: KeycapListGroup(
        children: [
          KeycapListTile(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/keycap_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/code/presets/keycap_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/default.md): Flutter widgets that look and press like the keys of a mechanical keyboard, in light and dark mode, with ready-made colour sets or your own colours.
- [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/studio.md): A quiet desk: a graphite key among warm-white caps on a stone case, wide low caps, no backlight.
- [Arcade](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/arcade.md): A gaming board, dark in light mode too: a magenta key and a magenta light through the legends.
- [Retro](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/retro.md): An early computer's board: beige keys in a putty case, tall round-topped caps, words at the top.
- [Low profile](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/low_profile.md): A laptop's flat keys in a silver case, a green key and, in dark mode, every legend lit through in white.
- [Typewriter](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/typewriter.md): Round keys and bars of cream enamel in nickel rings on a sand case, a red key.

Studio, as an example:

```dart
import 'package:keycap_ui/keycap_ui.dart';

import 'presets/keycap_presets.dart'
    as preset;

KeycapThemeData themeFor(
  Brightness brightness,
) => preset.studioStyle(
  preset.studioPalette(brightness),
  brightness,
);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Classic, Retro, Sage, Rose, Lilac, Ocean. Classic is Keycap’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/code/palettes.dart), to copy into the app.

Retro, as an example:

```dart
import 'package:keycap_ui/keycap_ui.dart';

import 'palettes.dart' as palettes;

KeycapThemeData themeFor(
  Brightness brightness,
) => palettes.keycapColourways
    .firstWhere((p) => p.id == 'retro')
    .theme(brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Keycap, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/keycap.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Keycap

- [KeycapCap](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapCap-class.html): A sculpted keycap with its legend.
- [KeycapValueCap](https://pub.dev/documentation/keycap_ui/latest/keycap_parts/KeycapValueCap-class.html): The small cap at a row’s end that shows the value the row holds.
