// Carbon's themes, as an app picks one with the look's public API only:
// each preset is one of Carbon's four themes (Carbon's "Themes": White,
// Gray 10, Gray 90, Gray 100), shown in its own brightness, with its Carbon
// pair in the other (White with Gray 100, Gray 10 with Gray 90). An app that
// wants its own colours starts from CarbonThemeData.fromPalette, or
// CarbonColors.from or copyWith (README "Make it yours"); none of these is
// part of the package's API.
import 'package:carbon_ui/carbon_ui.dart';

/// A preset: one of Carbon's themes.
class CarbonPreset {
  /// A preset called [name].
  const CarbonPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.brightness,
    required this.palette,
  });

  /// A short id (`white`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// The brightness its theme is drawn for.
  final Brightness brightness;

  /// Its colours in light or dark mode.
  final CarbonColors Function(Brightness brightness) palette;

  /// The preset whole.
  CarbonThemeData theme(Brightness brightness) =>
      CarbonThemeData(colors: palette(brightness));
}

/// White in light mode and Gray 100 in dark mode (the look as it ships).
CarbonColors whitePalette(Brightness brightness) =>
    brightness == Brightness.light ? CarbonColors.white : CarbonColors.g100;

/// Gray 10 in light mode and Gray 90 in dark mode.
CarbonColors g10Palette(Brightness brightness) =>
    brightness == Brightness.light ? CarbonColors.g10 : CarbonColors.g90;

/// Carbon's four themes, the default first.
const carbonPresets = <CarbonPreset>[
  CarbonPreset(
    id: 'white',
    name: 'White',
    description: "Carbon's White theme; Gray 100 when the app is dark.",
    brightness: Brightness.light,
    palette: whitePalette,
  ),
  CarbonPreset(
    id: 'g10',
    name: 'Gray 10',
    description: "Carbon's Gray 10 theme; Gray 90 when the app is dark.",
    brightness: Brightness.light,
    palette: g10Palette,
  ),
  CarbonPreset(
    id: 'g90',
    name: 'Gray 90',
    description: "Carbon's Gray 90 theme; Gray 10 when the app is light.",
    brightness: Brightness.dark,
    palette: g10Palette,
  ),
  CarbonPreset(
    id: 'g100',
    name: 'Gray 100',
    description: "Carbon's Gray 100 theme; White when the app is light.",
    brightness: Brightness.dark,
    palette: whitePalette,
  ),
];

/// The docs site's palettes, colours only: Carbon's four themes, each with
/// its pair.
final carbonSitePalettes = <String, CarbonColors Function(Brightness)>{
  for (final preset in carbonPresets) preset.id: preset.palette,
};
