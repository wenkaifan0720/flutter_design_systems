# Default, how Terminal looks without a preset

A design system for Flutter that looks like a program in a terminal: one typeface on a grid, frames drawn with lines and buttons in brackets.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `TermApp` the settings that `main` gives it.

```dart
// Terminal as it ships.
// Add the package first: flutter pub add terminal_ui
import 'package:terminal_ui/terminal_ui.dart';

TermThemeData themeFor(Brightness brightness) =>
    TermThemeData.fromPalette(TermThemeData.defaultPalette, brightness);

void main() => runApp(
  TermApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
