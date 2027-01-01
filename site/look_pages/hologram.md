Each pane is brightest at its lower edge. It suits an app with a scene of its own, such as science fiction, the night sky or a game.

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