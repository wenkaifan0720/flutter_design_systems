import 'package:carbon_ui/carbon_ui.dart';

import 'palettes.dart' as colors;
import 'presets/carbon_presets.dart' as recipes;

/// Carbon's six palettes, its own blue first.
final sitePalettes = <RawNamedPalette>[
  for (final accent in colors.carbonAccents) accent.named,
];

final _presets = {for (final p in recipes.carbonPresets) p.id: p};

/// Carbon's four themes as the site's styles: White, the look as it ships,
/// is the default.
final siteStyles = <String, String>{
  'default': recipes.carbonPresets.first.name,
  for (final p in recipes.carbonPresets.skip(1)) p.id: p.name,
};

recipes.CarbonPreset _preset(String? style) =>
    _presets[style] ?? recipes.carbonPresets.first;

/// The theme for [style] on [palette] in [brightness]. Each of Carbon's
/// themes has its pair in the other brightness (White with Gray 100, Gray 10
/// with Gray 90), as the presets give them.
CarbonThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final base = _preset(style).palette(brightness);
  final accent = colors.carbonAccents.where((a) => a.id == palette);
  return CarbonThemeData(
    colors: accent.isEmpty ? base : accent.first.colors(base),
  );
}

/// [siteTheme] for the device at [context].
CarbonThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return theme.copyWith(device: CarbonDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order. A style draws its
/// own theme in light and dark mode, so that Gray 90's chip shows Gray 90; with
/// no style, [brightness] picks the theme.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final own = style == null ? brightness : _preset(style).brightness;
  return colors.paletteSwatches(siteTheme(style, palette, own).colors);
}
