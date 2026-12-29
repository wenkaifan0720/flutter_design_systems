# Cushion, a preset of Claymorphism

A stitched cushion: a crisp seam along the top and the bottom of every piece, a wide soft shadow under it, very round corners and pale colours with dark words.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- After: [1st-Pouf](https://1st-pouf.worksonmy.dev), MIT
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## What it changes

- Corners: 16 px → 22 px
- Relief: 100% → 60%
- Shadow: 100% → 80%
- Light from: the corner → the top

## Its code

It runs as it is; in an app of your own, give the same settings to `ClayApp`.

```dart
// Cushion, a preset of Claymorphism after 1st-Pouf (MIT).
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    cushionStyle(cushionColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Cushion: light from the top, and where other clay has a soft edge a crisp
/// one, the light above and the shade below like a cushion's seam, over a
/// wide soft shadow. Very round corners and matte pieces.
ClayThemeData cushionStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 0.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(1.35),
  ),
  light: ClayLight.top,
  relief: const ClayRelief(
    light: 0.9,
    shade: 1.4,
    shadow: 0.8,
    softness: 2.4,
    edgeSoftness: 0,
  ),
);

/// Cushion's colours: a mint key on a pale mint ground.
ClayColors cushionColors(Brightness brightness) => _stuffed(
  brightness,
  accent: const Color(0xFF9BE3C0),
  words: const Color(0xFF1F4637),
  wordsQuiet: const Color(0xFF476B5D),
  ground: const Color(0xFFE4F6ED),
  seam: const Color(0xFF3F9170),
  well: const Color(0xFFD2ECDF),
  darkGround: const Color(0xFF101815),
  darkPiece: const Color(0xFF1E2A25),
  darkWell: const Color(0xFF0B110F),
);

/// White pieces on [ground] with dark [words], also on the pale [accent].
ClayColors _stuffed(
  Brightness brightness, {
  required Color accent,
  required Color words,
  required Color wordsQuiet,
  required Color ground,
  required Color seam,
  required Color well,
  required Color darkGround,
  required Color darkPiece,
  required Color darkWell,
}) {
  final dark = brightness == Brightness.dark;
  final colors = ClayThemeData.from(
    accent: accent,
    brightness: brightness,
  ).colors.copyWith(onAccent: words);
  return dark
      ? colors.copyWith(
          background: darkGround,
          backgroundShade: const Color(0xFF000000),
          clay: darkPiece,
          clayShade: const Color(0xFF000000),
          well: darkWell,
          textSecondary: Color.lerp(accent, const Color(0xFFBDBDBD), 0.6),
          accentText: accent,
        )
      : colors.copyWith(
          background: ground,
          backgroundShade: seam,
          clay: const Color(0xFFFFFFFF),
          clayShade: Color.lerp(seam, words, 0.2),
          well: well,
          text: words,
          textSecondary: wordsQuiet,
        );
}
```
