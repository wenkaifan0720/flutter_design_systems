# Desktop, a preset of Fluent

At home on Windows: its own typeface, a deeper blue, tighter corners and compact controls.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## What it changes

- Corners: 6 px → 4 px
- Controls: standard → compact
- Type: Fluent2 Text → Segoe UI Variable Text
- Follows: Fluent on the web → Windows

## Its code

It runs as it is; in an app of your own, give the same settings to `Fluent2App`.

```dart
// Desktop, a preset of Fluent.
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) => desktopTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Desktop: an app at home on the desktop. The desktop flavour (its ground,
/// its corners, 4 in the page and 8 on what floats, and its controls'
/// measures), a deeper blue, compact controls and a solid material where
/// acrylic would blur.
Fluent2ThemeData desktopTheme(Brightness brightness) => Fluent2ThemeData.from(
  brand: const Color(0xFF0067C0),
  brightness: brightness,
  id: 'desktop',
  flavor: Fluent2Flavor.windows,
  density: Fluent2Density.compact,
).copyWith(solidAcrylic: true);
```
