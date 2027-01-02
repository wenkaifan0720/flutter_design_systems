# Sketch

A hand-drawn design system for Flutter: every line, circle and icon in pencil on calm paper, with hand lettering for titles and buttons. What matters is drawn twice or hatched, not filled. It suits an app that should feel personal or unfinished on purpose, such as notes, a recipe book or an early version to show people.

Themed: for apps with a creative or fun theme.

- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui)
- Source: [packages/sketch_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/sketch_ui)
- A whole app in it, a team planner: [site/study/sketch_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/sketch_ui)

## Add the package

```sh
flutter pub add sketch_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill sketch-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      SketchScreen(
        topBar: const SketchAppBar(
          title: Text('Books'),
        ),
        body: const SketchListTile(
          title: Text('Middlemarch'),
        ),
        footer: SketchButton.primary(
          onPressed: () => showSketchToast(
            context,
            'Added',
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`SketchApp` takes the place of `MaterialApp`; for a router there is `SketchApp.router`. To keep your `MaterialApp`, put a `SketchHost` in its `builder:`.

`SketchScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `SketchScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `SketchScreen`: a top bar, the content and a `footer` for the button of a form. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

The paper is warm, the pencil dark grey and the accent blue. For an accent of your own make a theme for light and one for dark mode:

```dart
SketchApp(
  theme: SketchThemeData.from(
    accent: const Color(0xFF0F766E),
    brightness: Brightness.light,
  ),
  darkTheme: SketchThemeData.from(
    accent: const Color(0xFF6FD1C4),
    onAccent: const Color(0xFF07211E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the drawing

`SketchThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `pen` | What the lines are drawn with. |
| `paper` | The page: `SketchPaper.plain`, `ruled(gap:, margin:)`, `grid(gap:)`, `dots(gap:)` or `image(picture)`. |
| `effects` | The decoration. Its `hatch` changes the hatching: the pattern, the space between the lines, their thickness and their angle. |
| `shadow` | A drawn shadow under cards and dialogs. There is none at first. |
| `shapes` | How round the corners are. They are square at first. |
| `metrics` | The sizes of buttons, fields, checkboxes and switches. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are. |

`typeface` and `handTypeface` on `SketchThemeData.from` set your own typefaces. A component's `style` changes only that component. In the theme, a style changes all components of its kind.

To change more, copy a component's source into your app. What it is drawn with is in `package:sketch_ui/sketch_parts.dart`.

## Icons

A component that shows an icon takes its `IconData` and draws it in pencil. `SketchIcons` has about a hundred. Icons from another package, such as lucide_icons_flutter, work too and are drawn as they are.

## On a computer, a tablet and a phone

On a computer buttons are 36 high and fields 40. On a phone and a tablet buttons are 44 high and fields 48. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
SketchApp(
  device: SketchDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `SketchDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `SketchFrame` draws the box in pencil and changes by itself, and `SketchScribble` draws a zigzag line under the text that has the keyboard focus. For what else moves, `theme.motion` has Sketch's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = context.sketchTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        return SketchFrame(
          seed: seat.hashCode,
          decoration: SketchDecoration(
            fill: c.surface,
            edge: off
                ? c.disabledLine
                : chosen
                ? c.accent
                : c.pencil,
            emphasis: chosen ? 1 : 0,
            overlay: states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null,
            radii: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SketchScribble(
              shown: states.contains(WidgetState.focused),
              child: Text(
                seat,
                style: theme.textTheme.label.copyWith(
                  color: off ? c.disabledText : c.text,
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

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A focused control is drawn differently instead of having a ring.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(sketchLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/sketch_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/code/presets/sketch_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/default.md)
- [Marker](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/marker.md): Like a felt marker on white paper: broad lines that you can see through, flat fills, round corners and large controls.
- [Draftsman](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/draftsman.md): Like a technical drawing: thin steady lines on squared paper, square corners, crossed lines for shade and compact controls.
- [Print hand](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/print_hand.md): Neat printed letters in ballpoint on dotted paper, with round corners and dotted fills.
- [Notebook](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/notebook.md): Like a school notebook: lined paper with a margin, ballpoint, and cards with a hatched shadow.
- [Blueprint](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/blueprint.md): Like a building plan: on white in light mode and on blue in dark mode, with a grid and lines that run past the corners.
- [Charcoal](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/charcoal.md): Charcoal on tinted paper, or white chalk on black in dark mode, with soft broad lines.
- [Screen print](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/sketch/screen_print.md): Like a poster in three colours: blue lines and text, yellow buttons, mint tags, and a solid shadow slightly out of place.

Marker, as an example:

```dart
import 'package:sketch_ui/sketch_ui.dart';

import 'presets/sketch_presets.dart'
    as preset;

SketchThemeData themeFor(
  Brightness brightness,
) => preset.markerStyle(
  preset.markerPalette(brightness),
);

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Screen print, based on [PlopUI](https://plopui.com) (MIT)

## Palettes

Blue, Graphite, Indigo ink, Sepia, Forest, Plum. Blue is Sketch’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/code/palettes.dart), to copy into the app. Screen print has palettes of its own instead, in the same file as the style.

Graphite, as an example:

```dart
import 'package:sketch_ui/sketch_ui.dart';

import 'palettes.dart' as palettes;

SketchThemeData themeFor(
  Brightness brightness,
) => (brightness == Brightness.dark
    ? palettes.graphite.nightTheme
    : palettes.graphite.dayTheme);

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Sketch, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/sketch.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Sketch

- [SketchDecoration](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchDecoration-class.html): How a surface in Sketch looks: its colour, outline, corners, hatching and shadow.
- [SketchFrame](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchFrame-class.html): Draws a `SketchDecoration` behind `child`, and animates when it changes.
