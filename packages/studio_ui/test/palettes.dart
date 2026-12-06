// Studio's six palettes of 0.9, built as an app builds its own on the
// published API: Studio's own anodised (StudioThemeData.light and .dark), and
// five more from StudioThemeData.from(indicator:, finish:) (cobalt, teal,
// moss, violet and graphite). The five left the package in 1.0.0 and live on
// as these fixtures, so the suite proves an app's own palette holds the
// look's laws (words at 4.5:1, the focus ring at 3:1, the swatch, the tags,
// the destructive key) as the default does. The docs site carries the same
// five as code to copy. Drip's own presets differ in one place an app's
// cannot reach: moss by day stands two tones lighter there.
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:studio_ui/studio_ui.dart';

/// The six palettes' ids, Studio's own first.
const paletteIds = ['anodised', 'cobalt', 'teal', 'moss', 'violet', 'graphite'];

// Each one's indicator (its lamps) and finish (its metal's tint).
const _lit = {
  'cobalt': (Color(0xFF4DA3FF), Color(0xFF2C5A8C)),
  'teal': (Color(0xFF2CD4C0), Color(0xFF7FA8AC)),
  'moss': (Color(0xFF7BD34F), Color(0xFF5C6B45)),
  'violet': (Color(0xFFB38CFF), Color(0xFF5B4570)),
  'graphite': (Color(0xFFDFE3E8), Color(0xFF8E8E8E)),
};

/// Palette [id]'s theme by [brightness].
StudioThemeData paletteTheme(
  String id,
  Brightness brightness, {
  StudioDensity? density,
}) {
  final lit = _lit[id];
  if (lit == null) {
    return StudioThemeData.anodised(brightness, density: density);
  }
  return StudioThemeData.from(
    indicator: lit.$1,
    finish: lit.$2,
    brightness: brightness,
    density: density,
  );
}

/// The six as named palettes for a picker: each one's swatches its lamp and
/// its metal, by day and by night.
final List<RawNamedPalette> studioPalettes = [
  for (final id in paletteIds)
    RawNamedPalette(
      id: id,
      label: id[0].toUpperCase() + id.substring(1),
      swatches: _swatches(paletteTheme(id, Brightness.light)),
      darkSwatches: _swatches(paletteTheme(id, Brightness.dark)),
    ),
];

List<Color> _swatches(StudioThemeData t) => [
  t.colors.indicator,
  t.colors.panel,
];
