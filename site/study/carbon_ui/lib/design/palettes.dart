// Blue is Carbon's own. The five others give the primary key a hue from IBM's
// colour palette, its 60 grade (cool gray's 70), and draw Carbon's interactive
// tokens from it, as CarbonColors.from does: primary and tertiary buttons,
// links, focus and selection. The layers, borders and words stay the theme's.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One palette: its name, its primary key and its swatches for a picker.
class CarbonAccent {
  /// The palette [label] (stored as [id]) on [primary]; Carbon's own when
  /// [primary] is null.
  CarbonAccent(this.id, this.label, this.primary)
    : named = RawNamedPalette(
        id: id,
        label: label,
        swatches: paletteSwatches(_on(CarbonColors.white, primary)),
        darkSwatches: paletteSwatches(_on(CarbonColors.g100, primary)),
      );

  /// A short id (`purple`).
  final String id;

  /// Its name as a person reads it.
  final String label;

  /// Its primary key; null for Carbon's own blue.
  final Color? primary;

  /// Its name and swatches, for a picker.
  final RawNamedPalette named;

  /// [base], one of Carbon's themes, with this palette's primary key.
  CarbonColors colors(CarbonColors base) => _on(base, primary);

  static CarbonColors _on(CarbonColors base, Color? primary) =>
      primary == null ? base : CarbonColors.from(base: base, primary: primary);
}

/// What a palette's swatches show: the interactive colour, layer 01 and the
/// background.
List<Color> paletteSwatches(CarbonColors colors) => [
  colors.interactive,
  colors.layer01,
  colors.background,
];

/// Blue: Carbon's own (the default; nothing to set).
final blue = CarbonAccent('blue', 'Blue', null);

/// Purple 60.
final purple = CarbonAccent('purple', 'Purple', const Color(0xFF8A3FFC));

/// Cyan 60.
final cyan = CarbonAccent('cyan', 'Cyan', const Color(0xFF0072C3));

/// Teal 60.
final teal = CarbonAccent('teal', 'Teal', const Color(0xFF007D79));

/// Magenta 60.
final magenta = CarbonAccent('magenta', 'Magenta', const Color(0xFFD02670));

/// Cool gray 70: a quiet, near-neutral key.
final coolGray = CarbonAccent(
  'cool_gray',
  'Cool gray',
  const Color(0xFF4D5358),
);

/// All six, Carbon's own first, for a palette menu.
final carbonAccents = [blue, purple, cyan, teal, magenta, coolGray];
