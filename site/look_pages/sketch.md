What matters is drawn twice or hatched, not filled. It suits an app that should feel personal or unfinished on purpose, such as notes, a recipe book or an early version to show people.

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