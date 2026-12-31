# Default, how One UI looks without a preset

A design system for Flutter based on One UI 9, made for one hand: large titles above, white groups within reach of the thumb. Not affiliated with or endorsed by Samsung.

- Design system: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md)
- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `OneApp` the settings that `main` gives it.

```dart
// One UI as it ships.
// Add the package first: flutter pub add one_design_ui
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(),
    darkTheme: OneThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
