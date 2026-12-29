# Civic

A Flutter design system for public services: one thing per page, large type, a heavy yellow focus, errors said in words, answers checked before they are sent.

Distinctive: for apps that want to stand out.

- Package: [`civic_ui`](https://pub.dev/packages/civic_ui)
- Source: [packages/civic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/civic_ui)
- A whole app in it, a team planner: [site/study/civic_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/civic_ui)

## Add the package

```sh
flutter pub add civic_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill civic-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(
    home: CivicScreen(
      topBar: CivicTopBar(
        title: Text('Books'),
      ),
      body: CivicListGroup(
        children: [
          CivicListRow(
            title: Text('Stoner'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/quayside.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/quayside.dart), [`presets/archive.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/archive.dart), [`presets/wayfinding.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/wayfinding.dart), [`presets/portal.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/portal.dart), [`presets/kiosk.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/presets/kiosk.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/default.md): A Flutter design system for public services: one thing per page, large type, a heavy yellow focus, errors said in words, answers checked before they are sent.
- [Quayside](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/quayside.md): A harbour town, led by its sea-green colours and soft shapes: rounded checks, round fields and buttons, a soft edge and lighter headings.
- [Archive](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/archive.md): A records office: serif headings, square corners throughout, 32-point checks and radios, hairline cards, a shallow edge and a thin link line.
- [Wayfinding](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/wayfinding.md): Airport signs: a yellow band with black words, square plates in black and yellow, solid tags, and the letters of road signs.
- [Portal](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/portal.md): An account portal for repeat visits: compact 40-point controls, small checks and radios, hairline cards and a light header.
- [Kiosk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/civic/kiosk.md): A touch screen in a public hall: big words, 56-point controls, 48-point checks and radios, heavy field edges and 48-point targets.

Quayside, as an example:

```dart
import 'package:civic_ui/civic_ui.dart';

import 'presets/quayside.dart' as preset;

CivicThemeData themeFor(
  Brightness brightness,
) => preset.quayside.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Wayfinding sets its words in Overpass: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/assets/fonts/Overpass.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/assets/fonts/Overpass-OFL.txt)).

## Palettes

Civic, Harbour, Indigo, Heather, Plum, Slate. Civic is Civic’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/code/palettes.dart), to copy into the app.

Harbour, as an example:

```dart
import 'package:civic_ui/civic_ui.dart';

import 'palettes.dart' as palettes;

CivicThemeData themeFor(
  Brightness brightness,
) => palettes.civicPreset(
  'harbour',
  brightness,
);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Civic, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/civic.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Civic

- [CivicConfirmationPanel](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicConfirmationPanel-class.html): The page that says it is done, with what the reader keeps.
- [CivicWell](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicWell-class.html): A field’s box, for a part of your own.
