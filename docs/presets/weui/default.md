# Default, a preset of WeUI

An independent Flutter version of WeUI, the open-source design system of WeChat's pages and mini programs, in light and dark. Not affiliated with or endorsed by Tencent.

- Design system: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md)
- Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `WeApp`.

```dart
// WeUI as it ships.
// Add the package first: flutter pub add we_design_ui
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
