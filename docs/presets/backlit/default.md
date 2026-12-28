# Default, a preset of Backlit

Flutter controls lit from behind: panels in front of a wall with a lamp behind them, and openings in the wall with the light inside. Dark and light, for phone, web and desktop.

- Look: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md)
- Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`

## Its code

It runs as it is; give its theme to the `BacklitApp` of your app.

```dart
// Backlit as it ships.
// Add the package first: flutter pub add backlit_ui
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
