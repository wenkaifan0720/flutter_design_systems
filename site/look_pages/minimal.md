It suits an app that people work in for hours, with lists, tables and forms. Order and weight show what matters most, not frames or colours.

## Build an app

`MinimalApp` takes the place of `MaterialApp`; for a router there is `MinimalApp.router`. To keep your `MaterialApp`, put a `MinimalHost` in its `builder:`.

`MinimalAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 960. With `branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `MinimalScaffold`: a top bar, the content and a `footer` for its main action. Give the content of a wide window the width of `MinimalLayout.contentWidth(context)`, and a form that of `MinimalLayout.formWidth(context)`.

In a `MinimalForm`, `MinimalForm.submit(context)` checks every `MinimalTextFormField`, shows each error under its field and moves the focus to the first.

## Change the colours

The accent is blue. For your own, make a theme for light and one for dark mode:

```dart
MinimalApp(
  light: MinimalThemeData.from(
    primary: const Color(0xFF2F7D5B),
  ),
  dark: MinimalThemeData.from(
    primary: const Color(0xFF5FB98E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`MinimalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are: `MinimalDensity.standard`, `comfortable` or `compact`. |
| `shapeScheme` | The corners, such as `MinimalShapes(radius: 12).scheme`. |
| `cardTreatment` | Cards: `MinimalCardTreatment.outlined`, `flat`, `inset`, `raised` or `tinted`. |
| `hairline`, `borderWidth`, `focusWidth` | How thick the lines, the borders and the focus ring are. |
| `elevation` | The shadow under menus, dialogs and toasts. `MinimalElevation.none` has none. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | The animations. `MinimalMotion.off` turns them off. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
const round = MinimalStyle(
  borderRadius: WidgetStatePropertyAll(
    BorderRadius.all(Radius.circular(20)),
  ),
);

// One button.
MinimalButton(
  style: round,
  onPressed: save,
  child: const Text('Save'),
)

// Every main button.
MinimalThemeData.standard().copyWith(
  components: const MinimalComponentThemes(
    primaryButton: round,
  ),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:minimal_ui/minimal_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 28 high and rows of a menu 32. On a phone and a tablet controls are 32 high and rows of a menu 40. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
MinimalApp(
  device: MinimalDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `MinimalDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`MinimalPressable` makes any widget a button that shows hover, press and the keyboard focus as Minimal's do. The theme has the colours and corners of the box. For what else moves, `MinimalMotion.of(context)` has the durations and their curve.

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
    final theme = context.minimalTheme, c = theme.colors;
    return MinimalPressable(
      onPressed: onPressed,
      enabled: onPressed != null,
      selected: chosen,
      radius: theme.shapes.corners.medium,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: chosen ? c.primarySubtle : c.card,
          border: Border.all(color: chosen ? c.primary : c.border),
          borderRadius: BorderRadius.circular(theme.shapes.corners.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.text.label.copyWith(
              color: onPressed == null ? c.textTertiary : c.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `MinimalLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<MinimalLocalizations>` in `localizationsDelegates`.
- Give a button that only has an icon, and any other control without text, a `semanticLabel`.
- A ring in the accent colour shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(minimalLoadFonts)`.