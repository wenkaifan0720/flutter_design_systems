// A preset: a name, a line on what it is, a style with no colours of its own, and its own colours in light and dark
// mode. The style dresses a theme in any palette (TermThemeData.fromPalette), so a preset can wear its own colours or
// another's.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One of Terminal's presets.
class TermPreset {
  /// A preset called [name].
  const TermPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its accent in light and dark mode, then the screen.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: the frames' box set, the
  /// brackets, the cursor, the spinner and bars, the grid's type and lines,
  /// control heights, room, tap floors, glyphs, the screen's glass and
  /// motion. It leaves the theme's colours as they are.
  final TermThemeData Function(TermThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  TermThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(TermThemeData.fromPalette(palette ?? this.palette, brightness));
}
