# Default, how Adobe Spectrum looks without a preset

A design system for Flutter based on Adobe's Spectrum 2: a grey frame round white panels, black headings and rounded buttons. Not affiliated with or endorsed by Adobe.

- Design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md)
- Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SpectrumApp` the settings that `main` gives it.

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
