// Analyser is the package default. The five more palettes use the public
// polariscope_ui theme API and give colours for light and dark mode: the key's
// printed ink, and the stage and plates tinted toward it. The stress colours
// are the material's own and stay the same in every palette.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The colours of one palette in light or dark mode: the printed ink of the
/// main action and the selection, the stage under the plates, the plates.
class PolariscopeTones {
  /// Tones for a palette.
  const PolariscopeTones({
    required this.key,
    required this.stage,
    required this.plate,
  });

  /// The printed face of the main action and the selection.
  final Color key;

  /// The bench under everything.
  final Color stage;

  /// Cards, sheets, dialogs and bars.
  final Color plate;
}

/// One palette: its name for a picker, and its themes.
class PolariscopePalette {
  /// A palette of [day] and [night] tones; null tones are Polariscope's own.
  const PolariscopePalette(this.id, this.label, {this.day, this.night});

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// Its tones in light mode; null is Polariscope's own.
  final PolariscopeTones? day;

  /// Its tones in dark mode; null is Polariscope's own.
  final PolariscopeTones? night;

  /// The theme in [brightness] with [effects].
  PolariscopeThemeData theme(
    Brightness brightness, {
    PolariscopeEffects effects = PolariscopeEffects.standard,
  }) {
    final tones = brightness == Brightness.dark ? night : day;
    if (tones == null) {
      return brightness == Brightness.dark
          ? PolariscopeThemeData.dark(effects: effects)
          : PolariscopeThemeData.light(effects: effects);
    }
    return PolariscopeThemeData.from(
      brightness: brightness,
      key: tones.key,
      stage: tones.stage,
      plate: tones.plate,
      effects: effects,
    );
  }

  /// The palette as a picker names and draws it: its key, its plates, its
  /// stage.
  RawNamedPalette get named {
    List<Color> swatches(PolariscopeColors c) => [c.key, c.plate, c.stage];
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: swatches(theme(Brightness.light).colors),
      darkSwatches: swatches(theme(Brightness.dark).colors),
    );
  }
}

/// Analyser, Polariscope's own, then the five site palettes.
const List<PolariscopePalette> polariscopePalettes = [
  // Black ink on white plastic in light mode; a white key on black plastic in
  // dark mode.
  PolariscopePalette('analyser', 'Analyser'),
  // A sodium lamp: a burnt-amber key on warm paper in light mode, an amber key
  // in a warm black in dark mode.
  PolariscopePalette(
    'sodium',
    'Sodium',
    day: PolariscopeTones(
      key: Color(0xFF8A4B00),
      stage: Color(0xFFEDE7DA),
      plate: Color(0xFFFCFAF4),
    ),
    night: PolariscopeTones(
      key: Color(0xFFFFC46B),
      stage: Color(0xFF070604),
      plate: Color(0xFF100D09),
    ),
  ),
  // A cobalt key on cool grey in light mode; a sky-blue key in a blue black.
  PolariscopePalette(
    'cobalt',
    'Cobalt',
    day: PolariscopeTones(
      key: Color(0xFF1F4FB4),
      stage: Color(0xFFE6EAF1),
      plate: Color(0xFFFAFBFD),
    ),
    night: PolariscopeTones(
      key: Color(0xFF9CC2FF),
      stage: Color(0xFF04060B),
      plate: Color(0xFF0A0E16),
    ),
  ),
  // A jade key on pale celadon in light mode; a mint key in a green black.
  PolariscopePalette(
    'jade',
    'Jade',
    day: PolariscopeTones(
      key: Color(0xFF0B6A50),
      stage: Color(0xFFE4ECE8),
      plate: Color(0xFFF9FCFA),
    ),
    night: PolariscopeTones(
      key: Color(0xFF86E2BE),
      stage: Color(0xFF030807),
      plate: Color(0xFF08100D),
    ),
  ),
  // A violet key on lavender grey in light mode; a lilac key in a violet black.
  PolariscopePalette(
    'violet',
    'Violet',
    day: PolariscopeTones(
      key: Color(0xFF5B3FB0),
      stage: Color(0xFFE9E6F1),
      plate: Color(0xFFFCFBFF),
    ),
    night: PolariscopeTones(
      key: Color(0xFFC4B2FF),
      stage: Color(0xFF06050A),
      plate: Color(0xFF0E0C15),
    ),
  ),
  // A graphite key on concrete in light mode; a pale steel key on graphite.
  PolariscopePalette(
    'graphite',
    'Graphite',
    day: PolariscopeTones(
      key: Color(0xFF3B4452),
      stage: Color(0xFFDFE2E6),
      plate: Color(0xFFF6F7F8),
    ),
    night: PolariscopeTones(
      key: Color(0xFFC8D0DB),
      stage: Color(0xFF0D0F12),
      plate: Color(0xFF16191D),
    ),
  ),
];

// In an app:
//
// final palette = polariscopePalettes[1];
// PolariscopeApp(
//   theme: palette.theme(Brightness.light),
//   darkTheme: palette.theme(Brightness.dark),
//   home: const Home(),
// );
