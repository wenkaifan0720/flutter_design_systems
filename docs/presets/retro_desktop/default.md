# Default, a preset of Retro Desktop

Retro Desktop for Flutter: the pixel-era desktop of square windows, one-pixel bevels and striped title bars, in two appearances, in light and dark mode, in your colours.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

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
