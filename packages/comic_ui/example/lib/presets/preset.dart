/// A preset: a name, a line on what it is, a style with no colours of its own, and its own colours by day and by night.
/// The style dresses a theme in any palette ([ComicThemeData.fromPalette]), so a preset can wear its own colours or
/// another's.
library;

import 'package:comic_ui/comic_ui.dart';

/// One of Comic's presets.
class ComicPreset {
  /// A preset called [name].
  const ComicPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its act, its captions, its group colour and its page, by day and by night.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: shapes, strokes, effects, type, density and motion. Where it names a colour
  /// (a plate, a focus colour) it takes it from the theme's colours.
  final ComicThemeData Function(ComicThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  ComicThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(ComicThemeData.fromPalette(palette ?? this.palette, brightness));
}
