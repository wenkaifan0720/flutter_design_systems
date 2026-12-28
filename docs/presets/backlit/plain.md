# Plain, a preset of Backlit

The lamps switched off: the same parts with no light behind them.

- Look: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md)
- Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`

## What it changes

- Light: 100% → 0%

## Its code

It runs as it is; give its theme to the `BacklitApp` of your app.

```dart
// Plain, a preset of Backlit.
// Add the package first: flutter pub add backlit_ui
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(effects: BacklitEffects.plain),
    darkTheme: BacklitThemeData.dark(effects: BacklitEffects.plain),
    home: const Center(child: Text('Hello')),
  ),
);
```
