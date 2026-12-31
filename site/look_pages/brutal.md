One block of flat colour marks the most important thing on a page, and a button sinks into its shadow when it is pressed. It suits an app that wants to be loud, such as events, music or a shop.

## Build an app

`BrutalApp` takes the place of `MaterialApp`; for a router there is `BrutalApp.router`. To keep your `MaterialApp`, put a `BrutalHost` in its `builder:`.

`BrutalAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a list at the side from 1024. With `BrutalAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `BrutalScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself. On a block of colour give text `theme.colors.onBlock`, which can be read on it in light and dark mode.

## Change the colours

The main button is orange and the block of colour lime green. `signal` changes the button and `lead` the block; `blue`, `pink` and `violet` are for more blocks:

```dart
BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change lines and shadows

`BrutalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `borderWidth`, `borderColor` | The lines: 2 wide and in the colour of the text at first; 0 draws none. |
| `borderLine` | `BrutalBorderLine.single` or `double`. |
| `shadow` | The hard shadow, with `BrutalShadow`: how far it falls and its colour. |
| `press` | What a button does: `BrutalPress.sink`, `lift` or `none`. |
| `focusStyle` | How the focus shows: a bar in the control, an outline around it or nothing. |
| `shape` | How round the corners are. They are square at first. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `BrutalMotion.off` turns them off. |

`density` on `BrutalApp` makes controls lower: `BrutalDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
BrutalButton(
  style: BrutalButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:brutal_ui/brutal_parts.dart`.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `BrutalLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<BrutalLocalizations>` in `localizationsDelegates`.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- A bar inside the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(brutalLoadFonts)`.