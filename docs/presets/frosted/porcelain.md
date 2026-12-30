# Porcelain, a preset of Frosted Glass

Solid panes on a plain ground, in porcelain blue, corners half as round, square-cut checks and switch, edged fields and chips, the chosen row in the accent's tint: glass where it helps, none where it doesn't.

- Design system: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md)
- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`

## What it changes

- Corners: 12 px → 6 px
- Behind it: light → one colour
- Panes: clear → solid

## Its code

It runs as it is; in an app of your own, give the same settings to `FrostedApp`.

```dart
// Porcelain, a preset of Frosted Glass.
// Add the package first: flutter pub add frosted_ui
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

FrostedThemeData themeFor(Brightness brightness) =>
    porcelainStyle(porcelainPalette(brightness));

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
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

/// Porcelain's palette: the cobalt of painted porcelain, lighter in dark mode.
FrostedThemeData porcelainPalette(Brightness brightness) =>
    FrostedThemeData.from(
      accent: brightness == Brightness.dark
          ? const Color(0xFF8AAAF0)
          : const Color(0xFF2350A8),
      brightness: brightness,
      id: 'porcelain',
    );

/// Porcelain: solid panes (`opaqueMaterials`) on a plain ground, corners
/// half as round, square-cut checks and switch, controls 44 tall, chips and
/// fields edged in the hairline's ink, the chosen row in the accent's subtle
/// tint, its words in the accent's ink.
FrostedThemeData porcelainStyle(FrostedThemeData base) => base.copyWith(
  opaqueMaterials: true,
  backdrop: const FrostedBackdrop.plain(),
  shapeScheme: _corners(0.5),
  components: _parts(
    _chosenTint(base),
    mark: 22,
    track: const Size(44, 24),
    check: RawCorner.small,
    toggle: RawCorner.medium,
    height: 44,
    edge: BorderSide(color: base.colorScheme.border),
  ),
);
```
