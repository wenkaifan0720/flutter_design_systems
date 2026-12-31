# Default, how Retro Desktop looks without a preset

A design system for Flutter that looks like a desktop of the late 1990s: grey windows, striped title bars, thin bevels and a pixel typeface.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `RetroDesktopApp` the settings that `main` gives it.

```dart
// Retro Desktop as it ships.
// Add the package first: flutter pub add retro_desktop_ui
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

RetroDesktopThemeData themeFor(Brightness brightness) =>
    RetroDesktopThemeData.classic(brightness);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
