The main button is orange, and lamps show what is on. It suits an app that controls or measures something, such as heating, a timer or a home.

## Build an app

`ApplianceApp` takes the place of `MaterialApp`; for a router there is `ApplianceApp.router`. To keep your `MaterialApp`, put an `ApplianceHost` in its `builder:`.

`ApplianceScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a panel at the side from 1024. With `ApplianceScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is an `ApplianceScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself; give a form `maxWidth: 760`.

In an `ApplianceForm`, `ApplianceForm.submit(context)` checks every `ApplianceTextFormField`, shows each error under its field and moves the focus to the first.

Buttons don't change under the mouse, as real ones don't. Only the cursor shows what can be pressed.

## Change the colours

The plastic is a warm white and the accent orange. `signal` is the accent, and `finish` the plastic:

```dart
ApplianceApp(
  theme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

For any other colour change `ApplianceColors.light` or `ApplianceColors.dark` with `copyWith`.

## Change the material

`ApplianceThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `texture` | The plastic: `ApplianceTexture(kind: ApplianceTextureKind.grain)`, `smooth`, `stipple`, `satin`, `ribbed` or `perforated`. |
| `moulding` | How far a button goes down, how wide the gaps are and how strong light and shade are. |
| `lamp` | The lamps: a dot, a pill, a ring, a square or a bar, their size and how far they glow. |
| `display` | The displays: `ApplianceDisplayKind.lcd`, `vfd`, whose numbers glow, or `eInk`. |
| `shapeScheme` | How round the corners are. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `ApplianceMotion.off` turns them off. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
ApplianceButton(
  style: ApplianceButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:appliance_ui/appliance_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high and rows of a menu 36. On a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
ApplianceApp(
  device: ApplianceDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedApplianceSurface` draws a key, up or down, with the light of the keyboard focus, and moves from one to the other by itself. For what else moves, `theme.motion` has Appliance's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = context.applianceTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final key = chosen || states.contains(WidgetState.pressed)
            ? ApplianceSurfaceDecoration.keyDown(c)
            : ApplianceSurfaceDecoration.key(c);
        return AnimatedApplianceSurface(
          decoration: key.copyWith(
            focus: states.contains(WidgetState.focused) ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off ? c.textDisabled : c.text,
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
- To say one text in other words and keep all others in the user's language, extend `ApplianceLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ApplianceLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A line of light around a control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(applianceLoadFonts)`.