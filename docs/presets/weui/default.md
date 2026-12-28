# Default, a preset of WeUI

An independent Flutter version of the open-source WeUI: white rows from edge to edge, one green button, sheets, wheels and toasts, light, dark and care mode. Not affiliated with or endorsed by Tencent.

- Look: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md)
- Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`

## Its code

It runs as it is; give its theme to the `WeApp` of your app.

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
