// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's theme: its own names, and the pieces every design system holds as
/// ui_core's types, each lerped with the theme and open to an app.
class InkTheme {
  const InkTheme({
    this.shapes = const RawShapeScheme(),
    this.glyphs = RawGlyphs.empty,
    this.body = const RawTypeface(family: 'Inter', capHeight: 0.728),
    this.press = const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
    this.targets = RawTapTargets.fallback,
    this.density = RawDensity.standard,
    this.spacing = RawSpacing.fallback,
    this.extensions = RawThemeExtensions.empty,
  });

  final RawShapeScheme shapes;
  final RawGlyphs glyphs;
  final RawTypeface body;
  final RawMotion press;
  final RawTapTargets targets;
  final RawDensity density;
  final RawSpacing spacing;
  final RawThemeExtensions extensions;

  static InkTheme lerp(InkTheme a, InkTheme b, double t) => InkTheme(
    shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
    glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
    body: RawTypeface.lerp(a.body, b.body, t),
    press: RawMotion.lerp(a.press, b.press, t) ?? b.press,
    targets: RawTapTargets.lerp(a.targets, b.targets, t),
    density: RawDensity.lerp(a.density, b.density, t),
    spacing: RawSpacing.lerp(a.spacing, b.spacing, t),
    extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
  );

  /// What ui_core's parts read from the tree: the typefaces' cap heights,
  /// the minimum tap targets and the spacing grid.
  Widget wrap(Widget child) => RawTypefaceScope(
    typefaces: [body],
    child: RawTapTargetScope(
      targets: targets,
      child: RawSpacingScope(spacing: spacing, child: child),
    ),
  );
}

/// A preset is code an app copies: Ink's quiet preset, written out.
const inkQuiet = InkTheme(
  shapes: RawShapeScheme(corners: RawCornerScale(medium: 4), stroke: 1),
  press: RawMotion.timed(duration: Duration(milliseconds: 120)),
  density: RawDensity.compact,
);
