# Default, how Keycap looks without a preset

A design system for Flutter that looks like a mechanical keyboard: keys that go down when pressed, in a case with recesses for lists and fields.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `KeycapApp` the settings that `main` gives it.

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
