// Inks for the suite, built as an app builds its own on the published API:
// Carbon's two theme pairs (White with Gray 100, Gray 10 with Gray 90), and
// two brands on White and Gray 100 with CarbonColors.from (a teal and a
// purple primary), so the suite proves an app's own palette draws as the
// default does (the swatch, the charts, the sweeps).
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:carbon_ui/carbon_ui.dart';

/// The inks' ids, Carbon's default first.
const inkIds = ['white', 'g10', 'teal', 'purple'];

const _labels = {
  'white': 'White',
  'g10': 'Gray 10',
  'teal': 'Teal',
  'purple': 'Purple',
};

final Map<String, (CarbonColors, CarbonColors)> _inks = {
  'white': (CarbonColors.white, CarbonColors.g100),
  'g10': (CarbonColors.g10, CarbonColors.g90),
  // Teal 60 by day, Teal 40 by night (IBM Design Language colour palette).
  'teal': (
    CarbonColors.from(primary: const Color(0xFF007D79)),
    CarbonColors.from(
      base: CarbonColors.g100,
      primary: const Color(0xFF08BDBA),
    ),
  ),
  // Purple 60 by day, Purple 40 by night.
  'purple': (
    CarbonColors.from(primary: const Color(0xFF8A3FFC)),
    CarbonColors.from(
      base: CarbonColors.g100,
      primary: const Color(0xFFBE95FF),
    ),
  ),
};

/// Ink [id]'s colours by [brightness].
CarbonColors inkColors(String id, Brightness brightness) {
  final ink = _inks[id]!;
  return brightness == Brightness.light ? ink.$1 : ink.$2;
}

/// Ink [id]'s theme by [brightness].
CarbonThemeData inkTheme(
  String id,
  Brightness brightness, {
  CarbonDensity? density,
}) => CarbonThemeData(colors: inkColors(id, brightness), density: density);

/// The inks as named palettes for a picker: each one's swatches its
/// primary, its strong border and its background, by day and by night.
final List<RawNamedPalette> inkPalettes = [
  for (final id in inkIds)
    RawNamedPalette(
      id: id,
      label: _labels[id]!,
      swatches: _swatches(inkColors(id, Brightness.light)),
      darkSwatches: _swatches(inkColors(id, Brightness.dark)),
    ),
];

List<Color> _swatches(CarbonColors c) => [
  c.interactive,
  c.borderStrong01,
  c.background,
];
