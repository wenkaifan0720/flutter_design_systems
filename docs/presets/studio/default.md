# Default, how Studio looks without a preset

A design system for Flutter that looks like recording gear: brushed metal, lit buttons, faders, knobs, level meters and numbers behind glass.

- Design system: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md)
- Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `StudioApp` the settings that `main` gives it.

```dart
// Studio as it ships.
// Add the package first: flutter pub add studio_ui
import 'package:studio_ui/studio_ui.dart';

StudioThemeData themeFor(Brightness brightness) =>
    StudioThemeData.anodised(brightness);

void main() => runApp(
  StudioApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
