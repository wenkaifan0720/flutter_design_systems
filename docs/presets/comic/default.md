# Default, how Comic looks without a preset

A design system for Flutter drawn as a printed comic: panels in black outlines, hand lettering, speech balloons and dots for shade.

- Design system: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md)
- Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ComicApp` the settings that `main` gives it.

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
