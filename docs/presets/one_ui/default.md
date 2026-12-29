# Default, a preset of One UI

Flutter controls for one hand: a page rests with its name in an empty upper third, white groups on pale grey stand below, and round buttons float over them.

- Design system: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md)
- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `OneApp`.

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
