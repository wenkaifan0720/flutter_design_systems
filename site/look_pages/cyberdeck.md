Yellow is for the main action and what is chosen, and dark mode comes first. It suits an app that runs or watches something, such as servers, a fleet or a game.

## Build an app

`CyberdeckApp` takes the place of `MaterialApp`; for a router there is `CyberdeckApp.router`. To keep your `MaterialApp`, put a `CyberdeckHost` in its `builder:`.

`CyberdeckScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `CyberdeckScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `CyberdeckScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give panels side by side `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

`fill` is the yellow of the main button and of what is chosen, `line` the cyan of outlines and the focus:

```dart
CyberdeckApp(
  theme: CyberdeckThemeData.from(
    fill: const Color(0xFF00A86B),
    line: const Color(0xFF5B3FC4),
    brightness: Brightness.light,
  ),
  darkTheme: CyberdeckThemeData.from(
    fill: const Color(0xFF7CFFB2),
    line: const Color(0xFFB49BFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`colors.copyWith` changes any other colour.

## Change lines and corners

`CyberdeckThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `cutStyle` | The corners: cut off (`RawCornerStyle.bevel`), `notch`, `step`, `concave`, `round` or `continuous`. |
| `lineStyle` | The edges: `CyberdeckLineStyle.solid`, `dashed`, `doubled`, `brackets`, `rail` or `glow`. |
| `selection` | What is chosen: a block of colour (`CyberdeckSelection.invert`), `underline` or `bracket`. |
| `focusIndicator` | The focus: marks at the corners (`CyberdeckFocus.pips`), `outline`, `bracket` or `none`. |
| `shapeScheme` | How large the cuts and how thick the lines are. |
| `motion` | The animations. `CyberdeckMotion.off` turns them off. |

`typeface` on `CyberdeckThemeData.from` sets your own typeface. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CyberdeckButton(
  style: CyberdeckButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:cyberdeck_ui/cyberdeck_parts.dart`.

## On a computer, a tablet and a phone

On a computer buttons are 40 high and fields 36. On a phone and a tablet both are 44 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
CyberdeckApp(
  device: CyberdeckDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CyberdeckSurface` draws the box with its cut corners, and fades to new colours by itself. For what else moves, `theme.motion` has Cyberpunk's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = CyberdeckTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final down = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        return CyberdeckSurface(
          border: const CyberdeckCutBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          fill: off
              ? c.disabled
              : down
              ? c.focus
              : chosen
              ? c.fill
              : states.contains(WidgetState.hovered)
              ? c.raised
              : c.surface,
          edge: focused ? c.focus : c.edge,
          width: focused ? 2 : 1,
          foreground: off
              ? c.textFaint
              : down
              ? c.onFocus
              : chosen
              ? c.onFill
              : c.text,
          builder: (context, ink) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: ink),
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
- Small marks at the corners show the focus, for the keyboard only.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(cyberdeckLoadFonts)`.