// Acid is the package default. The five additional palettes use the public
// cyberdeck_ui theme API and supply colours for light and dark mode.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

// One palette's inks in dark and light mode, and its status inks where they
// differ from the shared ones.
class _Palette {
  const _Palette({
    required this.night,
    required this.day,
    this.nightStatus = _nightStatus,
    this.dayStatus = _dayStatus,
  });

  // fill, onFill, fillEdge, line, lineInk, mark, and the focus (null: the
  // line in dark mode, the fill's edge over the paper in light mode).
  final (int, int, int, int, int, int, int?) night;
  final (int, int, int, int, int, int, int?) day;
  // info, success, warning, danger, onDanger.
  final (int, int, int, int, int) nightStatus;
  final (int, int, int, int, int) dayStatus;

  CyberdeckColors build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final (fill, onFill, fillEdge, line, lineInk, mark, focus) = dark
        ? night
        : day;
    final (info, success, warning, danger, onDanger) = dark
        ? nightStatus
        : dayStatus;
    final ground = dark ? const Color(0xFF0B0912) : const Color(0xFFECEBE4);
    final edge = Color(fillEdge);
    return CyberdeckColors(
      brightness: brightness,
      background: ground,
      surface: dark ? const Color(0xFF13101D) : const Color(0xFFF8F7F2),
      raised: dark ? const Color(0xFF191526) : const Color(0xFFFFFFFF),
      well: dark ? const Color(0xFF0E0B17) : const Color(0xFFF4F3EE),
      rule: dark ? const Color(0xFF2C2640) : const Color(0xFFCFCDC3),
      edge: dark ? const Color(0xFF8B84A6) : const Color(0xFF5F5B70),
      text: dark ? const Color(0xFFF4F2FB) : const Color(0xFF0B0912),
      textMuted: dark ? const Color(0xFFB3ADC8) : const Color(0xFF45415A),
      textFaint: dark ? const Color(0xFF8A84A2) : const Color(0xFF605C73),
      disabled: dark ? const Color(0xFF1F1A2E) : const Color(0xFFDEDCD3),
      scrim: dark ? const Color(0xCC030208) : const Color(0x800B0912),
      fill: Color(fill),
      onFill: Color(onFill),
      fillEdge: edge,
      line: Color(line),
      lineText: Color(lineInk),
      mark: Color(mark),
      focus: focus != null
          ? Color(focus)
          : dark
          ? Color(line)
          : Color.lerp(ground, edge, 0.88)!,
      info: Color(info),
      success: Color(success),
      warning: Color(warning),
      danger: Color(danger),
      onDanger: Color(onDanger),
    );
  }
}

const _nightStatus = (
  0xFF8FA6FF,
  0xFF44F0A2,
  0xFFFF8F40,
  0xFFFF4F6E,
  0xFF12000A,
);
const _dayStatus = (0xFF2443C4, 0xFF0B7442, 0xFF9A4700, 0xFFB51034, 0xFFFFFFFF);

