One accent colour marks the most important thing on a page. It suits an app with little text and large numbers, such as a clock, a recorder or the weather.

## Build an app

`NothingApp` takes the place of `MaterialApp`; for a router there is `NothingApp.router`. To keep your `MaterialApp`, put a `NothingHost` in its `builder:`.

`NothingScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `NothingScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

A page that scrolls is a `CustomScrollView` with a `NothingSliverAppBar` and a `NothingSliverPage`. Its content is at most 1200 wide; give both `maxWidth: 760` for a form or a page of settings.

Give a page one `NothingButton.primary`. `NothingTextField` takes part in Flutter's `Form`.

## Use dots for numbers

`textTheme.figure` draws numbers with dots: hours, days, counts. Don't set words in it, as dots are slow to read.

## Change the colours and the rest

```dart
NothingThemeData.dark(
  accent: const Color(0xFFD71921),
  // Titles in the typeface of the text.
  titles: NothingTitles.plain,
  // Numbers without dots.
  figures: NothingFigures.plain,
  corners: const NothingCorners.all(8),
  density: NothingDensity.compact,
  typeface: const RawTypeface(family: 'Inter'),
)
```

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
NothingThemeData.light(
  cardStyle: NothingStyle.from(
    borderRadius: BorderRadius.circular(12),
  ),
)

// One card.
NothingCard(
  style: NothingStyle.from(
    backgroundColor: const Color(0xFFFFFFFF),
  ),
  child: const Text('Studio B'),
)
```

## On a computer, a tablet and a phone

The controls have two sizes: fields 44 high on a computer, and fields 56 high on a phone and a tablet. Say once that each device gets its own:

```dart
NothingApp(
  device: NothingDevice.adaptive(context),
  home: const HomePage(),
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. `NothingDevice.mobile` on a computer is for a till or a screen on a wall: a mouse gets the larger sizes too. A `density` in the theme sets the sizes whatever the device is. Whether the main pages are in a bar, a rail or a sidebar depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `NothingSurface` draws the box that a `NothingFace` describes, with its focus ring, and fades to a new one by itself.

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
    final theme = NothingTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return NothingSurface(
          face: NothingFace(
            fill: on
                ? c.main
                : states.contains(WidgetState.hovered)
                ? c.panel
                : c.card,
            radius: theme.corners.group,
            opacity: states.contains(WidgetState.pressed) ? .7 : 1,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkOff
                    : on
                    ? c.onMain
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

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- An outline shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 36; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(nothingLoadFonts)`.