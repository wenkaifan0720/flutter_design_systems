import 'package:gloss_ui/gloss_ui.dart';

import 'palettes.dart' as colors;
import 'presets/porcelain.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.glossPalettes) entry.named,
];
final _styles = {for (final p in recipes.PorcelainEdition.values) p.name: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1))
    id: p.name[0].toUpperCase() + p.name.substring(1),
};

GlossThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? GlossThemeData.jade(brightness)
        : recipes.porcelainEdition(p, brightness);
  }
  final base = colors.glossPalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null
      ? base
      : recipes.porcelainEdition(p, brightness).copyWith(colors: base.colors);
}
