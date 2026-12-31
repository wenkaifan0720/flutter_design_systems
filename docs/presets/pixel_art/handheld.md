# Handheld, a preset of Pixel

The four greens of an old handheld console, with flat windows.

- Design system: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md)
- Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`

## What it changes

- Shading: bands and bevels → on buttons only
- Page colour: #efe6cf → #9bbc0f
- Main colour: #4660e6 → #1f4d1f

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `PixelApp` the settings that `main` gives it.

```dart
// Handheld, a preset of Pixel.
// Add the package first: flutter pub add pixel_art_ui
import 'package:pixel_art_ui/pixel_art_ui.dart';

PixelThemeData themeFor(Brightness brightness) =>
    handheldStyle(handheldColors(brightness));

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Handheld: keys on their bands and flat windows. What makes it a handheld
/// console is its colours, [handheldColors].
PixelThemeData handheldStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, effects: PixelEffects.quiet);

/// Handheld's four greens, in every step of every ramp. Where a part is lit
/// or pressed it takes the next of them.
PixelColors handheldColors(Brightness brightness) {
  const palest = Color(0xFFC8D67A), pale = Color(0xFF9BBC0F);
  const deep = Color(0xFF1F4D1F), deepest = Color(0xFF0F380F);
  final light = brightness == Brightness.light;
  final edge = light ? deepest : pale;
  PixelRamp ramp(Color face, Color lit, Color shade, Color band, Color words) =>
      PixelRamp(
        light: lit,
        face: face,
        shade: shade,
        band: band,
        edge: edge,
        onFace: words,
      );
  final strong = light
      ? ramp(deep, deepest, deepest, deepest, palest)
      : ramp(pale, palest, pale, deep, deepest);
  return PixelColors.from(
    brightness: brightness,
    background: light ? pale : deepest,
    surface: light ? palest : deep,
    edge: edge,
    text: light ? deepest : palest,
    textMuted: light ? deep : pale,
    fill: light ? deepest : pale,
    onFill: light ? palest : deepest,
    focus: light ? deepest : palest,
    danger: light ? deepest : palest,
    success: light ? deep : pale,
    warning: light ? deep : pale,
    info: light ? deep : pale,
  ).copyWith(
    shadow: light ? deep : deepest,
    selection: light ? pale : deep,
    surface: light
        ? ramp(palest, pale, pale, pale, deepest)
        : ramp(deep, deepest, deepest, deepest, palest),
    well: light
        ? ramp(palest, palest, pale, pale, deepest)
        : ramp(deepest, deepest, deepest, deepest, palest),
    key: light
        ? ramp(palest, pale, pale, pale, deepest)
        : ramp(deep, deepest, deepest, deepest, palest),
    fill: strong,
    success: strong,
    warning: strong,
    info: strong,
    danger: light
        ? ramp(deepest, deep, deepest, deepest, palest)
        : ramp(palest, pale, pale, deep, deepest),
  );
}
```
