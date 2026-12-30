# Wallpaper, a preset of Frosted Glass

Glass over a picture: the thickest frost and a coarse grain, the light from the upper left, roomy controls 56 tall with large choices, Bricolage throughout, rounder corners.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## What it changes

- Corners: 12 px → 15 px
- Glass: regular → thickest
- Behind it: light → a picture
- Controls: standard → roomy
- Type: DM Sans → Bricolage Grotesque
- Grain: 0% → 10%

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

```dart
// Wallpaper, a preset of Frosted Glass.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    wallpaperStyle(garnetPalette(brightness));

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Garnet: a deep red.
FrostedThemeData garnetPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC42648),
  brightness: brightness,
  id: 'garnet',
);

/// Frosted's corners times [factor], in [style]; the smallest, a checkbox's,
/// [extraSmall] where given.
RawShapeScheme _corners(
  double factor, {
  double? extraSmall,
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(extraSmall: extraSmall, style: style),
);

/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and in light mode the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): in light
    // mode with the accent's words on it, in dark mode with the plate's own
    // light ink, which reads best on the lit glass.
    chip: base.isDark
        ? null
        : FrostedStyle(foregroundColor: chosen.foregroundColor),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox's corners at the step [check] where given), the
/// switch's track at [track] (its corners at [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  RawCorner? check,
  RawCorner? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(
      fixedSize: Size.square(mark),
      corners: check == null ? null : RawCorners.all(check),
    ),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(
      fixedSize: track,
      corners: toggle == null ? null : RawCorners.all(toggle),
    ),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Wallpaper: an app's picture behind the glass (here a sweep of the
/// palette's light stands in for it: give yours with
/// `FrostedBackdrop.image(AssetImage('assets/wallpaper.jpg'))`), the
/// thickest frost with a coarse grain so words read over it, the rim lit
/// from the upper left, roomier controls 56 tall with large choices (28) and
/// a wide switch, Bricolage for every word, corners a quarter rounder and the
/// chosen row in the accent's subtle tint, its words in the accent's ink.
FrostedThemeData wallpaperStyle(FrostedThemeData base) {
  final light = base.lights;
  // In dark mode the washes glow over dark mode's ground, so words still read.
  Color wash(Color c) => base.isDark
      ? Color.alphaBlend(c.withValues(alpha: .3), base.colorScheme.background)
      : c;
  return base.copyWith(
    backdrop: FrostedBackdrop.decoration(
      BoxDecoration(
        gradient: SweepGradient(
          center: const Alignment(-0.4, -0.6),
          colors: [
            for (final c in [light.lilac, light.rose, light.peach, light.lilac])
              wash(c),
          ],
        ),
      ),
    ),
    components: _parts(
      _chosenTint(base),
      mark: 28,
      track: const Size(52, 30),
      height: 56,
    ),
    typeface: FrostedThemeData.defaultDisplayTypeface,
    thickness: FrostedGlassThickness.ultraThick,
    grain: FrostedGrain.coarse,
    rim: const FrostedRim(angle: -40),
    density: const FrostedDensity(horizontal: 1, vertical: 1),
    shapeScheme: _corners(1.25),
  );
}
```
