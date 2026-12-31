# Default, how Cyberpunk looks without a preset

A cyberpunk design system for Flutter: flat boxes with their corners cut off, thin cyan lines, narrow capitals and one block of yellow.

- Design system: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md)
- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CyberdeckApp` the settings that `main` gives it.

```dart
// Cyberpunk as it ships.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    CyberdeckThemeData.fromPalette(
      CyberdeckThemeData.defaultPalette,
      brightness,
    );

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
