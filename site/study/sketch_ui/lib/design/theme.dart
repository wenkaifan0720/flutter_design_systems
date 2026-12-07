import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/sketch_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.sketchPalettes) entry.named,
];
final _styles = {for (final p in recipes.sketchPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

SketchThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? SketchThemeData.of(brightness) : p.theme(brightness);
  }
  final base = brightness == Brightness.dark
      ? colors.sketchPalettes
            .firstWhere((entry) => entry.named.id == palette)
            .nightTheme
      : colors.sketchPalettes
            .firstWhere((entry) => entry.named.id == palette)
            .dayTheme;
  return p == null ? base : p.style(base.colors);
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.accent, theme.colors.pencil, theme.colors.paper];
}
