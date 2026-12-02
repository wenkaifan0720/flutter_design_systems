import 'package:brutal_ui/brutal_ui.dart';

import 'palettes.dart' as colors;
import 'presets/brutal_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.brutalPalettes) entry.named,
];
final _styles = {for (final p in recipes.brutalPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

BrutalThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? BrutalThemeData.fromPalette(
            BrutalThemeData.defaultPalette,
            brightness,
          )
        : p.theme(brightness);
  }
  final base = colors.brutalPalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base.colors);
}
