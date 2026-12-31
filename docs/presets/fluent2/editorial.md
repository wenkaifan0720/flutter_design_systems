# Editorial, a preset of Fluent

For long texts: larger letters, more space, smooth corners and a deep red.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## What it changes

- Corner radius: 4 px → 6 px
- Filled icons: When selected → Never

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Fluent2App` the settings that `main` gives it.

```dart
// Editorial, a preset of Fluent.
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) => editorialTheme(brightness);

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

/// Editorial: long reading. A larger ramp with heavier titles, airy
/// spacing, smooth corners a half again as round, a flat page, the chosen
/// row in a red tint and regular icons, in a deep red. Give it a serif
/// face of your own through `typeface:`.
Fluent2ThemeData editorialTheme(Brightness brightness) {
  final ramp = Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125);
  TextStyle heavier(TextStyle s) =>
      s.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.25);
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFFA4262C),
    brightness: brightness,
    id: 'editorial',
    shapeScheme: _corners(1.5, style: RawCornerStyle.continuous),
    typeRamp: ramp.copyWith(
      subtitle1: heavier(ramp.subtitle1),
      title3: heavier(ramp.title3),
      title2: heavier(ramp.title2),
      title1: heavier(ramp.title1),
      largeTitle: heavier(ramp.largeTitle),
      display: heavier(ramp.display),
    ),
  );
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.5),
    shadows: Fluent2Shadows.flat,
    iconFill: Fluent2IconFill.never,
    components: _chosenRows(base.colors),
  );
}
```
