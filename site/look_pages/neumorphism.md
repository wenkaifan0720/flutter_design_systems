What can be pressed is raised, what holds something or is chosen is pressed in, and the accent colour shows what is on. It suits an app with a few large controls, such as a timer, a player or a heating control.

## Build an app

`NeumorphicApp` takes the place of `MaterialApp`; for a router there is `NeumorphicApp.router`. To keep your `MaterialApp`, put a `NeumorphicHost` in its `builder:`.

`NeumorphicAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone and in a sidebar from 1024 logical pixels wide. With `branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `NeumorphicScaffold`: a top bar, the content, at most 1264 wide, and a `footer` for its main action. Its body scrolls by itself. Put what is on it in `NeumorphicSections`, one below the other, or in a `NeumorphicRow`, beside each other: both leave the space that a soft shadow needs. `NeumorphicTextFormField` takes part in Flutter's `Form`.

## Change the colours

Two colours make a theme: `background`, which every component has, and `pigment`, the accent. Take a pale, slightly tinted grey for the background, as light doesn't show on white or black. The dark theme makes a dark colour from the same one:

```dart
NeumorphicApp(
  theme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
  ),
  darkTheme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change light and shadow

`relief` sets how far everything stands out and how strong its light and shadow are, for the whole app:

```dart
NeumorphicThemeData.light().copyWith(
  relief: const NeumorphicReliefStyle(
    distance: 1.5, // 1 as designed, 0 flat
    intensity: .7, // 1 as designed, 0 none
  ),
)
```

Without light and shadow a thin outline takes the place of the shadow, so every control can still be seen. The light comes from the top left, and from the top right in a language that reads from right to left.

A card on a card has no second shadow. To draw it as if it stood alone, give the `NeumorphicCard` `merge: NeumorphicMerge.separate`.

## Change the rest

`NeumorphicThemeData.copyWith` also takes these:

| Value | What it changes |
| --- | --- |
| `shapeScheme` | How round the corners are. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | The animations. `NeumorphicMotion.off` turns them off. |
| `buttonStyle`, `cardStyle` and more | Every component of one kind. |

A component's own `style` changes that one, and wins over the theme:

```dart
NeumorphicButton(
  style: const NeumorphicReliefStyle(
    intensity: .5,
  ).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:neumorphism_ui/neumorphism_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high. On a phone and a tablet they are 48 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
NeumorphicApp(
  device: NeumorphicDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `NeumorphicDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`NeumorphicTap` makes any widget a button that is pressed in under a finger and raised with the keyboard focus. `NeumorphicSurface` draws the surface, raised or pressed in. For what else moves, `NeumorphicMotion.of(context)` has the durations and curves.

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
    final theme = context.neumorphicTheme, c = theme.colors;
    return NeumorphicTap(
      onPressed: onPressed,
      selected: chosen,
      radius: theme.shapes.control,
      child: NeumorphicSurface(
        cast: chosen
            ? NeumorphicSurfaceLevel.well
            : NeumorphicSurfaceLevel.part,
        radius: theme.shapes.control,
        padding: const EdgeInsets.all(16),
        child: Text(
          seat,
          style: theme.textTheme.title.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : chosen
                ? c.accentText
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `NeumorphicLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<NeumorphicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A focused control stands out further, or is pressed in deeper, instead of having an outline.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(neumorphicLoadFonts)`.