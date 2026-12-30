// Five ways to make Fluent 2 an app's own, written with the look's public
// API only (README "Make it yours"): each gives a theme in light and dark mode,
// and each leans on different signature options. Copy the one nearest your
// brand and change what you like; none is part of the package's API.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'high_contrast.dart';

/// A preset: its [name] and the theme it gives in each brightness.
class Fluent2Preset {
  /// A preset called [name], built by [theme].
  const Fluent2Preset(this.id, this.name, this.theme);

  /// A short id (`desk`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// The theme in light or dark mode.
  final Fluent2ThemeData Function(Brightness brightness) theme;
}

/// The look as it ships, then the presets.
const fluent2Presets = <Fluent2Preset>[
  Fluent2Preset('fluent2', 'Fluent 2', fluent2Theme),
  Fluent2Preset('desktop', 'Desktop', desktopTheme),
  Fluent2Preset('portal', 'Brand portal', portalTheme),
  Fluent2Preset('desk', 'Data desk', deskTheme),
  Fluent2Preset('editorial', 'Editorial', editorialTheme),
  Fluent2Preset('square', 'Square', squareTheme),
  Fluent2Preset('high_contrast', 'High contrast', highContrastTheme),
];

/// The look untouched.
Fluent2ThemeData fluent2Theme(Brightness brightness) =>
    Fluent2ThemeData.lapis(brightness);

/// Fluent's own corners times [factor], in [style]; at 0 the round ends of
/// segments and badges are square too.
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style, fullMaxRadius: factor == 0 ? 0 : null),
);

/// The chosen row in the brand's tint, its title in the brand's ink, so it
/// reads apart from its neighbours at a glance in light and dark mode.
Fluent2ComponentThemes _chosenRows(Fluent2Colors c) => Fluent2ComponentThemes(
  listItem: Fluent2Style(
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => !s.contains(WidgetState.selected)
          ? null
          : s.contains(WidgetState.pressed)
          ? c.brandBackground2Pressed
          : s.contains(WidgetState.hovered)
          ? c.brandBackground2Hover
          : c.brandBackground2,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.brandForeground1 : null,
    ),
  ),
);

/// Desktop: an app at home on the desktop. The desktop flavour (its ground,
/// its corners, 4 in the page and 8 on what floats, and its controls'
/// measures), a deeper blue, compact controls and a solid material where
/// acrylic would blur.
Fluent2ThemeData desktopTheme(Brightness brightness) => Fluent2ThemeData.from(
  brand: const Color(0xFF0067C0),
  brightness: brightness,
  id: 'desktop',
  flavor: Fluent2Flavor.windows,
  density: Fluent2Density.compact,
).copyWith(solidAcrylic: true);

/// Brand portal: a customer-facing site in the brand's green. Corners twice
/// as round, roomier controls and spacing, deeper shadows tinted with the
/// brand, the chosen row in a green tint, filled icons throughout and an
/// acrylic tinted green.
Fluent2ThemeData portalTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF0A7D4F),
    brightness: brightness,
    id: 'portal',
    density: const Fluent2Density(horizontal: 1, vertical: 1),
    shapeScheme: _corners(2),
  );
  final brand = base.colors.brandBackground;
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.25),
    shadows: Fluent2Shadows.of(
      brand.withValues(alpha: 0.16),
      brand.withValues(alpha: 0.28),
    ),
    components: _chosenRows(base.colors),
    iconFill: Fluent2IconFill.always,
    acrylic: base.acrylic.copyWith(
      tint: base.colors.brandBackground2,
      tintOpacity: 0.6,
    ),
  );
}

/// Data desk: dense tables and dashboards. Indigo, compact controls on a
/// smaller ramp, corners half as round, a flat page (no shadows, a solid
/// material), the chosen row in an indigo tint, regular icons only and no
/// motion. Give its figures a mono face of your own through
/// `monoTypeface:`.
Fluent2ThemeData deskTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF5B5FC7),
    brightness: brightness,
    id: 'desk',
    density: Fluent2Density.compact,
    shapeScheme: _corners(0.5),
    typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 13 / 14),
  );
  return base.copyWith(
    components: _chosenRows(base.colors),
    shadows: Fluent2Shadows.flat,
    solidAcrylic: true,
    iconFill: Fluent2IconFill.never,
    motion: Fluent2MotionTokens.none,
  );
}

/// Editorial: long reading. A larger ramp with heavier titles, airy
/// spacing, smooth corners a half again as round, a flat page, the chosen
/// row in a red tint and regular icons, in a deep red. Give it a serif
/// face of your own through `typeface:`.
Fluent2ThemeData editorialTheme(Brightness brightness) {
  final ramp = Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125);
  TextStyle heavier(TextStyle s) =>
      s.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.25);
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFFA4262C),
    brightness: brightness,
    id: 'editorial',
    shapeScheme: _corners(1.5, style: RawCornerStyle.continuous),
    typeRamp: ramp.copyWith(
      subtitle1: heavier(ramp.subtitle1),
      title3: heavier(ramp.title3),
      title2: heavier(ramp.title2),
      title1: heavier(ramp.title1),
      largeTitle: heavier(ramp.largeTitle),
      display: heavier(ramp.display),
    ),
  );
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.5),
    shadows: Fluent2Shadows.flat,
    iconFill: Fluent2IconFill.never,
    components: _chosenRows(base.colors),
  );
}

/// Square: a hard-edged tool. No rounding anywhere, every stroke a step
/// heavier, a flat page, the chosen row in a plum tint and filled icons.
Fluent2ThemeData squareTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF8764B8),
    brightness: brightness,
    id: 'square',
    shapeScheme: _corners(0),
  );
  return base.copyWith(
    components: _chosenRows(base.colors),
    strokes: const Fluent2Strokes(thin: 2, thick: 3, thicker: 4, thickest: 5),
    shadows: Fluent2Shadows.flat,
    iconFill: Fluent2IconFill.always,
  );
}
