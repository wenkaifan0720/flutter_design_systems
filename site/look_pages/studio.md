Controls are on the metal, what people read is behind glass, and one lamp colour says what is live. It suits an app for sound or film, such as a recorder, a mixer or a player.

## Build an app

`StudioApp` takes the place of `MaterialApp`; for a router there is `StudioApp.router`. To keep your `MaterialApp`, put a `StudioHost` in its `builder:`.

`StudioAppShell` is the frame of an app. It shows the main pages in a row of buttons at the bottom of a phone, in a rail from 600 logical pixels wide and in a panel at the side from 1024. With `StudioAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `StudioScreen`: a top bar, the content, at most 1200 wide, and a `footer` for the button of a form. Its body scrolls by itself; give a form `maxWidth: 760`.

In a `StudioForm`, `StudioForm.submit(context)` checks every `StudioTextFormField`, shows each error under its field and moves the focus to the first.

## Change the colours

The lamps are amber, and the metal is silver in light mode and dark grey in dark mode. `indicator` changes the lamps and `finish` the metal:

```dart
StudioApp(
  theme: StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
    brightness: Brightness.light,
  ),
  darkTheme: StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`StudioThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `textureStrength` | How brushed the metal is: 0 smooth, 1 as designed. |
| `shapeScheme` | How round the corners are. |
| `typeface` | Your own typeface. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are. |
| `glyphs` | Your own icons. |
| `motion` | How fast and how far things move. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every checkbox.
StudioThemeData.light().copyWith(
  checkboxStyle: StudioStyle.from(
    fixedSize: const Size.square(28),
  ),
)

// One knob.
StudioKnob(
  value: gain,
  onChanged: setGain,
  semanticLabel: 'Gain',
  style: StudioStyle.from(
    fixedSize: const Size.square(64),
  ),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:studio_ui/studio_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls and rows are 36 high. On a phone and a tablet they are 44 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
StudioApp(
  device: StudioDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `StudioDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedStudioSurface` draws a key, raised or lit, and goes down and comes up by itself. For what else moves, `theme.motion` has Studio's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = context.studioTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final key = chosen ? c.litKeyDecoration : c.keyDecoration;
        return AnimatedStudioSurface(
          decoration: key.copyWith(
            travel: chosen || states.contains(WidgetState.pressed) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? c.focusRing : null,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(
                color: states.contains(WidgetState.disabled)
                    ? c.disabled
                    : key.foreground,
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
- To say one text in other words and keep all others in the user's language, extend `DefaultStudioLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<StudioLocalizations>` in `localizationsDelegates`.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- The focused control's own light, or its edge, lights up.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(studioLoadFonts)`.