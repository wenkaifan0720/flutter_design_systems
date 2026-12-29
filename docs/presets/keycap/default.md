# Default, a preset of Keycap

Flutter controls drawn as mechanical keyboard keycaps: sculpted keys that travel when pressed, latching choices and wells, in Keycap's classic colours or your own.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `KeycapApp`.

```dart
// Keycap as it ships.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    KeycapThemeData.of(brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
