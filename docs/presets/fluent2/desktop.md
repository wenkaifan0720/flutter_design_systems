# Desktop, a preset of Fluent

Like a Windows app: the Windows typeface, a deeper blue, smaller corners and compact controls.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## What it changes

- Control size: Standard → Compact
- Typeface: Fluent2 Text → Segoe UI Variable Text
- Based on: Fluent on the web → Windows

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `Fluent2App` the settings that `main` gives it.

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
