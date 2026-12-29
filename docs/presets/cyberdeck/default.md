# Default, a preset of Cyberpunk

Cyberpunk for Flutter: controls cut like a cyberdeck, flat boxes with 45° chamfered corners, condensed capitals and corner-pip focus, dark first, in its palette or yours.

- Design system: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md)
- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `CyberdeckApp`.

```dart
// Cyberpunk as it ships.
// Add the package first: flutter pub add cyberdeck_ui
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

CyberdeckThemeData themeFor(Brightness brightness) =>
    CyberdeckThemeData.fromPalette(
      CyberdeckThemeData.defaultPalette,
      brightness,
    );

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);
```
