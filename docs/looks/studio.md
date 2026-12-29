# Studio

Flutter controls for audio and media apps, with brushed studio panels, dimmable readouts, faders, transport keys, and coordinated light and dark themes.

Themed: for apps with a creative or fun theme.

- Package: [`studio_ui`](https://pub.dev/packages/studio_ui)
- Source: [packages/studio_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/studio_ui)
- A whole app in it, a team planner: [site/study/studio_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/studio_ui)

## Add the package

```sh
flutter pub add studio_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill studio-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    home: StudioScreen(
      topBar: StudioAppBar(
        title: Text('Episodes'),
      ),
      body: StudioListGroup(
        children: [
          StudioListTile(
            title: Text('Room tone'),
          ),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/code/presets/presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/default.md): Flutter controls for audio and media apps, with brushed studio panels, dimmable readouts, faders, transport keys, and coordinated light and dark themes.
- [Broadcast desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/broadcast-desk.md): Anodised metal, a vacuum-fluorescent display, small encoders, mechanical keys with engraved legends, square lamps, compact with small choice keys; its own colours are slate metal under an amber light.
- [Valve amp](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/valve-amp.md): Powder coat between walnut cheeks, big chicken-head knobs, large toggles, a jewel pilot lamp; its own colours are cream metal under a warm red light.
- [Synth](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/synth.md): Matte plastic, LED segment figures, small knurled knobs, big rubber pads with legends lit from behind, bar lamps; its own colours are dark plastic under a red light.
- [Lab bench](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/lab-bench.md): Bead-blasted metal, a grey-green LCD, skirted knobs with a scale, membrane keys, ring lamps, comfortable with large choice keys; its own colours are beige metal under a green light.
- [Hi-fi](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/hi-fi.md): Brushed metal between teak cheeks, a vacuum-fluorescent display, a big fluted volume knob, slim toggles, small keys with engraved legends; its own colours are the silver under a cyan light.
- [Field recorder](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/studio/field-recorder.md): Anodised metal, an OLED panel, small smooth knobs, rubber pads with backlit legends, small choice keys; its own colours are black metal under a violet light.

Broadcast desk, as an example:

```dart
import 'package:studio_ui/studio_ui.dart';

import 'presets/presets.dart' as preset;

StudioThemeData themeFor(
  Brightness brightness,
) => preset.presetTheme(
  preset.broadcastDesk,
  brightness,
);

void main() => runApp(
  StudioApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Anodised, Cobalt, Teal, Moss, Violet, Graphite. Anodised is Studio’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/code/palettes.dart), to copy into the app.

Cobalt, as an example:

```dart
import 'package:studio_ui/studio_ui.dart';

import 'palettes.dart' as palettes;

StudioThemeData themeFor(
  Brightness brightness,
) => palettes.cobalt(brightness);

void main() => runApp(
  StudioApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Studio, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/studio.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Studio

- [StudioKnob](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioKnob-class.html): A knurled knob for a level, with ticks round it.
- [StudioTransportKey](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioTransportKey-class.html): A large round key to play, pause or record.
- [StudioDisplay](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioDisplay-class.html): A pane of glass set into the metal, to read content on.
- [StudioControlLamp](https://pub.dev/documentation/studio_ui/latest/studio_parts/StudioControlLamp-class.html): A small lamp that says whether something is on.
