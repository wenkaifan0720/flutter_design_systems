// Sketch's six inks of 0.2, built as an app builds its own palette on the
// published API: Sketch's own blue (SketchColors.light and .dark), and five
// more from it with copyWith (graphite, indigo ink, sepia, forest and plum).
// The five left the package in 0.3.0 and live on as these fixtures, so the
// suite proves an app's own palette draws as the default does (the swatch,
// the charts, the sweeps).
// The docs site carries the same five as code to copy.
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:sketch_ui/sketch_ui.dart';

/// The six inks' ids, Sketch's own first.
const inkIds = ['blue', 'graphite', 'indigo', 'sepia', 'forest', 'plum'];

const _labels = {
  'blue': 'Blue',
  'graphite': 'Graphite',
  'indigo': 'Indigo ink',
  'sepia': 'Sepia',
  'forest': 'Forest',
  'plum': 'Plum',
};

final Map<String, (SketchColors, SketchColors)> _inks = {
  'blue': (SketchColors.light, SketchColors.dark),
  'graphite': (
    SketchColors.light.copyWith(
      accent: const Color(0xFF2B2B2E),
      info: const Color(0xFF2A5DB0),
    ),
    SketchColors.dark.copyWith(
      accent: const Color(0xFFEEEDE8),
      onAccent: const Color(0xFF17181A),
      info: const Color(0xFF8AB4FF),
    ),
  ),
  'indigo': (
    SketchColors.light.copyWith(accent: const Color(0xFF4136A8)),
    SketchColors.dark.copyWith(
      accent: const Color(0xFFB3ADFF),
      onAccent: const Color(0xFF15123A),
    ),
  ),
  'sepia': (
    SketchColors.light.copyWith(
      accent: const Color(0xFF8A4916),
      warning: const Color(0xFF806A00),
    ),
    SketchColors.dark.copyWith(
      accent: const Color(0xFFE9B07F),
      onAccent: const Color(0xFF2A1606),
      warning: const Color(0xFFEFE06A),
    ),
  ),
  'forest': (
    SketchColors.light.copyWith(
      accent: const Color(0xFF2B6A3B),
      success: const Color(0xFF5D7A12),
    ),
    SketchColors.dark.copyWith(
      accent: const Color(0xFF93D6A2),
      onAccent: const Color(0xFF0C2414),
      success: const Color(0xFFC7DC6A),
    ),
  ),
  'plum': (
    SketchColors.light.copyWith(
      accent: const Color(0xFF8A2F73),
      danger: const Color(0xFFC2410C),
    ),
    SketchColors.dark.copyWith(
      accent: const Color(0xFFEDA2DD),
      onAccent: const Color(0xFF2C0B25),
      danger: const Color(0xFFFF9A6A),
    ),
  ),
};

/// Ink [id]'s colours by [brightness].
SketchColors inkColors(String id, Brightness brightness) {
  final ink = _inks[id]!;
  return brightness == Brightness.light ? ink.$1 : ink.$2;
}

/// Ink [id]'s theme by [brightness].
SketchThemeData inkTheme(
  String id,
  Brightness brightness, {
  SketchDensity? density,
}) => SketchThemeData(colors: inkColors(id, brightness), density: density);

/// The six as named palettes for a picker: each one's swatches its ink, its
/// pencil and its paper, by day and by night.
final List<RawNamedPalette> inkPalettes = [
  for (final id in inkIds)
    RawNamedPalette(
      id: id,
      label: _labels[id]!,
      swatches: _swatches(inkColors(id, Brightness.light)),
      darkSwatches: _swatches(inkColors(id, Brightness.dark)),
    ),
];

List<Color> _swatches(SketchColors c) => [c.accent, c.pencil, c.paper];
