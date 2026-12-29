# Default, a preset of Adobe Spectrum

Flutter controls after Adobe's Spectrum 2: grey frames round white panels, black headings, pills that decide and boxes that work. Not affiliated with or endorsed by Adobe.

- Design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md)
- Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `SpectrumApp`.

```dart
// Adobe Spectrum as it ships.
// Add the package first: flutter pub add spectrum_ui
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
```
