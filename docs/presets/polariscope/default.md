# Default, a preset of Polariscope

Flutter controls moulded in clear plastic and seen between polarisers: stress shows as interference colours under each press, on a dark field or a light one.

- Design system: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md)
- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `PolariscopeApp`.

```dart
// Polariscope as it ships.
// Add the package first: flutter pub add polariscope_ui
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark()
    : PolariscopeThemeData.light();

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
