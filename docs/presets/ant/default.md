# Default, how Ant Design looks without a preset

A design system for Flutter based on Ant Design: white cards on pale grey, thin lines, small text and one blue. Not affiliated with or endorsed by Ant Group.

- Design system: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md)
- Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `AntApp` the settings that `main` gives it.

```dart
// Ant Design as it ships.
// Add the package first: flutter pub add ant_design_ui
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
