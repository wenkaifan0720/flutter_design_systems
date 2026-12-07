import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/fluent2_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.fluent2Palettes) entry.named,
];
final _styles = {for (final p in recipes.fluent2Presets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

Fluent2ThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? Fluent2ThemeData.lapis(brightness) : p.theme(brightness);
  }
  final base = colors.fluent2Palettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.theme(brightness).copyWith(colors: base.colors);
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.brandBackground, theme.background];
}
