The selected row has its text and background colours swapped, and actions show their keyboard shortcut. It suits a tool for people who like the keyboard, such as logs, a build server or a database.

## Build an app

`TermApp` takes the place of `MaterialApp`; for a router there is `TermApp.router`. To keep your `MaterialApp`, put a `TermHost` in its `builder:`.

`TermScaffold` is the frame of an app. It shows the main pages in a line at the bottom of a phone, in a rail from 600 logical pixels wide and in a frame at the side from 1100. With `TermScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `TermScreen`, whose body scrolls by itself. Put the main action in its `actions` as a `TermButton.filled` with a `shortcut`, or under the last field of a form.

Terminal's fields don't take part in a `Form`. Check the answers when the button is pressed, and give each field its error as `errorText`. `showTermConfirmDialog` asks a question that people answer with y or n.

## Change the colours

Set one accent colour for light and one for dark mode:

```dart
TermApp(
  theme: TermThemeData.light(
    accent: const Color(0xFF1F6B3A),
  ),
  darkTheme: TermThemeData.dark(
    accent: const Color(0xFF8BD6A4),
  ),
  home: const HomePage(),
)
```

## Change the drawing

`TermThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `brackets` | The brackets around buttons, checkboxes and chips: `square`, `round`, `angle` or `none`, such as `TermBracketSet(button: TermBrackets.angle)`. |
| `cursor` | The mark on the focused control: `TermCursor.block`, the default, `bar`, `underline` or `outline`. |
| `spinner` | What turns while something loads: `TermSpinnerFrames.braille`, `dots`, `line` or `pulse`. |
| `bars` | What meters and bar charts are drawn with: `TermBarGlyphs.blocks`, `shades`, `ascii`, `braille` or `dots`. |
| `crt` | The glow and lines of an old screen: `TermCrt.off`, the default, `subtle`, `phosphor` or `amber`. |
| `pagePattern` | Stripes across the page, as on printer paper. |

Everything is made of characters on a grid, so a size is a number of characters and a corner has no radius. Frames can have rounded corners: `box: TermBoxSet.rounded`. A component's `style` changes only that component. In the theme, a style changes all components of its kind.

To change more, copy a component's source into your app. What it is drawn with is in `package:terminal_ui/terminal_parts.dart`.

Icons are characters too, such as `✓` or `›`, so no icon package is needed.

## On a computer, a tablet and a phone

On a computer a row is one line high. On a phone and a tablet it is two lines high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
TermApp(
  device: TermDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `TermPane` draws the frame, with a double line for the keyboard focus. Nothing in Terminal moves between two states.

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
    final theme = context.termTheme;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return TermPane(
          focused: states.contains(WidgetState.focused),
          style: TermStyle(
            backgroundColor: WidgetStatePropertyAll(
              on
                  ? theme.accent
                  : states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                  ? theme.rule
                  : theme.background,
            ),
          ),
          child: Text(
            seat,
            style: theme.boldStyle.copyWith(
              color: off
                  ? theme.rule
                  : on
                  ? theme.onAccent
                  : theme.foreground,
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultTermLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<TermLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The cursor shows the focus: a block over the control.
- Success, errors and warnings have a sign as well as a colour.
- The area that takes a tap is two lines high on a touch screen, which is 48, and one line with a mouse.

In a widget test that draws text, load the fonts first: `setUpAll(termLoadFonts)`.