# Care mode, a preset of WeUI

WeUI’s care mode: stronger colours and heavier words, for people who read with difficulty.

- Design system: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md)
- Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `WeApp`.

```dart
// Care mode, a preset of WeUI.
// Add the package first: flutter pub add we_design_ui
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(care: true),
    darkTheme: WeThemeData.dark(care: true),
    home: const Center(child: Text('Hello')),
  ),
);
```
