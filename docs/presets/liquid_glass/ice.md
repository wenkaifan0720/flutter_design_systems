# Ice, a preset of Liquid Glass

Milky glass: nothing behind it has a sharp edge.

- Design system: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md)
- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`

## What it changes

- Bends the page: 100% → 40%
- Blurs the page: 100% → 200%
- Milkiness: 0% → 60%
- Shadow: 100% → 80%
- Rim: a fine bright line → a soft glow
- Under a finger: stretches → keeps its shape

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlassApp` the settings that `main` gives it.

```dart
// Ice, a preset of Liquid Glass.
// Add the package first: flutter pub add liquid_glass_design_ui
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    const GlassApp(
      style: GlassStyle.ice,
      home: Center(child: Text('Hello')),
    ),
  );
}
```
