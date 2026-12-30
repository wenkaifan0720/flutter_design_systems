// Gallery styles from the package example. Each recipe uses the public theme API.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: a [style] and its own [palette].
class CyberdeckPreset {
  /// A preset called [name].
  const CyberdeckPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.palette,
  });

  /// A short id (`quiet_ops`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given: cuts, edges, HUD
  /// layers, lettering, density, motion, selection and focus.
  final CyberdeckThemeData Function(CyberdeckColors colors) style;

  /// Its own colours in light or dark mode.
  final CyberdeckColors Function(Brightness brightness) palette;

  /// The preset whole: its [style] in its [palette].
  CyberdeckThemeData theme(Brightness brightness) => style(palette(brightness));
}

/// The default and the gallery styles.
const cyberdeckPresets = <CyberdeckPreset>[
  CyberdeckPreset(
    id: 'cyberdeck',
    name: 'Cyberdeck',
    description: 'The look as it ships: 45° cuts, the whole cockpit.',
    style: cyberdeckStyle,
    palette: cyberdeckPalette,
  ),
  CyberdeckPreset(
    id: 'quiet_ops',
    name: 'Quiet ops',
    description:
        'A calm operations desk: small cuts, a faint dot grid, words as '
        'written.',
    style: quietOpsStyle,
    palette: quietOpsPalette,
  ),
  CyberdeckPreset(
    id: 'neon_line',
    name: 'Neon line',
    description:
        'Lit tubes after dark: glowing edges, cards held by their corner '
        'brackets, a hex grid under scanlines.',
    style: neonLineStyle,
    palette: neonLinePalette,
  ),
  CyberdeckPreset(
    id: 'clean_room',
    name: 'Clean room',
    description:
        'A lab console: square corners, a heavier line, no HUD layers.',
    style: cleanRoomStyle,
    palette: cleanRoomPalette,
  ),
];

/// The look's own style.
CyberdeckThemeData cyberdeckStyle(CyberdeckColors colors) =>
    CyberdeckThemeData(colors: colors);

/// The look's own acid inks.
CyberdeckColors cyberdeckPalette(Brightness brightness) =>
    CyberdeckThemeData.of(brightness).colors;

/// Quiet ops: a calm operations desk. Small cuts on every corner, a faint dot
/// grid and no brackets, traces, tape or ticks, words as written and barely
/// condensed, an underline for the selection and an outline for the focus.
/// Slender parts: 40 high controls, an 18 checkbox, a 20 radio and a 42 by
/// 22 switch.
CyberdeckThemeData quietOpsStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(capitals: false, condensed: 0.4),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 3,
      medium: 4,
      large: 6,
      extraLarge: 8,
    ),
  ),
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.dots,
      strength: 0.6,
      nodes: false,
      bay: false,
    ),
    frameBrackets: false,
    connectors: false,
    hazardStripes: false,
    rulerTicks: false,
  ),
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.underline,
  density: RawDensity.comfortable,
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(18)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(42, 22)),
  ),
);

/// Quiet ops' sage and slate inks.
CyberdeckColors quietOpsPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF8FD3B6) : const Color(0xFF2E6E58),
    line: night ? const Color(0xFF8FB0CF) : const Color(0xFF3C6488),
  );
}

/// Neon line: lit tubes after dark. Glowing edges, cards held by their
/// corner brackets alone, a hex grid under scanlines and an underline for the
/// selection. 48 high controls, a 24 checkbox, a 26 radio and a 58 by 30
/// switch.
CyberdeckThemeData neonLineStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  lineStyle: CyberdeckLineStyle.glow,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.hex,
      strength: 0.7,
      nodes: false,
      scanlines: true,
    ),
    connectors: false,
  ),
  selection: CyberdeckSelection.underline,
  cardStyle: CyberdeckStyle(
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder.from(
        cyberdeckShapeScheme.corners.border(RawCorner.large),
        line: CyberdeckLineStyle.brackets,
      ),
    ),
  ),
  density: const RawDensity(vertical: 1),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(24)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(26)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(58, 30)),
  ),
);

/// Neon line's magenta and violet inks, on a violet black in dark mode.
CyberdeckColors neonLinePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final inks = CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFFFF3BD8) : const Color(0xFFB0168F),
    line: night ? const Color(0xFFB98BFF) : const Color(0xFF6A2BD9),
  );
  return night
      ? inks.copyWith(
          background: const Color(0xFF09050F),
          surface: const Color(0xFF120A1E),
        )
      : inks;
}

/// Clean room: a lab console. Square corners, a heavier line, no grid and
/// no HUD layers, capitals half condensed and lightly tracked, an outline for
/// the focus and brackets for the selection. A 22 radio and a slim 50 by 22
/// switch.
CyberdeckThemeData cleanRoomStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(condensed: 0.5, tracking: 0.6),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    stroke: 1.5,
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
  ),
  effects: CyberdeckEffects.plain,
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.bracket,
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(50, 22)),
  ),
);

/// Clean room's clear blue and steel inks.
CyberdeckColors cleanRoomPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF7CCBFF) : const Color(0xFF005F96),
    line: night ? const Color(0xFFA9B8C6) : const Color(0xFF4F6070),
  );
}
