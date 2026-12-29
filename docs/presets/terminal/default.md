# Default, a preset of Terminal

Terminal widgets for Flutter: an app drawn on a character grid, with box-drawn panes, bracketed buttons, inverse selection and keys beside every action.

- Design system: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md)
- Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `TermApp`.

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
