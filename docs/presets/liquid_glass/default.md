# Default, how Liquid Glass looks without a preset

A design system for Flutter in the style of Apple's Liquid Glass: controls of glass that bend and blur the page under them. Not affiliated with or endorsed by Apple.

- Design system: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md)
- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlassApp` the settings that `main` gives it.

```dart
// Liquid Glass as it ships.
// Add the package first: flutter pub add liquid_glass_design_ui
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(const GlassApp(home: Center(child: Text('Hello'))));
}
```
