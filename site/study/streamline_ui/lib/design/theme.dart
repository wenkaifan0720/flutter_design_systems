import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;

/// Streamline's palettes, its own first.
final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.streamlinePalettes) entry.named,
];

const _effects = {
  'vivid': StreamlineEffects.vivid,
  'quiet': StreamlineEffects.quiet,
  'plain': StreamlineEffects.plain,
};

/// The Style menu: Streamline's effects, from vivid down to plain.
final siteStyles = <String, String>{
  'default': 'Default',
  'vivid': 'Vivid',
  'quiet': 'Quiet',
  'plain': 'Plain',
};

/// The theme for [style] on [palette] by [brightness].
StreamlineThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) => colors.streamlinePalettes
    .firstWhere(
      (entry) => entry.id == palette,
      orElse: () => colors.streamlinePalettes.first,
    )
    .theme(brightness, effects: _effects[style] ?? StreamlineEffects.standard);

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final c = siteTheme(style, palette, brightness).colors;
  return [c.accent, c.enamel, c.page];
}
