# Default, a preset of Studio

Flutter controls for audio and media apps, with brushed studio panels, dimmable readouts, faders, transport keys, and coordinated light and dark themes.

- Design system: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md)
- Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `StudioApp`.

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
