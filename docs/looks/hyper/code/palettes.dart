// Blue is the package's own accent. The five more use its public theme API: one
// colour for the light look, a brighter one for the dark.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';

final Map<String, (String, Color, Color)> _palettes = {
  'blue': ('Blue', HyperColors.light.accent, HyperColors.dark.accent),
  'orange': ('Orange', const Color(0xFFF2660A), const Color(0xFFFF7A1F)),
  'green': ('Green', const Color(0xFF12A05F), const Color(0xFF1FB871)),
  'violet': ('Violet', const Color(0xFF6A5AE8), const Color(0xFF8577F5)),
  'rose': ('Rose', const Color(0xFFE5407A), const Color(0xFFF05A8E)),
  'graphite': ('Graphite', const Color(0xFF3C4048), const Color(0xFFD5D8DE)),
};

/// The accent of palette [id] for [brightness]; Blue for an id it doesn't
/// know.
Color hyperPaletteAccent(String? id, Brightness brightness) {
  final (_, light, dark) = _palettes[id] ?? _palettes['blue']!;
  return brightness == Brightness.dark ? dark : light;
}

/// A palette's swatches for a picker: its accent, a card and the page.
List<Color> paletteSwatches(String? id, Brightness brightness) {
  final c = brightness == Brightness.dark
      ? HyperColors.dark
      : HyperColors.light;
  return [hyperPaletteAccent(id, brightness), c.card, c.page];
}

/// The six by id, the package's own first.
final List<RawNamedPalette> hyperPalettes = [
  for (final MapEntry(key: id, value: (label, _, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: paletteSwatches(id, Brightness.light),
      darkSwatches: paletteSwatches(id, Brightness.dark),
    ),
];
