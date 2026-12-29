# Default, a preset of Comic

A Flutter design system drawn as a printed comic page: inked panels, speech balloons and Ben-Day dots in flat inks, every change of state a quick cut or pop.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `ComicApp`.

```dart
// Comic as it ships.
// Add the package first: flutter pub add comic_ui
import 'package:comic_ui/comic_ui.dart';

ComicThemeData themeFor(Brightness brightness) =>
    ComicThemeData.fromPalette(ComicThemeData.defaultPalette, brightness);

void main() => runApp(
  ComicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
