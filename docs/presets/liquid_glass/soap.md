# Soap bubble, a preset of Liquid Glass

Thin and clear, with a film’s colours along the rim while it is pressed.

- Design system: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md)
- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`

## What it changes

- Bends the page: 100% → 25%
- Blurs the page: 100% → 45%
- Shadow: 100% → 20%
- Rim: a fine bright line → a film’s colours when pressed
- Under a finger: stretches → swings past its place, once

## Its code

It runs as it is; in an app of your own, give the same settings to `GlassApp`.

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
