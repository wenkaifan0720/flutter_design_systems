/// A preset: a name, a line on what it is, a style with no colours of its own, and its own colours in light and dark
/// mode. The style dresses a theme in any palette ([ComicThemeData.fromPalette]), so a preset can wear its own colours
/// or another's.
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

  /// Its own colours: its act, its captions, its group ink and its page, in light and dark mode.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: shapes, strokes, effects, type, density and motion. Where it names an ink
  /// (a plate, a focus ink) it takes it from the theme's colours.
  final ComicThemeData Function(ComicThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  ComicThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(ComicThemeData.fromPalette(palette ?? this.palette, brightness));
}
