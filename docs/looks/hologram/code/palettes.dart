// Cyan is the package default. The five more palettes use the public
// hologram_ui theme API: a hue and a chroma of light, in light and dark mode.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each palette's light: its OKLCH hue in degrees and its chroma.
const Map<String, (String, double, double)> _palettes = {
  // The package's own cyan.
  'cyan': ('Cyan', HologramColors.defaultHue, HologramColors.defaultChroma),
  // A green-blue phosphor.
  'jade': ('Jade', 172, 0.12),
  // Violet light, stepped down in dark mode so it keeps its colour.
  'violet': ('Violet', 293, 0.14),
  // A warm pink.
  'rose': ('Rose', 352, 0.12),
  // Amber, like an old instrument's display.
  'amber': ('Amber', 70, 0.12),
  // Nearly white light with a trace of blue.
  'ice': ('Ice', 235, 0.05),
};

/// Palette [id]'s colours for [brightness]; Cyan for an id it doesn't know.
HologramColors hologramPaletteColors(String? id, Brightness brightness) {
  final (_, hue, chroma) = _palettes[id] ?? _palettes['cyan']!;
  return brightness == Brightness.dark
      ? HologramColors.dark(hue: hue, chroma: chroma)
      : HologramColors.light(hue: hue, chroma: chroma);
}

/// A palette's swatches for a picker: its light, its core and its room.
List<Color> paletteSwatches(HologramColors c) => [c.light, c.core, c.room];

/// The six by id: cyan (Hologram's own) first, then jade, violet, rose,
/// amber and ice, each in light and dark mode.
final List<RawNamedPalette> hologramPalettes = [
  for (final MapEntry(key: id, value: (label, _, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: paletteSwatches(hologramPaletteColors(id, Brightness.light)),
      darkSwatches: paletteSwatches(hologramPaletteColors(id, Brightness.dark)),
    ),
];
