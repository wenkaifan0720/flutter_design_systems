# White, a preset of IBM Carbon

IBM Carbon for Flutter, an independent implementation of IBM's Carbon Design System: its four themes, layers, IBM Plex type, icons, sizes, focus and components.

- Look: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md)
- Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`

## Its code

It runs as it is; give its theme to the `CarbonApp` of your app.

```dart
// IBM Carbon as it ships.
// Add the package first: flutter pub add carbon_ui
import 'package:carbon_ui/carbon_ui.dart';

CarbonThemeData themeFor(Brightness brightness) =>
    CarbonThemeData(colors: CarbonColors.of(brightness));

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
