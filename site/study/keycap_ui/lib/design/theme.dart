import 'package:keycap_ui/keycap_ui.dart';

import 'palettes.dart' as colors;
import 'presets/keycap_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.keycapColourways) entry.named,
];
final _styles = {for (final p in recipes.keycapPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

KeycapThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? KeycapThemeData.of(brightness) : p.theme(brightness);
  }
  final base = colors.keycapColourways
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base.colors, brightness);
}
