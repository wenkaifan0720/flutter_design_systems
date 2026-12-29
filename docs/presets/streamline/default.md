# Default, a preset of Streamline

Flutter controls in 1930s-50s streamline chrome: polished bezels, enamel panels and cast catalin keys that travel when pressed, in light mode and a Space-age dark mode.

- Design system: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md)
- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `StreamlineApp`.

```dart
// Streamline as it ships.
// Add the package first: flutter pub add streamline_ui
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? StreamlineThemeData.dark()
    : StreamlineThemeData.light();

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
