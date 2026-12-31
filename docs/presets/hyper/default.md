# Default, how HyperOS looks without a preset

A design system for Flutter based on HyperOS 4: white groups on pale grey, one blue, and large titles that shrink into the bar. Not affiliated with or endorsed by Xiaomi.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `HyperApp` the settings that `main` gives it.

```dart
// HyperOS as it ships.
// Add the package first: flutter pub add hyper_design_ui
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: HyperThemeData.light(),
    darkTheme: HyperThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
