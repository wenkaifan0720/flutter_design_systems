import 'package:hologram_ui/hologram_ui.dart';

import 'palettes.dart' as colors;
import 'presets/hologram_presets.dart' as recipes;

final sitePalettes = colors.hologramPalettes;
final _styles = {for (final p in recipes.hologramPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

/// Hologram in [style] on [palette] by [brightness].
HologramThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final effects = siteStyles.containsKey(style)
      ? (_styles[style]?.effects ?? HologramEffects.calm)
      : HologramEffects.calm;
  final c = colors.hologramPaletteColors(palette, brightness);
  return brightness == Brightness.dark
      ? HologramThemeData.night(colors: c, effects: effects)
      : HologramThemeData.day(colors: c, effects: effects);
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) => colors.paletteSwatches(siteTheme(style, palette, brightness).colors);
