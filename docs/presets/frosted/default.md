# Default, how Frosted Glass looks without a preset

A glassmorphic design system for Flutter: panels of frosted glass with bright edges over a softly coloured background, and one solid button.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `FrostedApp` the settings that `main` gives it.

```dart
// Frosted Glass as it ships.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    FrostedThemeData.opal(brightness);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
