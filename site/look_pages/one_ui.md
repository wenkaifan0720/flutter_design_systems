A page starts with its title in an empty upper third, so that what people press is lower down. It suits an app for a large phone, such as settings, health or a gallery.

## Build an app

`OneApp` takes the place of `MaterialApp`; for a router there is `OneApp.router`. To keep your `MaterialApp`, put a `OneHost` in its `builder:`.

`OneScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, with the main action beside it, in a column of icons from 760 logical pixels wide and in a list with names from 1100. With `OneScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `OneScreen`, whose large title shrinks into the bar as it scrolls. Its content is at most 1200 wide; give a form or a page of settings `maxWidth: OneScreen.forms`. The main button of a page floats at the bottom: put `OneFootButtons` in `foot`.

`OneTextField` takes part in Flutter's `Form`.

## Change the colours

`OneColors.from` makes all colours from one, as a phone does from its wallpaper. With `page: true` the page and the groups take a little of it too:

```dart
OneThemeData.light(
  colors: OneColors.from(
    const Color(0xFF3F8F5B),
    page: true,
  ),
)
```

## Change the rest

`OneFeel` holds the corners, the lines between rows, the empty space over a page, how thick a slider is, how much a press darkens and how deep the shadows are. Set it for the whole app, for one kind of component or for one:

```dart
// The whole app: no empty space over a page.
OneApp(
  feel: const OneFeel(headroom: 0),
  home: const HomePage(),
)

// Every slider.
OneThemeData.light(
  sliderStyle: const OneFeel(track: 28).asStyle(),
)

// One group.
OneListGroup(
  style: const OneFeel(
    corners: 0.5,
    lines: false,
  ).asStyle(),
  children: rows,
)
```

The theme also takes a `density`, a `typeface` of your own and `bar: OneBarPlace.fixed`, which puts a phone's bar at the bottom edge instead of floating.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring around the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(oneLoadFonts)`.