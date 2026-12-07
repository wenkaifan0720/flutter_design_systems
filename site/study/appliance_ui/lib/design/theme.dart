import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/appliance_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.appliancePalettes) entry.named,
];
final _styles = {for (final p in recipes.appliancePresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

ApplianceThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? ApplianceThemeData.fromPalette(
            ApplianceThemeData.defaultPalette,
            brightness,
          )
        : p.theme(brightness);
  }
  final base = colors.appliancePalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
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
  return [theme.colors.signal, theme.colors.surface];
}
