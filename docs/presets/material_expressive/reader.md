# Reader, a preset of Material 3 Expressive

For long texts: smaller corners, calm animations, light headings and more space between lines.

- Design system: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md)
- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`

## What it changes

- Scheme variant: Tonal spot → Content
- Contrast: Standard → High
- Corner radius: 12 px → 10 px
- Motion scheme: Expressive → Standard

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ExpressiveApp` the settings that `main` gives it.

```dart
// Reader, a preset of Material 3 Expressive.
// Add the package first: flutter pub add material_expressive_ui
import 'package:material_expressive_ui/material_expressive_ui.dart';

ExpressiveThemeData themeFor(Brightness brightness) =>
    readerStyle(readerColors(brightness));

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Reader's colours: a sepia seed whose own colour leads (the content
/// variant) at high contrast.
ExpressiveThemeData readerColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF8B5E34),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.content,
      contrastLevel: 1,
    );

/// Reader, for long reading: corners a step under the look's, standard
/// motion, light display and headline weights and roomy
/// body lines.
/// Give it a serif of your own through `display:` and `text:` once your
/// app bundles one.
ExpressiveThemeData readerStyle(ExpressiveThemeData palette) =>
    palette.copyWith(
      motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 2,
          small: 6,
          medium: 10,
          large: 14,
          extraLarge: 24,
        ),
      ),
      type: palette.type.copyWith(
        overrides: const {
          ExpressiveTextRole.display: TextStyle(fontWeight: FontWeight.w300),
          ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w300),
          ExpressiveTextRole.body: TextStyle(height: 1.6),
        },
      ),
    );
```
