# Hologram

A design system for Flutter drawn as light in a dark room: glowing panes with bright edges, fine scan lines and sharp text, all in one colour. Each pane is brightest at its lower edge. It suits an app with a scene of its own, such as science fiction, the night sky or a game.

Themed: for apps with a creative or fun theme.

- Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui)
- Source: [packages/hologram_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/hologram_ui)
- A whole app in it, a team planner: [site/study/hologram_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/hologram_ui)

## Add the package

```sh
flutter pub add hologram_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill hologram-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:hologram_ui/hologram_ui.dart';

void main() => runApp(
  const HologramApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const HologramAppBar(
            title: Text('Books'),
          ),
          const HologramListRow(
            title: Text('Middlemarch'),
          ),
          HologramButton.primary(
            onPressed: () =>
                showHologramToast(
                  context,
                  const Text('Added'),
                ),
            child: const Text('Add a book'),
          ),
        ],
      );
}
```

## Build an app

`HologramApp` takes the place of `MaterialApp`; for a router there is `HologramApp.router`. To keep your `MaterialApp`, put a `HologramHost` in its `builder:`.

`HologramScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `HologramScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

There is no component for a whole page: put a `HologramAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

## Change the colour

Everything is cyan. `hue` (0 to 360) and `chroma`, which says how strong the colour is, make another palette. Text can be read in all of them:

```dart
HologramApp(
  theme: HologramThemeData.light(
    hue: 150,
    chroma: 0.12,
  ),
  darkTheme: HologramThemeData.dark(
    hue: 150,
    chroma: 0.12,
  ),
  home: const HomePage(),
)
```

## Change the light

`HologramEffects.fullProjection` turns everything up and `HologramEffects.plain` leaves flat panes with a bright edge:

```dart
HologramApp(
  effects: HologramEffects.fullProjection,
  home: const HomePage(),
)
```

Each value can also be set by itself, where 1 is as designed:

| Value | What it changes |
| --- | --- |
| `raster`, `pitch` | How strong the scan lines are, and how far apart. |
| `bloom` | How far the light spreads. |
| `rise` | How much light rises from the lower edge. |
| `instability` | How much the light flickers, such as on an error. |
| `depth` | How much the light under a raised pane moves with the page. |
| `fill` | How much of a pane shows. At 0 only its outline is left. |
| `outline` | How much of the outline shows. At 0 only the corners are left. |

`asStyle()` makes a `style` of them, for one component or, in the theme, for all of its kind:

```dart
HologramButton(
  style: HologramEffects.plain.asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

`HologramDensity.compact` as the theme's `density` makes controls lower.

## On a computer, a tablet and a phone

There is no setting for the device: controls are 40 high everywhere, which suits a mouse and a finger.

## On the web

The light is a shader, and `HologramApp` prepares it before the first frame. For a build with WebAssembly in Safari too, allow it in `web/flutter_bootstrap.js`:

```js
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: false,
      unknown: false,
    },
  },
});
```

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HologramSurface` draws the light, and answers by itself to the states you pass on. For what else moves, `theme.motion` has Hologram's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      selected: chosen,
      semanticSelected: chosen,
      builder: (context, states, _) => HologramSurface(
        kind: HologramSurfaceKind.control,
        states: states,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.textTheme.heading.copyWith(
              color: onPressed == null ? c.inkFaint : c.ink,
            ),
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `HologramLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<HologramLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The focused control shines brighter.
- Reduce Motion stops all movement.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(hologramLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/hologram_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/presets/hologram_presets.dart), [`presets/head_up_display.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/presets/head_up_display.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/default.md)
- [Full projection](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/full_projection.md): All effects turned up: strong scan lines, light under every panel, split edges and more depth.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/plain.md): Only bright edges on faint panels, without scan lines or flicker.
- [Head-up display](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hologram/head_up.md): Like the display in a pilot’s windscreen: one thin green line, square corners and nothing filled.

Full projection, as an example:

```dart
import 'package:hologram_ui/hologram_ui.dart';

HologramThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? HologramThemeData.dark(
        effects:
            HologramEffects.fullProjection,
      )
    : HologramThemeData.light(
        effects:
            HologramEffects.fullProjection,
      );

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Head-up display sets everything in B612: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/assets/fonts/B612.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/assets/fonts/B612-OFL.txt)).

## Palettes

Cyan, Jade, Violet, Rose, Amber, Ice. Cyan is Hologram’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/code/palettes.dart), to copy into the app.

Jade, as an example:

```dart
import 'package:hologram_ui/hologram_ui.dart';

import 'palettes.dart' as palettes;

HologramThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? HologramThemeData.dark(
        colors: palettes
            .hologramPaletteColors(
              'jade',
              brightness,
            ),
      )
    : HologramThemeData.light(
        colors: palettes
            .hologramPaletteColors(
              'jade',
              brightness,
            ),
      );

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Hologram, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/hologram.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Hologram

- [HologramSurface](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSurface-class.html): A surface of light behind `child`, as all components of Hologram use it.
- [HologramLight](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramLight-class.html): How a surface is lit at one moment, which Hologram's shader draws.
