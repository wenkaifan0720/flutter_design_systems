import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart' as colors;
import 'presets/presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  RetroDesktopThemeData.defaultPalette,
  for (final entry in colors.editions) entry.named,
];
final _styles = {
  for (final p in recipes.retroDesktopPresets)
    p.name.toLowerCase().replaceAll(' ', '-'): p,
};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries) id: p.name,
};

RetroDesktopThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? RetroDesktopThemeData.fromPalette(
            RetroDesktopThemeData.defaultPalette,
            brightness,
          )
        : recipes.presetTheme(p, brightness);
  }
  final base = palette == 'classic'
      ? RetroDesktopThemeData.classic(brightness)
      : colors.editions
            .firstWhere((entry) => entry.id == palette)
            .theme(brightness);
  return p == null ? base : p.style(base);
}
