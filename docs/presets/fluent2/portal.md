# Brand portal, a preset of Fluent

A customer’s portal in the brand’s green: corners twice as round, roomy controls and filled icons.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## What it changes

- Corners: 6 px → 12 px
- Controls: standard → roomy
- Filled icons: when chosen → always

## Its code

It runs as it is; in an app of your own, give the same settings to `Fluent2App`.

```dart
// Brand portal, a preset of Fluent.
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) => portalTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Fluent's own corners times [factor], in [style]; at 0 the round ends of
/// segments and badges are square too.
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style, fullMaxRadius: factor == 0 ? 0 : null),
);

/// The chosen row in the brand's tint, its title in the brand's ink, so it
/// reads apart from its neighbours at a glance in light and dark mode.
Fluent2ComponentThemes _chosenRows(Fluent2Colors c) => Fluent2ComponentThemes(
  listItem: Fluent2Style(
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => !s.contains(WidgetState.selected)
          ? null
          : s.contains(WidgetState.pressed)
          ? c.brandBackground2Pressed
          : s.contains(WidgetState.hovered)
          ? c.brandBackground2Hover
          : c.brandBackground2,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.brandForeground1 : null,
    ),
  ),
);

/// Brand portal: a customer-facing site in the brand's green. Corners twice
/// as round, roomier controls and spacing, deeper shadows tinted with the
/// brand, the chosen row in a green tint, filled icons throughout and an
/// acrylic tinted green.
Fluent2ThemeData portalTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF0A7D4F),
    brightness: brightness,
    id: 'portal',
    density: const Fluent2Density(horizontal: 1, vertical: 1),
    shapeScheme: _corners(2),
  );
  final brand = base.colors.brandBackground;
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.25),
    shadows: Fluent2Shadows.of(
      brand.withValues(alpha: 0.16),
      brand.withValues(alpha: 0.28),
    ),
    components: _chosenRows(base.colors),
    iconFill: Fluent2IconFill.always,
    acrylic: base.acrylic.copyWith(
      tint: base.colors.brandBackground2,
      tintOpacity: 0.6,
    ),
  );
}
```
