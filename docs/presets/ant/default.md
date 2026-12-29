# Default, a preset of Ant Design

An independent Flutter version of the open-source Ant Design: its parts for the computer and for the phone, light, dark and compact. Not affiliated with or endorsed by Ant Group.

- Design system: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md)
- Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `AntApp`.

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
