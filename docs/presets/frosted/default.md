# Default, a preset of Frosted Glass

Frosted Glass for Flutter: translucent panels with bright edges over a softly coloured background, and one solid button for the main action, in light and dark mode.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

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
