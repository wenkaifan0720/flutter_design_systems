// Twilight is the package default. The five more palettes use the public
// pixel_art_ui theme API and give colours for light and dark mode.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The colours of one palette in light or dark mode: the main action's fill,
/// the ground, the windows, the ink of edges and words.
class PixelTones {
  /// Tones for a palette.
  const PixelTones({
    required this.fill,
    required this.background,
    required this.surface,
    required this.edge,
    required this.text,
  });

  /// The main action's key.
  final Color fill;

  /// The ground under everything.
  final Color background;

  /// The windows' face.
  final Color surface;

  /// Outlines.
  final Color edge;

  /// Words.
  final Color text;
}

/// One palette: its name for a picker, and its themes.
class PixelPalette {
  /// A palette of [day] and [night] tones; null tones are Pixel's own.
  const PixelPalette(this.id, this.label, {this.day, this.night});

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// Its tones in light mode; null is Pixel's own.
  final PixelTones? day;

  /// Its tones in dark mode; null is Pixel's own.
  final PixelTones? night;

  /// The theme in [brightness] with [effects].
  PixelThemeData theme(
    Brightness brightness, {
    PixelEffects effects = PixelEffects.full,
  }) {
    final tones = brightness == Brightness.dark ? night : day;
    if (tones == null) {
      return brightness == Brightness.dark
          ? PixelThemeData.dark(effects: effects)
          : PixelThemeData.light(effects: effects);
    }
    return PixelThemeData.from(
      brightness: brightness,
      fill: tones.fill,
      background: tones.background,
      surface: tones.surface,
      edge: tones.edge,
      text: tones.text,
      effects: effects,
    );
  }

  /// The palette as a picker names and draws it: its fill, its windows, its
  /// ground.
  RawNamedPalette get named {
    List<Color> swatches(PixelColors c) => [
      c.fill.face,
      c.surface.face,
      c.background,
    ];
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: swatches(theme(Brightness.light).colors),
      darkSwatches: swatches(theme(Brightness.dark).colors),
    );
  }
}

/// Twilight, Pixel's own, then the five site palettes.
const List<PixelPalette> pixelPalettes = [
  // Indigo ink on parchment in light mode, a gold key on a deep blue night.
  PixelPalette('twilight', 'Twilight'),
  // A leaf-green key on pale meadow in light mode; a spring-green key in a pine
  // night.
  PixelPalette(
    'meadow',
    'Meadow',
    day: PixelTones(
      fill: Color(0xFF2F8A4C),
      background: Color(0xFFE9F0D8),
      surface: Color(0xFFF8FBEE),
      edge: Color(0xFF23402C),
      text: Color(0xFF1B2A1E),
    ),
    night: PixelTones(
      fill: Color(0xFF8ED66A),
      background: Color(0xFF0E1D14),
      surface: Color(0xFF1F3B29),
      edge: Color(0xFFD6EDCB),
      text: Color(0xFFEAF5E3),
    ),
  ),
  // A brick-red key on sand in light mode; an ember-orange key on charcoal in
  // dark mode.
  PixelPalette(
    'ember',
    'Ember',
    day: PixelTones(
      fill: Color(0xFFC2462A),
      background: Color(0xFFF3E4CF),
      surface: Color(0xFFFFF5E8),
      edge: Color(0xFF4A2418),
      text: Color(0xFF2E1710),
    ),
    night: PixelTones(
      fill: Color(0xFFFF9A4A),
      background: Color(0xFF1C1210),
      surface: Color(0xFF3A2520),
      edge: Color(0xFFF2DCCD),
      text: Color(0xFFFBEDE4),
    ),
  ),
  // A violet key on lavender in light mode; a lilac key in a plum night.
  PixelPalette(
    'dusk',
    'Dusk',
    day: PixelTones(
      fill: Color(0xFF6E48C0),
      background: Color(0xFFEAE3F4),
      surface: Color(0xFFFAF7FF),
      edge: Color(0xFF34245C),
      text: Color(0xFF231A3C),
    ),
    night: PixelTones(
      fill: Color(0xFFC6A4FF),
      background: Color(0xFF140F28),
      surface: Color(0xFF2D2350),
      edge: Color(0xFFE2D8FF),
      text: Color(0xFFF1ECFF),
    ),
  ),
  // A teal key on sea glass in light mode; an aqua key in a deep-water night.
  PixelPalette(
    'lagoon',
    'Lagoon',
    day: PixelTones(
      fill: Color(0xFF16808C),
      background: Color(0xFFDDEFEE),
      surface: Color(0xFFF4FBFA),
      edge: Color(0xFF173E44),
      text: Color(0xFF10292D),
    ),
    night: PixelTones(
      fill: Color(0xFF5ED3CC),
      background: Color(0xFF0A1B21),
      surface: Color(0xFF163843),
      edge: Color(0xFFD0EEF0),
      text: Color(0xFFE6F7F8),
    ),
  ),
  // A slate key on cool grey in light mode; a pale steel key on graphite in
  // dark mode.
  PixelPalette(
    'slate',
    'Slate',
    day: PixelTones(
      fill: Color(0xFF465570),
      background: Color(0xFFE6E8EC),
      surface: Color(0xFFF8F9FA),
      edge: Color(0xFF2A303C),
      text: Color(0xFF1C2028),
    ),
    night: PixelTones(
      fill: Color(0xFFC3CDE0),
      background: Color(0xFF121418),
      surface: Color(0xFF2A2F38),
      edge: Color(0xFFDDE2EC),
      text: Color(0xFFF0F2F6),
    ),
  ),
];

// In an app:
//
// final palette = pixelPalettes[1];
// PixelApp(
//   theme: palette.theme(Brightness.light),
//   darkTheme: palette.theme(Brightness.dark),
//   home: const Home(),
// );
