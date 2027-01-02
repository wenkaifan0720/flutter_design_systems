Every line is a whole number of device pixels, so it is sharp on every screen. The light colour is yours: it lies on what is chosen, on sliders and on progress bars. It suits a tool with windows, lists and menus, and an app or a game set in those years.

## Build an app

`MacOs9App` takes the place of `MaterialApp`; for a router there is `MacOs9App.router`. To keep your `MaterialApp`, put a `MacOs9Host` in its `builder:`.

Each page is a `MacOs9Scaffold`. `MacOs9Scaffold.branches` is the frame of an app: it shows the main pages in tabs at the bottom of a phone, in a column of icons from 600 logical pixels wide and with their names from 1000. Each main page has a `Navigator` of its own, so the pages opened from it stay open.

Put fields that belong together in a `MacOs9GroupBox`, and a form in `MacOs9Defaults`: Return then presses the button with `isDefault`, which has a ring round it, and Escape the one with `isCancel`.

## Windows and menus

A `MacOs9Window` moves, collapses to its title and changes its size. Your app keeps its place, so it can have as many as it likes:

```dart
Positioned.fromRect(
  rect: place,
  child: MacOs9Window(
    title: const Text('Notes'),
    info: const Text('12 items'),
    onClose: close,
    place: place,
    onPlaceChanged: (now) => setState(() => place = now),
    child: const NoteList(),
  ),
)
```

Only an outline follows the mouse, and `onPlaceChanged` comes when it is let go. Give the windows behind `isActive: false`: all in them looks switched off, and the first press only brings them to the front.

A `MacOs9MenuBar` goes across the top of a wide window. Its menus open as the mouse is pressed; the chosen command blinks before it runs.

## On a computer, a tablet and a phone

On a computer the controls are small: a button is 20 pixels high and a row of a list 18. On a phone and a tablet the letters are larger, each size drawn for itself, and every control has at least 40 pixels to press. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
MacOs9App(
  device: MacOs9Device.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

All lines are whole device pixels, so they are sharp on every screen. Give a width of your own in the same pixels with `MacOs9Grid.of(context).size(120)`, so that words still fit in it where a pixel is a little larger.

## Change the colours

Everything is made of sixteen greys and one accent, a light violet. For another accent make a theme for light and one for dark mode:

```dart
MacOs9App(
  theme: MacOs9ThemeData(
    colors: MacOs9Colors.light(
      accent: MacOs9Accent.from(const Color(0xFF66CCCC)),
    ),
  ),
  darkTheme: MacOs9ThemeData(
    colors: MacOs9Colors.dark(
      accent: MacOs9Accent.from(const Color(0xFF66CCCC)),
    ),
  ),
  home: const HomePage(),
)
```

`MacOs9Accent.from` makes the lighter and darker steps. Choose a light colour: words on it are black.

## Change the rest

`MacOs9ThemeData.pixelSize` makes every pixel larger, and the letters with it. `textTheme` takes your own typefaces.

A component's `style` changes only that component. In the theme, a style changes all components of its kind, such as `buttonStyle`, `windowStyle` or `menuStyle`.

## Make a component of your own

`MacOs9Paint` draws in whole pixels behind its child, and `RawButton` makes any widget a button for a mouse, a finger, the keyboard and a screen reader.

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
    final theme = MacOs9Theme.of(context), c = theme.colors;
    return Semantics(
      selected: chosen,
      child: RawButton(
        onPressed: onPressed,
        builder: (context, states, child) {
          final dark = chosen || states.contains(WidgetState.pressed);
          return MacOs9Paint(
            painter: (canvas) => canvas
              ..rect(
                0,
                0,
                canvas.width,
                canvas.height,
                dark ? c.accent.deep : c.face,
              )
              ..outline(0, 0, canvas.width, canvas.height, c.text),
            child: Padding(
              padding: EdgeInsets.all(MacOs9Grid.of(context).size(8)),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(
                  color: onPressed == null
                      ? c.disabledText
                      : dark
                      ? c.onPressed
                      : c.text,
                ),
                child: child!,
              ),
            ),
          );
        },
        child: Text(seat),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- The pixel typefaces have the Latin letters of Europe's languages. Other scripts come in the device's own typeface.
- Give every control without text a `semanticLabel`.
- A ring in the accent colour shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(macOs9LoadFonts)`.
