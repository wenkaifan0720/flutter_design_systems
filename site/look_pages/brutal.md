One block of flat colour marks the most important thing on a page, and a button sinks into its shadow when it is pressed. It suits an app that wants to be loud, such as events, music or a shop.

## Build an app

`BrutalApp` takes the place of `MaterialApp`; for a router there is `BrutalApp.router`. To keep your `MaterialApp`, put a `BrutalHost` in its `builder:`.

`BrutalAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a list at the side from 1024. With `BrutalAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `BrutalScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself. On a block of colour give text `theme.colors.onBlock`, which can be read on it in light and dark mode.

## Change the colours

The main button is orange and the block of colour lime green. `signal` changes the button and `lead` the block; `blue`, `pink` and `violet` are for more blocks:

```dart
BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change lines and shadows

`BrutalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `borderWidth`, `borderColor` | The lines: 2 wide and in the colour of the text at first; 0 draws none. |
| `borderLine` | `BrutalBorderLine.single` or `double`. |
| `shadow` | The hard shadow, with `BrutalShadow`: how far it falls and its colour. |
| `press` | What a button does: `BrutalPress.sink`, `lift` or `none`. |
| `focusStyle` | How the focus shows: a bar in the control, an outline around it or nothing. |
| `shape` | How round the corners are. They are square at first. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `BrutalMotion.off` turns them off. |

`density` on `BrutalApp` makes controls lower: `BrutalDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
BrutalButton(
  style: BrutalButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:brutal_ui/brutal_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high. On a phone and a tablet they are 48 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
BrutalApp(
  device: BrutalDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `BrutalDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedBrutalSurface` draws the box with its line and its hard shadow, and moves towards the shadow when it is pressed. For what else moves, `theme.motion` has Brutalism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = BrutalTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        const none = Color(0x00000000);
        final ink = off
            ? c.disabled
            : chosen
            ? c.onSignal
            : c.foreground;
        return AnimatedBrutalSurface(
          decoration: BrutalSurfaceDecoration(
            fill: chosen && !off ? c.signal : c.surface,
            border: off ? c.disabled : theme.ruleColor,
            foreground: ink,
            shadow: off ? none : theme.shadowColor,
            travel: states.contains(WidgetState.pressed)
                ? 1
                : states.contains(WidgetState.hovered)
                ? .5
                : 0,
            focus: states.contains(WidgetState.focused)
                ? theme.focusColor
                : none,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(color: ink),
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
- To say one text in other words and keep all others in the user's language, extend `BrutalLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<BrutalLocalizations>` in `localizationsDelegates`.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- A bar inside the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(brutalLoadFonts)`.