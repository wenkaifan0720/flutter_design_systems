# White, how IBM Carbon looks without a preset

A design system for Flutter based on IBM's Carbon: square grey surfaces, thin lines, IBM Plex, and blue buttons and links. Not affiliated with or endorsed by IBM.

- Design system: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md)
- Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CarbonApp` the settings that `main` gives it.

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
