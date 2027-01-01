In dark mode the enamel is navy and the lamps are brass. It suits an app for something people love to handle, such as a radio, a coffee machine or a car.

## Build an app

`StreamlineApp` takes the place of `MaterialApp`; for a router there is `StreamlineApp.router`. To keep your `MaterialApp`, put a `StreamlineHost` in its `builder:`.

`StreamlineScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024.

There is no component for a whole page: put a `StreamlineAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

## Change the colours

`accent` colours the main button and what is on; `enamel`, `page` and `ink` change the panels, the page and the text:

```dart
StreamlineApp(
  theme: StreamlineThemeData.from(
    accent: const Color(0xFF1F5E7A),
    brightness: Brightness.light,
  ),
  darkTheme: StreamlineThemeData.from(
    accent: const Color(0xFFE0A84A),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

The chrome is a colour too. This makes it copper:

```dart
final colors = const StreamlineColors.light().copyWith(
  chrome: const Color(0xFFB87333),
);
```

## Change the shine

`StreamlineEffects.vivid`, `standard`, `quiet` and `plain` go from mirror chrome to brushed metal without ornament:

```dart
StreamlineApp(
  effects: StreamlineEffects.quiet,
  home: const HomePage(),
)
```

`StreamlineFinish.mirror`, `satin` and `brushed` change only the polish of the chrome. `asStyle()` makes a `style` of the effects or of a finish, for one component or, in the theme, for all of its kind:

```dart
StreamlineButton.chrome(
  style: StreamlineFinish.brushed.asStyle(),
  onPressed: open,
  child: const Text('Open'),
)
```

## Change the rest

`StreamlineDensity.compact` as the theme's `density` makes controls lower, `motion` sets how fast a button goes down and comes back, and `StreamlineTextTheme.from` takes your own typeface.

A button on the page has a ring of chrome. On a card it has none; to keep it there, put the button in a `StreamlineMergeScope` with `StreamlineMerge.separate`.

## On a computer, a tablet and a phone

Buttons are 48 high and fields 50 on every device. With `StreamlineDevice.adaptive(context)` a computer gets its own sizes, with buttons 40 high, fields 42 and rows of a menu 36:

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => StreamlineApp(
    device: StreamlineDevice.adaptive(context),
    home: const HomePage(),
  );
}
```

`StreamlineDevice.desktop` and `StreamlineDevice.mobile` set one of the two everywhere. With `mobile` a mouse gets the larger sizes too, for a till or a screen on a wall. For a part of a page, set `device` in a theme around it. A `density` in the theme sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `StreamlineCard` draws the enamel in its chrome edge. The keyboard focus is a light round it, in the colour `lamp` of the theme.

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
    final theme = StreamlineTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.shapes.card),
            boxShadow: [
              if (states.contains(WidgetState.focused))
                BoxShadow(color: c.lamp, blurRadius: 8, spreadRadius: 2),
            ],
          ),
          child: StreamlineCard(
            padding: const EdgeInsets.all(16),
            style: StreamlineStyle(
              backgroundColor: WidgetStatePropertyAll(
                on
                    ? c.accent
                    : states.contains(WidgetState.hovered)
                    ? c.dial
                    : c.enamel,
              ),
            ),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkSoft
                    : on
                    ? c.onAccent
                    : c.ink,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Draw something of your own

`StreamlinePaint` is a `CustomPaint` for your own drawing. In its painter, `StreamlineCanvas` draws boxes, circles and lines in a colour or a gradient, and shadows outside and inside a box, as in Streamline's components:

```dart
class LampPainter extends CustomPainter {
  const LampPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lamp = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.shortestSide / 2),
    );
    StreamlineCanvas(canvas)
      ..shadow(
        lamp,
        BoxShadow(color: color, blurRadius: 8),
      )
      ..box(lamp, color: color);
  }

  @override
  bool shouldRepaint(LampPainter old) =>
      old.color != color;
}
```

```dart
StreamlinePaint(
  size: const Size.square(16),
  painter: LampPainter(
    StreamlineTheme.of(context).colors.lamp,
  ),
)
```

A browser pauses for a moment when it draws a new kind of gradient or shadow for the first time. What you draw with a `StreamlineCanvas` doesn't cause that. Text and other shapes go on the `Canvas` itself, in the same painter.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A warm light around the control shows the focus.
- A switch shows I and O as well as changing its colour.
- The area that takes a tap is at least 36 by 36. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(streamlineLoadFonts)`.