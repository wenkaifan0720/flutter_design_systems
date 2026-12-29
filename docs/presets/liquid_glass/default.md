# Default, a preset of Liquid Glass

A glass surface for Flutter that bends, scatters and lights the page behind it. An independent package, not affiliated with or endorsed by Apple.

- Design system: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md)
- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `GlassApp`.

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
