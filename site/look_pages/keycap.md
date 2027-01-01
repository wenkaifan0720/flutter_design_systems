The main button has another colour, as Enter has on many keyboards. It suits an app with a few actions that people repeat, such as a counter, a calculator or a remote control.

## Build an app

`KeycapApp` takes the place of `MaterialApp`; for a router there is `KeycapApp.router`. To keep your `MaterialApp`, put a `KeycapHost` in its `builder:`.

`KeycapScaffold` is the frame of an app. It shows the main pages in a row of keys at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `KeycapScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `KeycapScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

`accent` is the coloured key and `alpha` the plain ones; `modifier` and `background` change the darker keys and the case:

```dart
KeycapApp(
  theme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.light,
  ),
  darkTheme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the keys

`KeycapThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `profile` | The shape of a key: its sides and its top. |
| `strength` | How much of a key shows: `KeycapStrength.full`, `half` or `low`, for rows of small keys. |
| `legend` | Where a label is: `KeycapLegendPlacement.centred`, `topStart` or `bottomStart`. |
| `finish` | The plastic: `KeycapFinish.smooth`, `pbt` with a fine grain, or `abs` with a shine. |
| `backlight` | What shines: the accent key in dark mode, every key, every label or nothing. |
| `wellDepth` | How deep the recesses for fields and lists are. |
| `tabTray` | Whether tabs share one recess and only the chosen one is a key. |
| `sockets` | Whether a key on a card is in a recess of its own. |
| `shapeScheme` | How round the corners are. |
| `glyphs` | Your own icons. |
| `motion` | The animations. `KeycapMotion.off` turns them off. |

Keys side by side take the `strength` of the strongest one. `KeycapKeyLine` does that for a row of your own.

`density` makes keys lower: `RawDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
KeycapButton(
  style: KeycapButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:keycap_ui/keycap_parts.dart`.

## Choose the key

`KeycapButton.accent` is for the main action of a page, `KeycapButton` for others and `KeycapButton.modifier` for the less important. `KeycapButton.text` is a label without a key.

Keys don't change under the mouse, as real ones don't. Only the cursor shows what can be pressed.

## On a computer, a tablet and a phone

On a computer keys and fields are 40 high and rows of a menu 36. On a phone and a tablet keys and fields are 48 high and rows of a menu 44. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
KeycapApp(
  device: KeycapDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `keycapKeyDecoration` says how a key looks in each state, and `AnimatedKeycapCap` draws it and lets it go down and come up. For what else moves, `theme.motion` has Keycap's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = KeycapTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final face = keycapKeyDecoration(
          theme,
          KeycapKind.alpha,
          states,
          latched: chosen,
        );
        return AnimatedKeycapCap(
          decoration: face,
          walls: keycapWalls(theme, 56),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: face.legend),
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
- To say one text in other words and keep all others in the user's language, extend `KeycapLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<KeycapLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A light under the key, or inside a field, shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(keycapLoadFonts)`.