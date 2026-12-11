import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/pixel_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.pixelPalettes) entry.named,
];
final _styles = {for (final p in recipes.pixelPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

PixelThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final base = colors.pixelPalettes
      .firstWhere(
        (entry) => entry.id == palette,
        orElse: () => colors.pixelPalettes.first,
      )
      .theme(brightness);
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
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
  return [
    theme.colors.fill.face,
    theme.colors.surface.face,
    theme.colors.background,
  ];
}
