# Default, a preset of HyperOS

Flutter controls in white groups on pale grey, with one blue, large quiet titles and cards that give way under a finger.

- Design system: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md)
- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `HyperApp`.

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
