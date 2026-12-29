# Default, a preset of Minimal

A precise, quiet design system for Flutter: hairlines, dense rows, mono tabular figures and one primary colour, in light and dark mode, in its own palette or yours.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Minimal as it ships.
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    MinimalThemeData.standard(brightness);

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
