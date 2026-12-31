One framed card is the showpiece of a page, and the rest are plain rows. It suits an app for an occasion, such as a hotel, a theatre or a wedding.

## Build an app

`LacquerApp` takes the place of `MaterialApp`; for a router there is `LacquerApp.router`. To keep your `MaterialApp`, put a `LacquerHost` in its `builder:`.

`LacquerScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `LacquerScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `LacquerScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 640. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

Dark mode is black lacquer, light mode pale wood, both with brass lines and a red for what is chosen. Take your own:

```dart
LacquerApp(
  theme: LacquerThemeData.from(
    background: const Color(0xFFE3E7EE),
    metal: const Color(0xFF7A6230),
    lacquer: const Color(0xFFA8283A),
    brightness: Brightness.light,
  ),
  darkTheme: LacquerThemeData.from(
    background: const Color(0xFF0D1A3A),
    metal: const Color(0xFFCDAE6A),
    lacquer: const Color(0xFFC23A48),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`LacquerThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `ornament` | How much ornament there is. `LacquerOrnament.full` is the default. |
| `shapeScheme` | The corners and the thickness of the lines. |
| `metrics` | The sizes of buttons, chips, checkboxes and switches. |
| `glyphs` | Your own icons. |
| `motion` | The animations. `LacquerMotion.off` turns them off. |

`text` and `display` on `LacquerThemeData.from` set your own typefaces. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
LacquerButton(
  style: const LacquerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 32),
    ),
  ),
  onPressed: book,
  child: const Text('Book a table'),
)
```

In a card a button leaves the ornament to the card. To draw it as on the page, put it in a `LacquerMergeScope` with `LacquerMerge.separate`.

To change more, copy a component's source into your app. What it is drawn with is in `package:lacquer_ui/lacquer_parts.dart`.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A brass line inside the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(lacquerLoadFonts)`.