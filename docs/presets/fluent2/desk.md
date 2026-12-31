# Data desk, a preset of Fluent

For work with tables all day: indigo, compact controls, small corners, a flat page and no animation.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## What it changes

- Corner radius: 4 px → 2 px
- Control size: standard → compact
- Filled icons: when selected → never
- Motion: on → none

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Fluent2App` the settings that `main` gives it.

```dart
// Data desk, a preset of Fluent.
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) => deskTheme(brightness);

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

/// Data desk: dense tables and dashboards. Indigo, compact controls on a
/// smaller ramp, corners half as round, a flat page (no shadows, a solid
/// material), the chosen row in an indigo tint, regular icons only and no
/// motion. Give its figures a mono face of your own through
/// `monoTypeface:`.
Fluent2ThemeData deskTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF5B5FC7),
    brightness: brightness,
    id: 'desk',
    density: Fluent2Density.compact,
    shapeScheme: _corners(0.5),
    typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 13 / 14),
  );
  return base.copyWith(
    components: _chosenRows(base.colors),
    shadows: Fluent2Shadows.flat,
    solidAcrylic: true,
    iconFill: Fluent2IconFill.never,
    motion: Fluent2MotionTokens.none,
  );
}
```
