Buttons jump rather than glide, and what somebody says is in a balloon that points at them. It suits an app that tells a story or makes people smile, such as a game or a club.

## Build an app

`ComicApp` takes the place of `MaterialApp`; for a router there is `ComicApp.router`. To keep your `MaterialApp`, put a `ComicHost` in its `builder:`.

`ComicAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and as links at the top from 1024. With `ComicAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `ComicScaffold`. Its body scrolls by itself; give a form `maxWidth: 760`.

`ComicSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ComicTextField` and `ComicDateField` take part in a `RawForm`. For other controls, check the value when the form is sent and give the error as `errorText`.

## Change the colours

The colours are yellow, pink and blue on warm paper. `ComicThemeData.from` makes a theme from one colour of yours, with outlines, status and chart colours that go with it:

```dart
ComicApp(
  theme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the drawing

`ComicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `pen` | What the lines are drawn with: a technical pen, a brush, a marker or a nib (`ComicPen`). |
| `screen` | The shade: `ComicDots`, `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`. |
| `print` | Where the shadow falls, how deep it is and its colour. |
| `focusForm` | How the focus shows: the control pops up, or has a ring. |
| `shapeScheme` | How round the corners, how thick the lines and how deep the shadows are. |
| `typeface` | `ComicTypeface`, one for titles and one for text. |
| `density` | How tall controls are: `ComicDensity.standard`, `comfortable` or `compact`. |
| `device` | The sizes of a computer or of a phone and a tablet, `ComicDevice.desktop` or `mobile` (see below). |
| `motion` | The animations. `ComicMotion.none` turns them off. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme's `components`, a style changes all components of its kind. With one, a balloon can be round, oval, a cloud or jagged:

```dart
ComicStyle(
  shape: WidgetStatePropertyAll(
    ComicBalloonBorder(
      form: ComicBalloonForm.cloud,
    ),
  ),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:comic_ui/comic_parts.dart`.

## On a computer, a tablet and a phone

Controls are 48 high on every device. With `ComicDevice.adaptive(context)` a computer gets its own sizes, with controls and rows of a menu 40 high:

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => ComicApp(
    device: ComicDevice.adaptive(context),
    home: const HomePage(),
  );
}
```

`ComicDevice.desktop` and `ComicDevice.mobile` set one of the two everywhere. With `mobile` a mouse gets the larger sizes too, for a till or a screen on a wall. For a part of a page, set `device` in a theme around it. A `density` in the theme sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`ComicPressable` makes any widget a button, and shows hover, press and the keyboard focus as Comic's components do. `ComicPanel` draws the box. For what else moves, `ComicMotion.of(context)` has the durations and curves.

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
    final theme = ComicTheme.of(context), c = theme.colors;
    return ComicPressable(
      onPressed: onPressed,
      selected: chosen,
      child: ComicPanel(
        shrinkWrap: true,
        style: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(chosen ? c.primary : c.card),
        ),
        child: Text(
          seat,
          style: theme.type.item.copyWith(
            color: onPressed == null
                ? c.textSecondary
                : chosen
                ? c.onPrimary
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
- To say one text in other words and keep all others in the user's language, extend `ComicLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ComicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The focused control pops up from the page.
- The lettering has Latin letters only. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(comicLoadFonts)`.