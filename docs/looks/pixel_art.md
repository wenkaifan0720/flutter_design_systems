# Pixel

A pixel art design system for Flutter: every line, corner, letter and icon on one coarse grid, with hard edges and no blur on any screen. Things move in steps, and nothing is round or faded. It suits a game, or an app that should look like one, such as a timer or a pet to care for.

Themed: for apps with a creative or fun theme.

- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui)
- Source: [packages/pixel_art_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/pixel_art_ui)
- A whole app in it, a team planner: [site/study/pixel_art_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/pixel_art_ui)

## Add the package

```sh
flutter pub add pixel_art_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill pixel-art-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  const PixelApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const PixelAppBar(
            title: Text('Books'),
          ),
          const PixelListTile(
            title: Text('Middlemarch'),
          ),
          PixelButton.primary(
            onPressed: () => showPixelToast(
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

`PixelApp` takes the place of `MaterialApp`; for a router there is `PixelApp.router`. To keep your `MaterialApp`, put a `PixelHost` in its `builder:`.

`PixelScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column of rows from 1024. With `PixelScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

There is no component for a whole page: put a `PixelAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form. Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the size of a pixel

One pixel of the drawing is 2 wide. Lines, corners, icons, letters and gaps all follow `pixelSize`: 1.5 is finer, 3 is coarse and 4 is for the title screen of a game. At 3 a phone has room for about 20 letters in a line.

```dart
PixelThemeData(
  pixelSize: 3,
  relief: const PixelRelief(
    band: 3,
    light: false,
  ),
  density: const PixelDensity(
    horizontal: 1,
    vertical: 1,
  ),
)
```

`relief` changes the edge under a button and the shading and shadow of a window, and `density` adds pixels around a label.

## Change the colours

```dart
PixelApp(
  theme: PixelThemeData.from(
    brightness: Brightness.light,
    fill: const Color(0xFF2E9A4A),
  ),
  darkTheme: PixelThemeData.from(
    brightness: Brightness.dark,
    fill: const Color(0xFF7CFFB2),
  ),
  home: const HomePage(),
)
```

## Change the drawing

`PixelEffects.full`, `quiet` and `plain` go from the most shading to none. `asStyle()` makes a `style` of one of them, for one component or, in the theme, for all of its kind:

```dart
PixelButton(
  style: PixelEffects.plain.asStyle(),
  onPressed: start,
  child: const Text('Start'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:pixel_art_ui/pixel_art_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: controls are 40 high everywhere, which suits a mouse and a finger, and other sizes would leave the grid of pixels. `pixelSize` makes everything larger or smaller together.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PixelPaint` paints on the grid of pixels, a whole key with `canvas.key`, and `PixelFocusMark` draws the corners of the keyboard focus. What else moves does so in steps: `theme.motion.frames(4)` is how long four of them take.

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
    final theme = PixelTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final ramp = chosen ? c.fill : c.key;
        final state = off
            ? PixelKeyState.disabled
            : states.contains(WidgetState.pressed)
            ? PixelKeyState.pressed
            : states.contains(WidgetState.hovered)
            ? PixelKeyState.hover
            : PixelKeyState.rest;
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            painter: (canvas) => canvas.key(
              ramp,
              colors: c,
              effects: theme.relief,
              state: state,
            ),
            child: Padding(
              padding: EdgeInsets.all(PixelGrid.of(context).art(8)),
              child: PixelText(
                seat,
                style: theme.textTheme.label.copyWith(
                  color: off ? c.textFaint : ramp.onFace,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Other scripts

The pixel typefaces have Latin, Greek, Cyrillic, Vietnamese, Hebrew, Arabic and Thai letters. Chinese, Japanese, Korean and others take the typefaces of the device, which are smooth. To use a pixel typeface of your own for them, add it to the app's `pubspec.yaml` and name it here:

```dart
final text = PixelTextTheme.standard().apply(
  fontFamilyFallback: const ['My Pixel CJK'],
);

PixelApp(
  theme: PixelThemeData.light().copyWith(
    textTheme: text,
  ),
  darkTheme: PixelThemeData.dark().copyWith(
    textTheme: text,
  ),
  home: const HomePage(),
)
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `PixelLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<PixelLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A frame of pixels around the control shows the focus.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(pixelLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/pixel_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/code/presets/pixel_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/default.md)
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/quiet.md): Buttons keep their shading. Windows are flat, without light or shadow.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/plain.md): Flat shapes and outlines, without shading or light.
- [Chunky](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/chunky.md): Larger pixels: lines, letters, icons and gaps are 1.5 times as large.
- [Handheld](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/handheld.md): The four greens of an old handheld console, with flat windows.
- [One ink](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/pixel_art/one_ink.md): Like a receipt: one colour on plain paper. What is selected is filled, and everything else is an outline.

Quiet, as an example:

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? PixelThemeData.dark(
        effects: PixelEffects.quiet,
      )
    : PixelThemeData.light(
        effects: PixelEffects.quiet,
      );

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- One ink, based on [dotgrain](https://dotgrain.space) (MIT)

## Palettes

Twilight, Meadow, Ember, Dusk, Lagoon, Slate. Twilight is Pixel’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/code/palettes.dart), to copy into the app. One ink has palettes of its own instead, in the same file as the style.

Meadow, as an example:

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'palettes.dart' as palettes;

PixelThemeData themeFor(
  Brightness brightness,
) => palettes.pixelPalettes
    .firstWhere((p) => p.id == 'meadow')
    .theme(brightness);

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Pixel, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/pixel_art.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
