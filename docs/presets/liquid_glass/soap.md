# Soap bubble, a preset of Liquid Glass

Thin, clear glass, with the colours of a soap bubble along its edge while it is pressed.

- Design system: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md)
- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`

## What it changes

- Bends the page: 100% → 25%
- Blurs the page: 100% → 45%
- Shadow: 100% → 20%
- Rim: A fine bright line → A film’s colours when pressed
- Under a finger: Stretches → Swings past its place, once

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlassApp` the settings that `main` gives it.

```dart
// Soap bubble, a preset of Liquid Glass.
// Add the package first: flutter pub add liquid_glass_design_ui
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    const GlassApp(
      style: GlassStyle.soapBubble,
      home: Center(child: Text('Hello')),
    ),
  );
}
```
