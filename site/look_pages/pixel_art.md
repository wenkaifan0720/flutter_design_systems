Things move in steps, and nothing is round or faded. It suits a game, or an app that should look like one, such as a timer or a pet to care for.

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