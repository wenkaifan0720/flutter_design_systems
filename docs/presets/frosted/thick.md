# Thick glass, a preset of Frosted Glass

Heavy, frosted panes with a fine grain, a soft rim, moulded corners and checks, tall controls lifted deeper: calm and tactile.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## What it changes

- Corners: 12 px → 15 px
- Glass: regular → thick
- Grain: 0% → 10%
- Rim: 100% → 60%

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

```dart
// Thick glass, a preset of Frosted Glass.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    thickGlassStyle(jadePalette(brightness));

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Jade: green.
FrostedThemeData jadePalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF00834A),
  brightness: brightness,
  id: 'jade',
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

/// Thick glass: heavy frost with a fine grain, a softer, wider rim and
/// continuous corners a quarter larger, as a moulded pane's, moulded checks
/// (26), controls 52 tall lifted deeper (depth 1.6), and the chosen row in
/// the accent's subtle tint, its words in the accent's ink.
FrostedThemeData thickGlassStyle(FrostedThemeData base) => base.copyWith(
  components: _parts(
    _chosenTint(base),
    mark: 26,
    track: const Size(50, 28),
    check: RawCorner.extraSmall,
    height: 52,
    depth: 1.6,
  ),
  thickness: FrostedGlassThickness.thick,
  grain: FrostedGrain.fine,
  rim: const FrostedRim(width: 1.5, strength: 0.6),
  shapeScheme: _corners(1.25, extraSmall: 9, style: RawCornerStyle.continuous),
);
```
