Size and shape say what matters most. It suits an Android app, or any app that should feel lively.

## Build an app

`ExpressiveApp` takes the place of `MaterialApp`; for a router there is `ExpressiveApp.router`. To keep your `MaterialApp`, put an `ExpressiveHost` in its `builder:`.

`ExpressiveAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a rail with labels from 1200. With `ExpressiveAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is an `ExpressiveScaffold`. Its body scrolls by itself, so a `Row` in it can't stretch to the height of the page. A page's main action is its `floating` button, or in the `footer` of a form.

`ExpressiveSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ExpressiveTextField` takes part in a `Form` when it has a `validator`. For other controls, check the value when the form is sent and give the error as `errorText`; for a picker, to an `ExpressiveFormField` around it.

## Change the colours

One colour makes a whole scheme, as in Material:

```dart
ExpressiveApp(
  theme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`variant` changes how strong the colours are: `ExpressiveSchemeVariant.tonalSpot`, the default, is calm, `vibrant` is the strongest and `neutral` is mostly grey. There are nine, with Material's names. `contrastLevel` goes from -1 to 1. The colours for success and warning don't change, unless `harmonizeStatus` is true.

## Change the rest

`ExpressiveThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `motion` | `ExpressiveMotion(scheme:)`: `expressive`, which bounces a little, `standard` or `none`. |
| `shapeScheme` | The corners: how large they are, and their form, which is round, cut off, notched or stepped. |
| `density` | How tall controls are: `ExpressiveDensity.comfortable` or `compact`. |
| `type` | The text styles. `ExpressiveTextTheme.robotoFlex` and `jost` come with the package. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind. Any of the 35 shapes can be a component's, and it still changes when it is pressed:

```dart
ExpressiveFilledButton(
  style: const ExpressiveComponentThemeData(
    shape: WidgetStatePropertyAll(
      ExpressiveMaterialShapeBorder(
        ExpressiveMaterialShape.cookie9Sided,
      ),
    ),
  ),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:material_expressive_ui/material_expressive_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: Google has one set of sizes, and the width of the window decides the rest, such as a bar or a rail. Only fields are lower on a computer, 48 and not 56.

## Make a component of your own

`ExpressivePressable` is the press area and the surface in one: it changes its shape and its colour in each state, with Material's ripple and focus ring. For what else moves, `ExpressiveSpringTween` moves a value on one of the springs that `ExpressiveMotionKey` names.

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
    final theme = context.expressiveTheme, c = theme.colors;
    final off = onPressed == null;
    return ExpressivePressable(
      onPressed: onPressed,
      role: ExpressivePressRole.toggle,
      selected: chosen,
      shapes: ExpressivePressShapes(
        shape: theme.shapes.large,
        pressed: theme.shapes.small,
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: off
          ? c.onSurface.withValues(alpha: .1)
          : chosen
          ? c.primary
          : c.surfaceContainerHigh,
      contentColor: off
          ? c.onSurface.withValues(alpha: .38)
          : chosen
          ? c.onPrimary
          : c.onSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(seat, style: theme.type.titleMedium),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `ExpressiveLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ExpressiveLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring around the control shows the focus.
- Roboto Flex has Latin, Greek and Cyrillic letters. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 48 by 48, as in Material; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(expressiveLoadFonts)`.