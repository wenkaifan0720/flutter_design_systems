# Console, a preset of Minimal

A terminal of a tool: cyan on slate, Geist Mono for every word, square corners, 28 px controls, 14 px checks and cards set into the page.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Cards: outlined → set in
- Corners: 8 px → square
- Type: Geist → Geist Mono
- Headings: Geist → Geist Mono
- Controls: standard → compact
- Icon lines: 1.8 px → 1.5 px

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Console, a preset of Minimal.
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    consoleStyle(consoleColors(brightness));

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Console's colours: cyan on slate greys.
MinimalThemeData consoleColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF0891B2),
  neutral: const Color(0xFF64748B),
  brightness: brightness,
);

/// Console, a terminal of a tool: Geist Mono for every word, square corners
/// (chips and segments too), two density steps closer (28 px controls),
/// 14 px checks, a 28 × 16 switch, tight buttons, the finer icon cut and
/// cards set into the page.
MinimalThemeData consoleStyle(MinimalThemeData palette) {
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(14)),
  );
  const button = MinimalStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
  return palette.copyWith(
    typeface: const MinimalTypeface(sans: MinimalTypeface.geistMono),
    density: MinimalDensity.compact,
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    cardTreatment: MinimalCardTreatment.inset,
    iconStroke: 1.5,
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button,
      ghostButton: button,
      destructiveButton: button,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(28, 16)),
      ),
    ),
  );
}
```
