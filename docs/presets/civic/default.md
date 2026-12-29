# Default, a preset of Civic

A Flutter design system for public services: one thing per page, large type, a heavy yellow focus, errors said in words, answers checked before they are sent.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `CivicApp`.

```dart
// Civic as it ships.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) =>
    CivicThemeData.fromPalette(CivicThemeData.defaultPalette, brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
