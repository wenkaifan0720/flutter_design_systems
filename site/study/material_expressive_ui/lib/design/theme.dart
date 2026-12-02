import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palettes.dart' as colors;
import 'presets/expressive_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.expressivePalettes) entry.named,
];
final _styles = {for (final p in recipes.expressivePresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

ExpressiveThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? ExpressiveThemeData.baseline(brightness)
        : p.theme(brightness);
  }
  final base = colors.expressivePalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base);
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.primary, theme.colors.background];
}
