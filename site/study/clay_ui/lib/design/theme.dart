import 'package:clay_ui/clay_ui.dart';

import 'palettes.dart' as colors;
import 'presets/clay_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.clayPalettes) entry.named,
];
final _styles = {for (final p in recipes.clayPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

ClayThemeData siteTheme(String? style, String? palette, Brightness brightness) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? ClayThemeData.fromPalette(ClayThemeData.defaultPalette, brightness)
        : p.theme(brightness);
  }
  final base = colors.clayPalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base.colors);
}
