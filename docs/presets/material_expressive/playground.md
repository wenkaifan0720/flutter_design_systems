# Playground, a preset of Material 3 Expressive

The largest corners, more space between rows, the typeface Jost, and avatars in the shape of a clover.

- Design system: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md)
- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`

## What it changes

- Scheme variant: Tonal spot → Expressive
- Corner radius: 12 px → 16 px
- Control size: Standard → Roomy
- Heading typeface: Roboto Flex → Jost
- Typeface: Roboto Flex → Jost
- Avatars: Round → Shaped

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ExpressiveApp` the settings that `main` gives it.

```dart
// Playground, a preset of Material 3 Expressive.
// Add the package first: flutter pub add material_expressive_ui
import 'package:material_expressive_ui/material_expressive_ui.dart';

ExpressiveThemeData themeFor(Brightness brightness) =>
    playgroundStyle(playgroundColors(brightness));

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Playground's colours: a raspberry seed with its hues turned (the
/// expressive variant) and status colours pulled toward it.
ExpressiveThemeData playgroundColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFFD81B60),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.expressive,
      harmonizeStatus: true,
    );

/// Playground, louder than the look: the largest corners the look's ranges
/// keep, one density step looser, Jost throughout with
/// heavier headings, a sunny floating action button and clover avatars.
ExpressiveThemeData playgroundStyle(ExpressiveThemeData palette) =>
    palette.copyWith(
      density: const ExpressiveDensity(horizontal: 1, vertical: 1),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 12,
          medium: 16,
          large: 24,
          extraLarge: 36,
        ),
      ),
      type: palette.type.copyWith(
        display: ExpressiveTextTheme.jost,
        text: ExpressiveTextTheme.jost,
        overrides: const {
          ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w600),
          ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w600),
        },
      ),
      floatingActionButtonTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.sunny),
        ),
      ),
      avatarTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.clover4Leaf),
        ),
      ),
    );
```
