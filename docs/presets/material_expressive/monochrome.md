# Monochrome, a preset of Material 3 Expressive

Ink on paper, its identity in its colours (greys only): square small corners, a Jost display, chosen parts filled in ink.

- Look: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md)
- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`

## What it changes

- Corners: 12 px → 8 px
- Motion: expressive → standard
- Headings: Roboto Flex → Jost

## Its code

It runs as it is; give its theme to the `ExpressiveApp` of your app.

```dart
// Monochrome, a preset of Material 3 Expressive.
// Add the package first: flutter pub add material_expressive_ui
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

ExpressiveThemeData themeFor(Brightness brightness) =>
    monochromeStyle(monochromeColors(brightness));

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Monochrome's colours, its identity: the monochrome variant, greys only.
ExpressiveThemeData monochromeColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF455A64),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.monochrome,
    );

/// Monochrome, ink on paper: square extra-small corners and small ones
/// above, standard motion, a Jost display over tracked
/// semibold labels, and the chosen chip, tab, row and segment filled in the
/// palette's primary (the chosen destination's indicator in its outline),
/// so a choice stands apart without a hue of its own.
ExpressiveThemeData monochromeStyle(ExpressiveThemeData palette) {
  final c = palette.colors;
  final chosen = ExpressiveComponentThemeData(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? c.primary : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? c.onPrimary : null,
    ),
  );
  return palette.copyWith(
    motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 0,
        small: 4,
        medium: 8,
        large: 12,
        extraLarge: 20,
      ),
    ),
    type: palette.type.copyWith(
      display: ExpressiveTextTheme.jost,
      overrides: const {
        ExpressiveTextRole.label: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      },
    ),
    chipTheme: chosen,
    tabTheme: chosen,
    listTileTheme: chosen,
    // The chosen row is filled, so the radio on it takes the row's words' colour.
    radioRowTheme: ExpressiveComponentThemeData(
      foregroundColor: chosen.foregroundColor,
    ),
    segmentedButtonTheme: chosen,
    // A destination's label stands outside its indicator, so the indicator
    // alone darkens, and the icon on it takes the page's colour.
    navigationItemTheme: ExpressiveComponentThemeData(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.outline : null,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.surface : null,
      ),
    ),
  );
}
```
