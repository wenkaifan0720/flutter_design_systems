# Clear, a preset of Frosted Glass

The thinnest glass with a bright rim over a smooth sweep of the palette's light, glowing over the night's ground after dark, small choices and slim controls with half the lift: crisp and airy.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## What it changes

- Glass: regular → thinnest
- Behind it: light → a picture
- Rim: 100% → 160%

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

```dart
// Clear, a preset of Frosted Glass.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    clearStyle(copperPalette(brightness));

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Copper: a burnt orange.
FrostedThemeData copperPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC7470A),
  brightness: brightness,
  id: 'copper',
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

/// Clear: the thinnest glass, no grain, a bright rim, over a smooth sweep of
/// the palette's washes (in dark mode glowing over dark mode's ground: no point
/// of light shows through clear glass under words), small choices (20) and
/// a slim switch, controls 40 tall with half the lift, the chosen row in the
/// accent's subtle tint and its words in the accent's ink.
FrostedThemeData clearStyle(FrostedThemeData base) {
  final light = base.lights;
  return base.copyWith(
    components: _parts(
      _chosenTint(base),
      mark: 20,
      track: const Size(38, 22),
      height: 40,
      depth: 0.5,
    ),
    thickness: FrostedGlassThickness.ultraThin,
    rim: const FrostedRim(strength: 1.6),
    backdrop: FrostedBackdrop.decoration(
      BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            for (final c in [light.lilac, light.rose, light.peach])
              base.isDark
                  ? Color.alphaBlend(
                      c.withValues(alpha: .3),
                      base.colorScheme.background,
                    )
                  : c,
          ],
        ),
      ),
    ),
  );
}
```
