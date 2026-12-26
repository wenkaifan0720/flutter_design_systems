// Opal is the package default. The five additional palettes use the public
// frosted_ui theme API and supply colours for light and dark mode.
import 'package:frosted_ui/frosted_ui.dart';

/// One palette: its name and swatch for a picker, and its themes.
class FrostedPalette {
  /// A palette of [accent]; a null accent is Frosted's own, Opal.
  const FrostedPalette(this.id, this.label, this.accent);

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// The act's colour; null is Opal's ink.
  final Color? accent;

  /// The theme in [brightness].
  FrostedThemeData theme(Brightness brightness) {
    final accent = this.accent;
    return accent == null
        ? FrostedThemeData.opal(brightness)
        : FrostedThemeData.from(accent: accent, brightness: brightness, id: id);
  }

  /// The palette as a picker names and draws it.
  RawNamedPalette get named {
    final day = theme(Brightness.light);
    final night = theme(Brightness.dark);
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: [day.colorScheme.accent, day.colorScheme.background],
      darkSwatches: [night.colorScheme.accent, night.colorScheme.background],
    );
  }
}

/// Opal, the Frosted default, followed by the five site palettes.
const List<FrostedPalette> frostedPalettes = [
  // An ink button under pastel washes of colour: the package's default.
  FrostedPalette('opal', 'Opal', null),
  // A violet on cool greys.
  FrostedPalette('quartz', 'Quartz', Color(0xFF5B50E6)),
  // A crimson on white.
  FrostedPalette('garnet', 'Garnet', Color(0xFFC42648)),
  // A sea teal on blue-grey.
  FrostedPalette('glacier', 'Glacier', Color(0xFF0B7D8C)),
  // A deep green.
  FrostedPalette('jade', 'Jade', Color(0xFF00834A)),
  // A burnt orange on warm stone.
  FrostedPalette('copper', 'Copper', Color(0xFFC7470A)),
];

// In an app:
//
// final palette = frostedPalettes[4];
// FrostedApp(
//   theme: palette.theme(Brightness.light),
//   darkTheme: palette.theme(Brightness.dark),
//   home: const Home(),
// );
//
// A picker: FrostedRadioGroup<RawNamedPalette>(options: [for (final p in
// frostedPalettes) FrostedRadio(p.named, p.label, suffix:
// FrostedPaletteSwatch(p.named))], ...), as the example's settings do.