const Map<String, _Palette> _palettes = {
  // Acid yellow fills, cyan lines, magenta marks: the default.
  'acid': _Palette(
    night: (
      0xFFF3E600,
      0xFF0B0912,
      0xFFF3E600,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFFFF3FC2,
      null,
    ),
    day: (
      0xFFF3E600,
      0xFF0B0912,
      0xFF0B0912,
      0xFF0A6E85,
      0xFF0A6A80,
      0xFFB8127F,
      null,
    ),
  ),
  // Cyan fills and lines, yellow marks; in dark mode the pips take the words'
  // ink, since the line and the fill are one ink.
  'ice': _Palette(
    night: (
      0xFF2FE3FF,
      0xFF04131A,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFFF3E600,
      0xFFF4F2FB,
    ),
    day: (
      0xFF0A6A80,
      0xFFFFFFFF,
      0xFF0A6A80,
      0xFF284B7A,
      0xFF244675,
      0xFF8A6D00,
      0xFF07586B,
    ),
  ),
  // Magenta fills, cyan lines, yellow marks.
  'magenta': _Palette(
    night: (
      0xFFFF3FC2,
      0xFF14000D,
      0xFFFF3FC2,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFFF3E600,
      null,
    ),
    day: (
      0xFFB0127A,
      0xFFFFFFFF,
      0xFFB0127A,
      0xFF0A6E85,
      0xFF0A6A80,
      0xFF8A6D00,
      0xFF990E6A,
    ),
  ),
  // Lime fills, violet lines, cyan marks.
  'toxic': _Palette(
    night: (
      0xFFB4FF2E,
      0xFF0B0912,
      0xFFB4FF2E,
      0xFFB49BFF,
      0xFFB49BFF,
      0xFF2FE3FF,
      null,
    ),
    day: (
      0xFFB4FF2E,
      0xFF0B0912,
      0xFF0B0912,
      0xFF5B3FC4,
      0xFF5B3FC4,
      0xFF0A6E85,
      null,
    ),
    nightStatus: (0xFF7FC8FF, 0xFF8FD0A3, 0xFFF0A066, 0xFFFF4F6E, 0xFF12000A),
    dayStatus: (0xFF1F5F8F, 0xFF0B7442, 0xFF8A5A00, 0xFFA3124F, 0xFFFFFFFF),
  ),
  // Amber fills, bone lines, red-orange marks.
  'amber': _Palette(
    night: (
      0xFFFFB000,
      0xFF140B00,
      0xFFFFB000,
      0xFFE9E4D8,
      0xFFFFC23D,
      0xFFFF5A3D,
      null,
    ),
    day: (
      0xFFFFB000,
      0xFF140B00,
      0xFF0B0912,
      0xFF3D3A4A,
      0xFF8A5A00,
      0xFFC03A1F,
      null,
    ),
    nightStatus: (0xFF8FA6FF, 0xFF44F0A2, 0xFFFF7A5C, 0xFFFF4F8B, 0xFF12000A),
    dayStatus: (0xFF2443C4, 0xFF0B7442, 0xFF9A3A00, 0xFFB51034, 0xFFFFFFFF),
  ),
  // Bone-white fills, orange lines, cyan marks; in light mode, ink fills.
  'flare': _Palette(
    night: (
      0xFFF4F2FB,
      0xFF0B0912,
      0xFFF4F2FB,
      0xFFFF6A1A,
      0xFFFF8A45,
      0xFF2FE3FF,
      null,
    ),
    day: (
      0xFF0B0912,
      0xFFFFFFFF,
      0xFF0B0912,
      0xFFC24400,
      0xFFB03E00,
      0xFF0A6E85,
      null,
    ),
    nightStatus: (0xFF8FA6FF, 0xFF44F0A2, 0xFFFFD23F, 0xFFFF4F6E, 0xFF12000A),
    dayStatus: (0xFF2443C4, 0xFF0B7442, 0xFF7A6200, 0xFFB51034, 0xFFFFFFFF),
  ),
};

/// The six by id: acid (Cyberdeck's own, [CyberdeckThemeData.defaultPalette])
/// first, then ice, magenta, toxic, amber and flare, each in light and dark
/// mode, their swatches the fill, line and mark inks.
final List<RawNamedPalette> cyberdeckPalettes = [
  for (final id in _palettes.keys)
    RawNamedPalette(
      id: id,
      label: '${id[0].toUpperCase()}${id.substring(1)}',
      swatches: paletteSwatches(_palettes[id]!.build(Brightness.light)),
      darkSwatches: paletteSwatches(_palettes[id]!.build(Brightness.dark)),
    ),
];

/// A palette's swatches for a picker: its fill, its line (its focus where the line is the fill) and its mark.
List<Color> paletteSwatches(CyberdeckColors c) => [
  c.fill,
  c.line == c.fill ? c.focus : c.line,
  c.mark,
];

/// Palette [id]'s inks for [brightness].
CyberdeckColors cyberdeckPaletteColors(String id, Brightness brightness) =>
    _palettes[id]!.build(brightness);

/// Palette [id]'s theme for [brightness], for `CyberdeckApp(theme:,
/// darkTheme:)` or `CyberdeckHost`'s.
CyberdeckThemeData cyberdeckPreset(
  String id,
  Brightness brightness, {
  RawDensity? density,
  RawShapeScheme shapeScheme = cyberdeckShapeScheme,
  CyberdeckEffects effects = CyberdeckEffects.full,
}) => CyberdeckThemeData(
  colors: cyberdeckPaletteColors(id, brightness),
  density: density,
  shapeScheme: shapeScheme,
  effects: effects,
);
