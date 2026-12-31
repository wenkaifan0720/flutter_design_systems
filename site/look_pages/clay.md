What can be pressed stands up from the page, and what is filled in is pressed into it. It suits a friendly app for every day, such as habits, plants, food or something for children.

## Build an app

`ClayApp` takes the place of `MaterialApp`; for a router there is `ClayApp.router`. To keep your `MaterialApp`, put a `ClayHost` in its `builder:`.

`ClayScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `ClayScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `ClayScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself; give a form `maxWidth: ClayMetrics.readingWidth`.

## Change the colours

The clay is white on pale lilac, and the accent coral. For your own accent make a theme for light and one for dark mode:

```dart
ClayApp(
  theme: ClayThemeData.from(
    accent: const Color(0xFF2F9E8F),
    brightness: Brightness.light,
  ),
  darkTheme: ClayThemeData.from(
    accent: const Color(0xFF3FB8A6),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

For any other colour change `ClayColors.light()` or `ClayColors.dark()` with `copyWith`.

## Change the clay

`ClayThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `relief` | How strong the light, the shade and the shadow are, and how soft: 1 as designed. |
| `sheen` | The surface: `ClaySheen.satin`, `matte` or `gloss`. |
| `light` | Where the light comes from: `ClayLight.topStart`, `top` or `topEnd`. |
| `press` | What a button does: `ClayPress.sink`, `squash` or `none`. |
| `shapeScheme` | How round the corners are. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `ClayMotion.off` turns them off. |

`density` on `ClayApp` makes controls lower: `ClayDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
ClayButton(
  style: ClayButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

A row in a group follows the group's corners. To draw it as if it stood alone, put it in a `ClayMergeScope` with `ClayMerge.separate`.

To change more, copy a component's source into your app. What it is drawn with is in `package:clay_ui/clay_parts.dart`.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `ClayLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ClayLocalizations>` in `localizationsDelegates`.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- A line inside the control's edge shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(clayLoadFonts)`.