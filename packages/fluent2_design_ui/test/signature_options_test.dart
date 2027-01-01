// Each signature option of Fluent 2's on a handful of parts, by day and by
// night. Motion (Fluent2MotionTokens.none) moves nothing a still frame shows;
// the presets carry it.

import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

typedef _Option = ({
  String id,
  Fluent2ThemeData Function(Fluent2ThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'device_windows',
    apply: (t) => t.copyWith(device: Fluent2Device.windows),
  ),
  (
    id: 'brand_green',
    apply: (t) => Fluent2ThemeData.from(
      brand: const Color(0xFF0A7D4F),
      brightness: t.brightness,
    ),
  ),
  (id: 'corners_none', apply: (t) => t.copyWith(shapeScheme: _corners(0))),
  (id: 'corners_x2', apply: (t) => t.copyWith(shapeScheme: _corners(2))),
  (
    id: 'corners_smooth_x1.5',
    apply: (t) => t.copyWith(
      shapeScheme: _corners(1.5, style: RawCornerStyle.continuous),
    ),
  ),
  (
    id: 'corners_bevel_x2',
    apply: (t) =>
        t.copyWith(shapeScheme: _corners(2, style: RawCornerStyle.bevel)),
  ),
  (
    id: 'strokes_heavy',
    apply: (t) => t.copyWith(
      strokes: const Fluent2Strokes(thin: 2, thick: 3, thicker: 4, thickest: 5),
    ),
  ),
  (id: 'shadows_flat', apply: (t) => t.copyWith(shadows: Fluent2Shadows.flat)),
  (
    id: 'shadows_deep',
    apply: (t) => t.copyWith(
      shadows: Fluent2Shadows.of(
        const Color(0x29000000),
        const Color(0x47000000),
      ),
    ),
  ),
  (
    id: 'type_ramp_x1.125',
    apply: (t) => t.copyWith(
      typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125),
    ),
  ),
  (
    id: 'type_ramp_13',
    apply: (t) => t.copyWith(
      typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 13 / 14),
    ),
  ),
  (
    id: 'spacing_x1.5',
    apply: (t) => t.copyWith(spacing: Fluent2SpacingRamp.standard.scaled(1.5)),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: Fluent2Density.compact),
  ),
  (
    id: 'density_roomy',
    apply: (t) =>
        t.copyWith(density: const Fluent2Density(horizontal: 1, vertical: 1)),
  ),
  (
    id: 'icon_fill_always',
    apply: (t) => t.copyWith(iconFill: Fluent2IconFill.always),
  ),
  (
    id: 'icon_fill_never',
    apply: (t) => t.copyWith(iconFill: Fluent2IconFill.never),
  ),
  (id: 'acrylic_solid', apply: (t) => t.copyWith(solidAcrylic: true)),
  (
    id: 'acrylic_tinted',
    apply: (t) => t.copyWith(
      acrylic: t.acrylic.copyWith(
        tint: t.colors.brandBackground2,
        tintOpacity: 0.9,
      ),
    ),
  ),
];

void main() {
  test('every option changes the theme', () {
    for (final b in Brightness.values) {
      final own = Fluent2ThemeData.lapis(b);
      for (final o in _options.skip(1)) {
        expect(o.apply(own), isNot(own), reason: o.id);
      }
    }
  });
}
