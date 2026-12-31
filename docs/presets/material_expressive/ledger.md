# Ledger, a preset of Material 3 Expressive

For work: small corners, thin outlines on cards and rows, less space between rows and calm animations.

- Design system: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md)
- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`

## What it changes

- Scheme variant: Tonal spot → Fidelity
- Contrast: Standard → Medium
- Corner radius: 12 px → 8 px
- Control size: Standard → A little closer
- Motion scheme: Expressive → Standard

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ExpressiveApp` the settings that `main` gives it.

```dart
// Ledger, a preset of Material 3 Expressive.
// Add the package first: flutter pub add material_expressive_ui
import 'package:material_expressive_ui/material_expressive_ui.dart';

ExpressiveThemeData themeFor(Brightness brightness) =>
    ledgerStyle(ledgerColors(brightness));

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Ledger's colours: a steel-blue seed kept at its own chroma (fidelity) at
/// medium contrast.
ExpressiveThemeData ledgerColors(Brightness brightness) =>
    ExpressiveThemeData.from(
      seed: const Color(0xFF3F6E8C),
      brightness: brightness,
      variant: ExpressiveSchemeVariant.fidelity,
      contrastLevel: .5,
    );

/// Ledger, a quiet working tool: small corners, one density step closer,
/// standard motion, semibold titles and tracked labels, and
/// cards and list rows outlined in a hairline of the palette's outline
/// variant.
ExpressiveThemeData ledgerStyle(ExpressiveThemeData palette) {
  final hairline = ExpressiveComponentThemeData(
    side: WidgetStatePropertyAll(
      BorderSide(color: palette.colors.outlineVariant),
    ),
  );
  return palette.copyWith(
    motion: const ExpressiveMotion(scheme: ExpressiveMotionScheme.standard),
    density: ExpressiveDensity.comfortable,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 4,
        medium: 8,
        large: 12,
        extraLarge: 20,
      ),
    ),
    type: palette.type.copyWith(
      overrides: const {
        ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w600),
        ExpressiveTextRole.label: TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: .2,
        ),
      },
    ),
    cardTheme: hairline,
    listTileTheme: hairline,
  );
}
```
