// A preset: a name, a line on what it is, a style with no colours of its own, and its own colours in light and dark
// mode. The style dresses a theme in any palette (CivicThemeData.fromPalette), so a preset can wear its own colours or
// another's.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One of Civic's presets.
class CivicPreset {
  /// A preset called [name].
  const CivicPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its action, then the ground, the page and the words, in light and dark mode.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: shapes, the button's edge, the link line, the field's side, the notice's
  /// rule, the measure, the tap floors and motion. Where it needs an ink it takes it from the theme's colours.
  final CivicThemeData Function(CivicThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  CivicThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(CivicThemeData.fromPalette(palette ?? this.palette, brightness));
}
