# Ice, a preset of Liquid Glass

Milky and matt, so that nothing behind the glass keeps an edge.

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

It runs as it is; in an app of your own, give the same settings to `GlassApp`.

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
