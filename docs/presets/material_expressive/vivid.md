# Vivid, a preset of Material 3 Expressive

Strong orange, rounder corners, heavy headings, and buttons and avatars in the shape of a cookie.

- Design system: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md)
- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`

## What it changes

- Scheme variant: Tonal spot → Vibrant
- Corner radius: 12 px → 14 px
- Avatars: Round → Shaped

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ExpressiveApp` the settings that `main` gives it.

```dart
// Vivid, a preset of Material 3 Expressive.
// Add the package first: flutter pub add material_expressive_ui
import 'package:material_expressive_ui/material_expressive_ui.dart';

ExpressiveThemeData themeFor(Brightness brightness) =>
    vividStyle(vividColors(brightness));

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Vivid's colours, its identity: an orange seed at full colour (the
/// vibrant variant) with status colours pulled toward it.
ExpressiveThemeData vividColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFFFF6D00),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.vibrant,
      harmonizeStatus: true,
    );

/// Vivid, colour first: corners a step rounder than the look's, heavy tight
/// display and headline lettering and a nine-sided cookie
/// for the floating action button and the avatars.
ExpressiveThemeData vividStyle(ExpressiveThemeData palette) {
  const cookie = ExpressiveComponentThemeData(
    shape: WidgetStatePropertyAll(
      ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided),
    ),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 10,
        medium: 14,
        large: 20,
        extraLarge: 32,
      ),
    ),
    type: palette.type.copyWith(
      overrides: const {
        ExpressiveTextRole.display: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
        ExpressiveTextRole.headline: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
        ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w700),
      },
    ),
    floatingActionButtonTheme: cookie,
    avatarTheme: cookie,
  );
}
```
