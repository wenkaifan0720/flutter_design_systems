// Streamline is the package default. The five more palettes are period
// colourways of the same enamel and catalin, made with the public
// streamline_ui theme API for light and dark mode: the catalin of the main key,
// the enamel of the plates and the page under them. Chrome, the slots and
// the lamps are the material's own and stay the same in every palette.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The colours of one palette in light or dark mode.
class StreamlineTones {
  /// Tones for a palette.
  const StreamlineTones({
    required this.accent,
    required this.enamel,
    required this.page,
  });

  /// The catalin of the main key and the selection.
  final Color accent;

  /// Cards, sheets, dialogs and bars.
  final Color enamel;

  /// The page under the plates.
  final Color page;
}

/// One palette: its name for a picker, and its themes.
class StreamlinePalette {
  /// A palette of [day] and [night] tones; null tones are Streamline's own.
  const StreamlinePalette(this.id, this.label, {this.day, this.night});

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// Its tones in light mode; null is Streamline's own.
  final StreamlineTones? day;

  /// Its tones in dark mode; null is Streamline's own.
  final StreamlineTones? night;

  /// The theme in [brightness] with [effects].
  StreamlineThemeData theme(
    Brightness brightness, {
    StreamlineEffects effects = StreamlineEffects.standard,
  }) {
    final tones = brightness == Brightness.dark ? night : day;
    if (tones == null) {
      return brightness == Brightness.dark
          ? StreamlineThemeData.dark(effects: effects)
          : StreamlineThemeData.light(effects: effects);
    }
    return StreamlineThemeData.from(
      brightness: brightness,
      accent: tones.accent,
      enamel: tones.enamel,
      page: tones.page,
      effects: effects,
    );
  }

  /// Its entry in a palette picker: the accent, the enamel and the page.
  RawNamedPalette get named {
    List<Color> swatches(Brightness b) {
      final c = theme(b).colors;
      return [c.accent, c.enamel, c.page];
    }

    return RawNamedPalette(
      id: id,
      label: label,
      swatches: swatches(Brightness.light),
      darkSwatches: swatches(Brightness.dark),
    );
  }
}

/// Streamline's palettes, its own first.
const streamlinePalettes = [
  StreamlinePalette('streamline', 'Streamline'),
  // A dining car: green leather, cream enamel; brass under the night lamps.
  StreamlinePalette(
    'pullman',
    'Pullman',
    day: StreamlineTones(
      accent: Color(0xFF2F6B4F),
      enamel: Color(0xFFF1F3E8),
      page: Color(0xFFDCE3D2),
    ),
    night: StreamlineTones(
      accent: Color(0xFFE2B04C),
      enamel: Color(0xFF1B2E27),
      page: Color(0xFF13221D),
    ),
  ),
  // A roadside diner: turquoise catalin, seafoam enamel; mustard in dark mode.
  StreamlinePalette(
    'diner',
    'Diner',
    day: StreamlineTones(
      accent: Color(0xFF1D6F70),
      enamel: Color(0xFFEEF5F1),
      page: Color(0xFFD4E6E1),
    ),
    night: StreamlineTones(
      accent: Color(0xFFF2C14E),
      enamel: Color(0xFF173238),
      page: Color(0xFF10262B),
    ),
  ),
  // A radio cabinet: brown bakelite on butterscotch; amber dial light.
  StreamlinePalette(
    'bakelite',
    'Bakelite',
    day: StreamlineTones(
      accent: Color(0xFF7A3B1E),
      enamel: Color(0xFFF6EEDF),
      page: Color(0xFFE8D9BF),
    ),
    night: StreamlineTones(
      accent: Color(0xFFE39A3B),
      enamel: Color(0xFF2E2318),
      page: Color(0xFF221911),
    ),
  ),
  // A seaside kitchen: coral catalin on shell pink.
  StreamlinePalette(
    'coral',
    'Coral',
    day: StreamlineTones(
      accent: Color(0xFFA23A27),
      enamel: Color(0xFFFAF0EA),
      page: Color(0xFFEFDCD2),
    ),
    night: StreamlineTones(
      accent: Color(0xFFF08C6C),
      enamel: Color(0xFF33232B),
      page: Color(0xFF271A20),
    ),
  ),
  // A streamlined train: cobalt on silver-blue enamel; sky blue in dark mode.
  StreamlinePalette(
    'zephyr',
    'Zephyr',
    day: StreamlineTones(
      accent: Color(0xFF1F4E8C),
      enamel: Color(0xFFF0F3F6),
      page: Color(0xFFDCE3EA),
    ),
    night: StreamlineTones(
      accent: Color(0xFF86B4EE),
      enamel: Color(0xFF1A2438),
      page: Color(0xFF121A2A),
    ),
  ),
];
