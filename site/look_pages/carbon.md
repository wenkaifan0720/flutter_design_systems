It follows Carbon v11: its four themes, sizes, spacing and icons. It suits software for work, such as an admin page, a dashboard or a tool with large tables.

## Build an app

`CarbonApp` takes the place of `MaterialApp`; for a router there is `CarbonApp.router`. To keep your `MaterialApp`, put a `CarbonHost` in its `builder:`.

`CarbonScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in Carbon's side navigation from 1024. With `CarbonScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `CarbonScreen`. Its body scrolls by itself; give a form `maxWidth: 760`. Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Carbon's names in Flutter

Most components have Carbon's name. These have the name that Flutter developers look for:

| In Carbon | Here |
| --- | --- |
| Text input | `CarbonTextField` |
| Dropdown | `CarbonSelect` |
| Toggle | `CarbonSwitch` |
| Content switcher | `CarbonSegmentedButton` |
| Modal | `CarbonDialog` |
| Contained list | `CarbonListGroup` |
| Tile | `CarbonCard` |
| Ghost button | `CarbonButton.text` |
| UI shell | `CarbonAppBar` and `CarbonSideNavigation` |

Carbon has nothing for a phone's bottom navigation, sheets, swipe actions, wheel pickers or pull to refresh. Those are drawn with its colours and sizes.

## Themes and layers

The themes are `CarbonThemeData.white()`, `g10()`, `g90()` and `g100()`. An app has White in light mode and Gray 100 in dark mode unless you choose others.

A card, a list, a dialog and a menu are one layer above the page, and a field in them changes its colour by itself. `CarbonLayer` does that for something of your own.

## Change the colours

`primary` changes buttons, links, the focus and what is chosen, and keeps Carbon's greys:

```dart
CarbonApp(
  theme: CarbonThemeData.from(
    primary: const Color(0xFF8A3FFC),
    brightness: Brightness.light,
  ),
  darkTheme: CarbonThemeData.from(
    primary: const Color(0xFFA56EFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`CarbonColors` has every colour under its Carbon name, such as `layer01` or `textPrimary`.

## Change the rest

`metrics` holds the heights of buttons, fields, tags and tabs, `motion` how things move and `glyphs` the icons. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CarbonThemeData.white().copyWith(
  metrics: CarbonMetrics.standard.copyWith(
    buttonHeight: 40,
  ),
  motion: CarbonMotion.off,
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:carbon_ui/carbon_parts.dart`.

## On a computer, a tablet and a phone

On a computer fields are 40 high and text is 14. On a phone and a tablet fields are 48 high and text is 16. That comes by itself, and a window narrower than 600 on a computer has the larger ones too. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
CarbonApp(
  device: CarbonDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `CarbonDensity.comfortable`, sets the sizes whatever the device is. With `CarbonDevice.adaptive(context)` a narrow window on a computer keeps a computer's sizes, and a phone's browser is a phone. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CarbonFrame` draws the background and the lines and fades to new ones by itself, and `CarbonFocusBorder` draws the focus border. For what else moves, `theme.motion` has Carbon's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = CarbonTheme.of(context), c = theme.colors;
    final layer = CarbonLayer.levelOf(context) + 1;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final over = states.contains(WidgetState.hovered);
        return CarbonFocusBorder(
          shown: states.contains(WidgetState.focused),
          child: CarbonFrame(
            decoration: CarbonDecoration(
              fill: over && !off ? c.layerHoverAt(layer) : c.layerAt(layer),
              edge: chosen && !off ? c.borderInverse : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                seat,
                style: theme.textTheme.bodyCompact02.copyWith(
                  color: off ? c.textDisabled : c.textPrimary,
                ),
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
- A blue border inside the control shows the focus.
- Controls have the same size on a touch screen as with a mouse, as in Carbon. `RawTapTargetScope` makes the area that takes a tap larger.

In a widget test that draws text, load the fonts first: `setUpAll(carbonLoadFonts)`.