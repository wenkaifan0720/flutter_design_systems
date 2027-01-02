Every line is a whole number of device pixels, so it is sharp on every screen. One accent is yours: it colours the title bar, what is chosen and the progress bars. It suits a tool with windows, lists and menus, and an app or a game set in those years.

## Build an app

`Win95App` takes the place of `MaterialApp`; for a router there is `Win95App.router`. To keep your `MaterialApp`, put a `Win95Host` in its `builder:`.

Each page is a `Win95Scaffold`. `Win95Scaffold.branches` is the frame of an app: it shows the main pages in tabs at the bottom of a phone, in a column of buttons from 600 logical pixels wide and in a list from 1000. Each main page has a `Navigator` of its own, so the pages opened from it stay open.

Put fields that belong together in a `Win95GroupBox`. In a window or a dialog Enter presses the button with `isDefault`, which has a black frame, and Escape closes the dialog.

## Windows and menus

A `Win95Window` moves by its title bar and changes its size at its edges. Your app keeps its place, so it can have as many as it likes:

```dart
Positioned.fromRect(
  rect: place,
  child: Win95Window(
    title: const Text('Notes'),
    buttons: [Win95TitleButton.close(onPressed: close)],
    place: place,
    onPlaceChanged: (now) => setState(() => place = now),
    child: const NoteList(),
  ),
)
```

Only an outline follows the mouse, and `onPlaceChanged` comes when it is let go. Give the windows behind `isActive: false`: their title bars turn grey.

A `Win95MenuBar` goes in a window's `menuBar`, a `Win95Toolbar` in its `toolbar` and a `Win95StatusBar` in its `statusBar`. The letter after an `&` in a menu's name or in a `Win95AccessText` is underlined, and Alt with that letter opens the menu or presses the button.

## On a computer, a tablet and a phone

On a computer the controls are small: a button is 23 pixels high and a row of a table 17. On a phone and a tablet the letters are larger, and every control has at least 40 pixels to press. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
Win95App(
  device: Win95Device.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

All lines are whole device pixels, so they are sharp on every screen. Give a width of your own in the same pixels with `Win95Grid.of(context).size(120)`, so that words still fit in it where a pixel is a little larger.

## Change the colours

One accent colours the title bar, what is chosen and the progress bars, and `desktop` what is behind the windows. For colours of your own make a theme for light and one for dark mode:

```dart
Win95App(
  theme: Win95ThemeData(
    colors: const Win95Colors.light()
        .withAccent(const Color(0xFF800000))
        .copyWith(desktop: const Color(0xFF8C7B6B)),
  ),
  darkTheme: Win95ThemeData(
    colors: const Win95Colors.dark()
        .withAccent(const Color(0xFF800000))
        .copyWith(desktop: const Color(0xFF2F2722)),
  ),
  home: const HomePage(),
)
```

Choose a dark accent: the words on it are white, and `withAccent` makes a light one darker for them.

## Change the rest

`Win95ThemeData.year` chooses between two years. In the later one, which is the default, menus slide open and a title bar goes from one colour to another; with `Win95Year.y1995` menus are there at once and a title bar has one colour.

`pixelSize` makes every pixel larger, and the letters with it. `textTheme` takes your own typefaces.

A component's `style` changes only that component. In the theme, a style changes all components of its kind, such as `buttonStyle`, `windowStyle` or `menuStyle`.

## Make a component of your own

`Win95Paint` draws in whole pixels behind its child, with the edges that the components have, and `RawButton` makes any widget a button for a mouse, a finger, the keyboard and a screen reader.

The button of a window in a task bar, which stays down while its window is in front:

```dart
class TaskButton extends StatelessWidget {
  const TaskButton({
    super.key,
    required this.name,
    required this.isActive,
    this.onPressed,
  });

  final String name;
  final bool isActive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final Win95ThemeData(:colors, :textTheme) = Win95Theme.of(context);
    final size = Win95Grid.of(context).size;
    return RawButton(
      selected: isActive,
      onPressed: onPressed,
      builder: (context, states, _) {
        final isDown = isActive || states.contains(WidgetState.pressed);
        return Win95Paint(
          minSize: (160, Win95Theme.isTouched(context) ? 40 : 22),
          painter: (canvas) {
            if (isActive) {
              canvas.chequer(
                0,
                0,
                canvas.width,
                canvas.height,
                colors.face,
                colors.light,
              );
            }
            canvas.edge(isDown ? Win95Edge.pressed : Win95Edge.button, colors);
          },
          child: Padding(
            padding: EdgeInsets.all(size(4)),
            child: Text(
              name,
              style: isActive ? textTheme.title : textTheme.body,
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
- The pixel typefaces have the Latin, Greek and Cyrillic letters of Europe's languages. Other scripts come in the device's own typeface.
- Give every control without text a `semanticLabel`.
- A dotted frame shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(win95LoadFonts)`.
