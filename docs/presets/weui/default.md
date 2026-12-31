# Default, how WeUI looks without a preset

A design system for Flutter based on WeUI, that of WeChat's mini programs: white rows on pale grey and one green button. Not affiliated with or endorsed by Tencent.

- Design system: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md)
- Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `WeApp` the settings that `main` gives it.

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
