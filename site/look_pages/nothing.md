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

Without a `density`, controls are lower on a desktop than on a phone. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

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

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- An outline shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 36; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(nothingLoadFonts)`.