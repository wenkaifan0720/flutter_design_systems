// Blue is the package's own. The five more are made from one colour each, as a
// phone makes them from its wallpaper: the page and the groups take a breath
// of it too.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';

const Map<String, (String, Color?)> _palettes = {
  'blue': ('Blue', null),
  'meadow': ('Meadow', Color(0xFF3F8F5B)),
  'clay': ('Clay', Color(0xFFB5603A)),
  'plum': ('Plum', Color(0xFF8A5BB8)),
  'rose': ('Rose', Color(0xFFC94F78)),
  'slate': ('Slate', Color(0xFF55687F)),
};

/// The colours of palette [id] for [brightness]; Blue's for an id it doesn't
/// know.
OneColors onePaletteColors(String? id, Brightness brightness) {
  final color = _palettes[id]?.$2;
  if (color != null) {
    return OneColors.from(color, brightness: brightness, page: true);
  }
  return brightness == Brightness.dark ? OneColors.dark : OneColors.light;
}

/// A palette's swatches for a picker: its accent, a card and the page.
List<Color> paletteSwatches(String? id, Brightness brightness) {
  final c = onePaletteColors(id, brightness);
  return [c.accent, c.card, c.page];
}

/// The six by id, the package's own first.
final List<RawNamedPalette> onePalettes = [
  for (final MapEntry(key: id, value: (label, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: paletteSwatches(id, Brightness.light),
      darkSwatches: paletteSwatches(id, Brightness.dark),
    ),
];
