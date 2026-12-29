// Six ways to make Frosted an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style (shapes, glass,
// light, type, density and motion, with no colours of its own: what colour
// it needs it takes from the palette under it) and its own palette in light
// and dark mode. A site or an app can put any style over any of the look's
// palettes. Copy the one nearest your brand and change what you like; none
// is part of the package's API.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A palette: the look's colours in light or dark mode.
typedef FrostedPalette = FrostedThemeData Function(Brightness brightness);

/// A style: what a preset changes over a palette's theme.
typedef FrostedPresetStyle = FrostedThemeData Function(FrostedThemeData base);

/// A preset: a [style] and its own [palette].
class FrostedPreset {
  /// A preset called [name].
  const FrostedPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.palette,
  });

  /// A short id (`studio`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is for, in one line.
  final String description;

  /// What it changes over a palette's theme.
  final FrostedPresetStyle style;

  /// Its own colours, in light and dark mode.
  final FrostedPalette palette;

  /// The preset in its own colours.
  FrostedThemeData theme(Brightness brightness) => style(palette(brightness));

  /// The preset's style over [other]'s colours.
  FrostedThemeData over(FrostedPalette other, Brightness brightness) =>
      style(other(brightness));
}

/// The look's palettes, as its docs site offers them: Frosted's own, Opal,
/// and five an app makes from one accent each.
const frostedPalettes = <String, FrostedPalette>{
  'opal': FrostedThemeData.opal,
  'quartz': quartzPalette,
  'garnet': garnetPalette,
  'glacier': glacierPalette,
  'jade': jadePalette,
  'copper': copperPalette,
};

/// Quartz: indigo.
FrostedThemeData quartzPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF5B50E6),
  brightness: brightness,
  id: 'quartz',
);

/// Garnet: a deep red.
FrostedThemeData garnetPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC42648),
  brightness: brightness,
  id: 'garnet',
);

/// Glacier: a cold teal.
FrostedThemeData glacierPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF0B7D8C),
  brightness: brightness,
  id: 'glacier',
);

/// Jade: green.
FrostedThemeData jadePalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF00834A),
  brightness: brightness,
  id: 'jade',
);

/// Copper: a burnt orange.
FrostedThemeData copperPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC7470A),
  brightness: brightness,
  id: 'copper',
);

/// The look as it ships, then the five presets.
const frostedPresets = <FrostedPreset>[
  FrostedPreset(
    id: 'frosted',
    name: 'Frosted',
    description: 'The look as it ships: glass over three washes of light.',
    style: frostedStyle,
    palette: FrostedThemeData.opal,
  ),
  FrostedPreset(
    id: 'studio',
    name: 'Studio',
    description:
        'A work tool: a plain ground, faint light, compact controls 36 '
        'tall, small square checks, tighter corners, one typeface, quick motion, '
        'tinted chosen rows.',
    style: studioStyle,
    palette: quartzPalette,
  ),
  FrostedPreset(
    id: 'wallpaper',
    name: 'Wallpaper',
    description:
        'Glass over a picture: the thickest frost and a coarse grain, the '
        'light from the upper left, roomy controls 56 tall with large '
        'choices, Bricolage throughout, rounder corners.',
    style: wallpaperStyle,
    palette: garnetPalette,
  ),
  FrostedPreset(
    id: 'porcelain',
    name: 'Porcelain',
    description:
        'Solid panes on a plain ground, in porcelain blue, corners half as '
        'round, square-cut checks and switch, edged fields and chips, the '
        "chosen row in the accent's tint: glass where it helps, none where it "
        "doesn't.",
    style: porcelainStyle,
    palette: porcelainPalette,
  ),
  FrostedPreset(
    id: 'thick',
    name: 'Thick glass',
    description:
        'Heavy, frosted panes with a fine grain, a soft rim, moulded '
        'corners and checks, tall controls lifted deeper: calm and tactile.',
    style: thickGlassStyle,
    palette: jadePalette,
  ),
  FrostedPreset(
    id: 'clear',
    name: 'Clear',
    description:
        'The thinnest glass with a bright rim over a smooth sweep of the '
        "palette's light, glowing over the night's ground after dark, small "
        'choices and slim controls with half the lift: crisp and airy.',
    style: clearStyle,
    palette: copperPalette,
  ),
];

/// Frosted's corners times [factor], in [style].
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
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
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// The look untouched.
FrostedThemeData frostedStyle(FrostedThemeData base) => base;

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
    check: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
    height: 36,
  ),
  backdrop: const FrostedBackdrop.plain(),
  lights: base.lights.copyWith(strength: 0.4),
  thickness: FrostedGlassThickness.thin,
  density: FrostedDensity.compact,
  shapeScheme: _corners(0.75),
  displayTypeface: FrostedThemeData.defaultTypeface,
  motion: const FrostedMotion(
    fast: Duration(milliseconds: 90),
    base: Duration(milliseconds: 150),
    slow: Duration(milliseconds: 240),
  ),
);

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
    check: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    toggle: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(7)),
    ),
    height: 44,
    edge: BorderSide(color: base.colorScheme.border),
  ),
);

/// Thick glass: heavy frost with a fine grain, a softer, wider rim and
/// continuous corners a quarter larger, as a moulded pane's, moulded checks
/// (26), controls 52 tall lifted deeper (depth 1.6), and the chosen row in
/// the accent's subtle tint, its words in the accent's ink.
FrostedThemeData thickGlassStyle(FrostedThemeData base) => base.copyWith(
  components: _parts(
    _chosenTint(base),
    mark: 26,
    track: const Size(50, 28),
    check: const RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
    ),
    height: 52,
    depth: 1.6,
  ),
  thickness: FrostedGlassThickness.thick,
  grain: FrostedGrain.fine,
  rim: const FrostedRim(width: 1.5, strength: 0.6),
  shapeScheme: _corners(1.25, style: RawCornerStyle.continuous),
);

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
