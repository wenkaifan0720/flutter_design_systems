// Lapis is the package default. The five additional palettes use the public
// fluent2_design_ui theme API and supply colours for light and dark mode.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One palette: its name and swatch for a picker, and its themes.
class Fluent2Palette {
  /// A palette of [brand]; a null brand is Fluent 2's own.
  const Fluent2Palette(this.id, this.label, this.brand);

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// The brand colour, at shade 80 of its ramp; null is Fluent 2's own.
  final Color? brand;

  /// The theme in [brightness], drawing [flavor]'s Fluent 2.
  Fluent2ThemeData theme(
    Brightness brightness, [
    Fluent2Flavor flavor = Fluent2Flavor.web,
  ]) {
    final brand = this.brand;
    return brand == null
        ? Fluent2ThemeData.lapis(brightness, flavor)
        : Fluent2ThemeData.from(
            brand: brand,
            brightness: brightness,
            id: id,
            flavor: flavor,
          );
  }

  /// The palette as a picker names and draws it.
  RawNamedPalette get named {
    final day = theme(Brightness.light);
    final night = theme(Brightness.dark);
    return RawNamedPalette(
      id: id,
      label: label,
      swatches: [day.colors.brandBackground, day.background],
      darkSwatches: [night.colors.brandBackground, night.background],
    );
  }
}

/// Lapis, the Fluent 2 default, followed by the five site palettes.
const List<Fluent2Palette> fluent2Palettes = [
  // Fluent's own blue, #0F6CBD: the package's default.
  Fluent2Palette('lapis', 'Lapis', null),
  // Fluent's indigo.
  Fluent2Palette('iris', 'Iris', Color(0xFF5B5FC7)),
  // A teal from Fluent's theme designer.
  Fluent2Palette('juniper', 'Juniper', Color(0xFF0D7579)),
  // An orange from the theme designer.
  Fluent2Palette('pumpkin', 'Pumpkin', Color(0xFFA74411)),
  // A magenta from the theme designer.
  Fluent2Palette('berry', 'Berry', Color(0xFFA53398)),
  // A grey from the theme designer.
  Fluent2Palette('flint', 'Flint', Color(0xFF5F656A)),
];

// In an app:
//
// final palette = fluent2Palettes[2];
// Fluent2App(
//   light: palette.theme(Brightness.light),
//   dark: palette.theme(Brightness.dark),
//   home: const HomePage(),
// );
