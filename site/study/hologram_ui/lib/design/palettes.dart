// Cyan is the package default. The six more palettes use the public
// hologram_ui theme API: a hue and a chroma of light, by day and by night,
// and how dense light is drawn by day.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each palette's light: its OKLCH hue in degrees, its chroma and its day.
const Map<String, (String, double, double, HologramDayStyle)> _palettes = {
  // The package's own cyan.
  'cyan': (
    'Cyan',
    HologramColors.defaultHue,
    HologramColors.defaultChroma,
    HologramColors.defaultDayStyle,
  ),
  // The same cyan drawn in deep ink by day, white words on a solid primary:
  // Hologram's first look.
  'classic': (
    'Classic',
    HologramColors.defaultHue,
    HologramColors.defaultChroma,
    HologramDayStyle.ink,
  ),
  // A green-blue phosphor.
  'jade': ('Jade', 172, 0.12, HologramColors.defaultDayStyle),
  // Violet light, stepped down by night so it keeps its colour.
  'violet': ('Violet', 293, 0.14, HologramColors.defaultDayStyle),
  // A warm pink.
  'rose': ('Rose', 352, 0.12, HologramColors.defaultDayStyle),
  // Amber, like an old instrument's display.
  'amber': ('Amber', 70, 0.12, HologramColors.defaultDayStyle),
  // Nearly white light with a trace of blue.
  'ice': ('Ice', 235, 0.05, HologramColors.defaultDayStyle),
};

/// Palette [id]'s colours for [brightness]; Cyan for an id it doesn't know.
HologramColors hologramPaletteColors(String? id, Brightness brightness) {
  final (_, hue, chroma, day) = _palettes[id] ?? _palettes['cyan']!;
  return brightness == Brightness.dark
      ? HologramColors.night(hue: hue, chroma: chroma)
      : HologramColors.day(hue: hue, chroma: chroma, style: day);
}

/// A palette's swatches for a picker: its light, its core and its room.
List<Color> paletteSwatches(HologramColors c) => [c.light, c.core, c.room];

/// The seven by id: cyan (Hologram's own) first, then classic, jade,
/// violet, rose, amber and ice, each by day and by night.
final List<RawNamedPalette> hologramPalettes = [
  for (final MapEntry(key: id, value: (label, _, _, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: paletteSwatches(hologramPaletteColors(id, Brightness.light)),
      darkSwatches: paletteSwatches(hologramPaletteColors(id, Brightness.dark)),
    ),
];
