// Five ways to make Cyberdeck an app's own, written with the look's public
// API only (README "Make it yours"). Each preset is a style and a palette: its
// style sets everything but the colours (cuts, edges, HUD layers, lettering,
// selection, focus and the parts' sizes) on whatever colours it is given, and its palette gives
// its own colours by day and by night, so a style can be worn in any palette.
// Each keeps Cyberdeck's laws: square corners or straight 45° cuts on a
// symmetric set of corners, single solid lines, HUD marks of straight lines.
// Between them every cut, edge, grid, selection, lettering and focus option
// that keeps those laws shows. Copy the one nearest your brand and
// change what you like; none is part of the package's API.
import 'package:ui_core/ui_core.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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

  /// Its own colours by day or by night.
  final CyberdeckColors Function(Brightness brightness) palette;

  /// The preset whole: its [style] in its [palette].
  CyberdeckThemeData theme(Brightness brightness) => style(palette(brightness));
}

/// The look as it ships, then the five presets.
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
    id: 'blueprint',
    name: 'Blueprint',
    description:
        'A drawing office, its colours part of it: blueprint blue by night, '
        'a whiteprint by day, the top corners cut on a fine grid.',
    style: blueprintStyle,
    palette: blueprintPalette,
  ),
  CyberdeckPreset(
    id: 'salvage',
    name: 'Salvage',
    description:
        'Gear pulled from a wreck: deep cuts at the foot, heavy lines, '
        'hazard tape, capitals tracked wide.',
    style: salvageStyle,
    palette: salvagePalette,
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

/// Blueprint: a drawing office. The top corners cut, a fine line grid,
/// words as written at the face's normal width, brackets for the selection
/// and the focus, open readouts. Square checkboxes of 20, a 22 radio and a
/// 48 by 24 switch.
CyberdeckThemeData blueprintStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(capitals: false, condensed: 0),
  ),
  cuts: CyberdeckCuts.top,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(pitch: 16, strength: 0.7, nodes: false),
    readoutCasing: false,
  ),
  focusIndicator: CyberdeckFocus.bracket,
  selection: CyberdeckSelection.bracket,
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
    shape: WidgetStatePropertyAll(CyberdeckCutBorder()),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(48, 24)),
  ),
);

/// Blueprint's colours, part of what it is: white lines on blueprint blue by
/// night, blue lines on a whiteprint by day, one ink for the fill and the
/// line.
CyberdeckColors blueprintPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final ink = night ? const Color(0xFFA8D8FF) : const Color(0xFF1F5FBF);
  return CyberdeckColors.from(
    brightness: brightness,
    fill: ink,
    line: ink,
  ).copyWith(
    background: night ? const Color(0xFF0C2A5B) : const Color(0xFFEEF3FA),
    surface: night ? const Color(0xFF103266) : const Color(0xFFF7FAFD),
    raised: night ? const Color(0xFF153B73) : const Color(0xFFFFFFFF),
    well: night ? const Color(0xFF0A2350) : const Color(0xFFE3EBF6),
    rule: night ? const Color(0xFF2F5A93) : const Color(0xFFBCCDE6),
    edge: night ? const Color(0xFF6E9AD0) : const Color(0xFF5C83BF),
    text: night ? const Color(0xFFF2F7FF) : const Color(0xFF0E2D5E),
    textMuted: night ? const Color(0xFFB9CCE8) : const Color(0xFF3B5784),
    textFaint: night ? const Color(0xFF7F9BC4) : const Color(0xFF6F86AD),
  );
}

/// Salvage: gear pulled from a wreck. Deep cuts at the foot alone, heavy
/// lines, hazard tape at 30 degrees in wide bands, a crosshair grid and
/// capitals tracked wide. Big gloved parts: 52 high controls, a 28 checkbox
/// cut deep at every corner, a 30 radio and a 64 by 32 switch.
CyberdeckThemeData salvageStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(tracking: 1.6),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    stroke: 2,
    corners: cyberdeckShapeScheme.corners.scaled(1.4),
  ),
  cuts: CyberdeckCuts.bottom,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(kind: CyberdeckGridKind.crosshairs),
    stripes: CyberdeckStripes(angle: 30, width: 10, gap: 6),
  ),
  density: const RawDensity(vertical: 2),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(28)),
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
    ),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(30)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(64, 32)),
  ),
);

/// Salvage's amber and rust inks.
CyberdeckColors salvagePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFFFFB020) : const Color(0xFF8A5200),
    line: night ? const Color(0xFFE5703A) : const Color(0xFFA8401A),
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
  cardStyle: const CyberdeckStyle(
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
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

/// Neon line's magenta and violet inks, on a violet black by night.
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
