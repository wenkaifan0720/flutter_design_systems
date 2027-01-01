The pixel typeface is for titles and buttons, and a clear one is for what people read. It suits a tool with several things open side by side, or an app that remembers old computers.

## Build an app

`RetroDesktopApp` takes the place of `MaterialApp`; for a router there is `RetroDesktopApp.router`. To keep your `MaterialApp`, put a `RetroDesktopHost` in its `builder:`.

`RetroDesktopAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone and in the menu bar across the top from 1024 logical pixels wide. With `RetroDesktopAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `RetroDesktopScaffold`. With a `RetroDesktopDesktop` as its body the page is made of windows: side by side on 12 columns from 1024 wide, one under the other on a phone. Name the most important window in `active`; only that one has a striped title bar.

A window's commands go in its `toolbar` and its counts in its `status`. Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Two old systems

`RetroDesktopAppearance.platinum`, the default, has round buttons, striped title bars and a watch while the app is busy. `RetroDesktopAppearance.chisel` has square buttons with a double bevel, solid title bars and an hourglass.

## Change the colours

The windows are grey on an indigo desktop. For a highlight of your own make a theme for light and one for dark mode:

```dart
RetroDesktopApp(
  theme: RetroDesktopThemeData.from(
    primary: const Color(0xFF00626F),
    brightness: Brightness.light,
  ),
  darkTheme: RetroDesktopThemeData.from(
    primary: const Color(0xFF5FD3E0),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`RetroDesktopThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `desktop` | The pattern behind the windows: `RetroDesktopPattern.dither`, `solid()`, `checker`, `bricks`, `weave` or a picture. |
| `titleBar` | Title bars: stripes, a band, a gradient, dots or plain. |
| `bevel` | The edges: how deep, and hard or soft. |
| `busy` | The watch or the hourglass. |
| `scrollArrows` | Where the arrows of a scroll bar are. |
| `strokes` | How thick the lines are. |
| `focus` | How the focus shows. |
| `shapes` | How round the corners are. |
| `typeface` | Your own typefaces. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind.

To change more, copy a component's source into your app. What it is drawn with is in `package:retro_desktop_ui/retro_desktop_parts.dart`.

## On a computer, a tablet and a phone

On a computer fields are 34 high. On a phone and a tablet they are 40 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
RetroDesktopApp(
  device: RetroDesktopDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RetroDesktopDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RetroDesktopPressable` makes any widget a button with Retro Desktop's focus ring and room for a finger. `RetroDesktopSurface` draws the panel, raised, pressed or chosen. Everything changes at once, unless the app gives `theme.motion` times.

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
    final theme = context.retroDesktopTheme, c = theme.colors;
    final on = chosen && onPressed != null;
    return RetroDesktopPressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => RetroDesktopSurface(
        selected: on,
        pressed: states.contains(WidgetState.pressed),
        child: Text(
          seat,
          style: theme.textTheme.row.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : on
                ? c.onHighlight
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
- To say one text in other words and keep all others in the user's language, extend `RetroDesktopLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RetroDesktopLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring, or a dotted frame in Chisel, shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(retroDesktopLoadFonts)`.