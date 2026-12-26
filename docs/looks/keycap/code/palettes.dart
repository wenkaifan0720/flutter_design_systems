// Classic is the package default. The five additional palettes use the public
// keycap_ui theme API and supply colours for light and dark mode.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One colourway: its name and swatch for a picker, and its themes.
class KeycapColourway {
  /// A colourway moulded from [accent] and [alpha]; a null accent is
  /// Keycap's own, classic.
  const KeycapColourway(this.id, this.label, this.accent, this.alpha);

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// The accent key's plastic; null is Keycap's own.
  final Color? accent;

  /// The alphas' plastic; null lets [KeycapThemeData.from] choose.
  final Color? alpha;

  /// The theme in [brightness].
  KeycapThemeData theme(Brightness brightness, {RawDensity? density}) {
    final accent = this.accent;
    return accent == null
        ? KeycapThemeData.of(brightness, density: density)
        : KeycapThemeData.from(
            brightness: brightness,
            accent: accent,
            alpha: alpha,
            density: density,
          );
  }

  /// The colourway as a picker names and draws it.
  RawNamedPalette get named {
    List<Color> keys(KeycapColors c) => [
      c.accent.top,
      c.modifier.top,
      c.alpha.top,
    ];
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: keys(theme(Brightness.light).colors),
      darkSwatches: keys(theme(Brightness.dark).colors),
    );
  }
}

/// Classic, the Keycap default, followed by the five site colourways.
const List<KeycapColourway> keycapColourways = [
  // Keycap's own: a cobalt key on cool-grey caps; the package's default.
  KeycapColourway('classic', 'Classic', null, null),
  // An orange key on beige caps, an old terminal's board.
  KeycapColourway('retro', 'Retro', Color(0xFFE8892B), Color(0xFFF2EBDA)),
  // A forest-green key on pale green caps.
  KeycapColourway('sage', 'Sage', Color(0xFF2F7D57), Color(0xFFE8F0E8)),
  // A raspberry key on blush caps.
  KeycapColourway('rose', 'Rose', Color(0xFFC2477A), Color(0xFFF5E6EA)),
  // A violet key on lavender caps.
  KeycapColourway('lilac', 'Lilac', Color(0xFF6A4FC8), Color(0xFFECE8F6)),
  // A teal key on pale blue-grey caps.
  KeycapColourway('ocean', 'Ocean', Color(0xFF0E7C86), Color(0xFFE6F1F3)),
];

// In an app:
//
// final colourway = keycapColourways[1];
// KeycapApp(
//   theme: colourway.theme(Brightness.light),
//   darkTheme: colourway.theme(Brightness.dark),
//   home: const HomePage(),
// );
