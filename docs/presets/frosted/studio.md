# Studio, a preset of Frosted Glass

A work tool: a plain ground, faint light, compact controls 36 tall, small square checks, tighter corners, one typeface, quick motion, tinted chosen rows.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## What it changes

- Corners: 12 px → 9 px
- Glass: regular → thin
- Behind it: light → one colour
- Controls: standard → compact
- Headings: Bricolage Grotesque → DM Sans

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

```dart
// Studio, a preset of Frosted Glass.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    studioStyle(quartzPalette(brightness));

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Quartz: indigo.
FrostedThemeData quartzPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF5B50E6),
  brightness: brightness,
  id: 'quartz',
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

/// Studio: a plain ground with the washes at 0.4, thin glass, compact
/// controls 36 tall with small square checks (18) and a small switch,
/// corners at three quarters, the heads in the text face, quicker motion,
/// and the chosen row in the accent's subtle tint, as a desktop sidebar
/// marks it, its words in the accent's ink.
FrostedThemeData studioStyle(FrostedThemeData base) => base.copyWith(
  components: _parts(
    _chosenTint(base),
    mark: 18,
    track: const Size(36, 20),
    check: RawCorner.extraSmall,
    height: 36,
  ),
  backdrop: const FrostedBackdrop.plain(),
  lights: base.lights.copyWith(strength: 0.4),
  thickness: FrostedGlassThickness.thin,
  density: FrostedDensity.compact,
  shapeScheme: _corners(0.75, extraSmall: 4),
  displayTypeface: FrostedThemeData.defaultTypeface,
  motion: const FrostedMotion(
    fast: Duration(milliseconds: 90),
    base: Duration(milliseconds: 150),
    slow: Duration(milliseconds: 240),
  ),
);
```
