# Default, how Appliance looks without a preset

A design system for Flutter that looks like a household appliance: warm plastic, buttons that go down, small lamps and displays behind glass.

- Design system: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md)
- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ApplianceApp` the settings that `main` gives it.

```dart
// Appliance as it ships.
// Add the package first: flutter pub add appliance_ui
import 'package:appliance_ui/appliance_ui.dart';

ApplianceThemeData themeFor(Brightness brightness) =>
    ApplianceThemeData.fromPalette(
      ApplianceThemeData.defaultPalette,
      brightness,
    );

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
