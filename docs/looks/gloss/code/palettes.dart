// Jade is the package default. The five additional palettes use the public
// gloss_ui theme API and supply colours for light and dark mode.
import 'package:gloss_ui/gloss_ui.dart';

/// One palette: its name and swatch for a picker, and its themes.
class GlossPalette {
  /// A palette moulded in [gel]; a null gel is Gloss's own, jade.
  const GlossPalette(this.id, this.label, this.gel);

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// The gel; null is Gloss's own.
  final Color? gel;

  /// The theme in [brightness].
  GlossThemeData theme(Brightness brightness) {
    final gel = this.gel;
    return gel == null
        ? GlossThemeData.jade(brightness)
        : GlossThemeData.from(gel: gel, brightness: brightness);
  }

  /// The palette as a picker names and draws it.
  RawNamedPalette get named {
    final day = theme(Brightness.light).colors;
    final night = theme(Brightness.dark).colors;
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: [day.jade, day.page],
      darkSwatches: [night.jade, night.page],
    );
  }
}

/// Jade, the Gloss default, followed by the five site gels.
const List<GlossPalette> glossPalettes = [
  // Gloss's own deep green: the package's default.
  GlossPalette('jade', 'Jade', null),
  // A royal blue.
  GlossPalette('sapphire', 'Sapphire', Color(0xFF1E5BC6)),
  // A violet.
  GlossPalette('amethyst', 'Amethyst', Color(0xFF7B3FB5)),
  // A burnt orange.
  GlossPalette('amber', 'Amber', Color(0xFFC25E00)),
  // A raspberry pink.
  GlossPalette('rose', 'Rose', Color(0xFFC0306E)),
  // A blue-green.
  GlossPalette('teal', 'Teal', Color(0xFF007C8A)),
];

// In an app:
//
// final palette = glossPalettes[5];
// GlossApp(
//   theme: palette.theme(Brightness.light),
//   darkTheme: palette.theme(Brightness.dark),
//   home: const HomePage(),
// );
