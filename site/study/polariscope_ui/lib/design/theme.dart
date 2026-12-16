import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/polariscope_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.polariscopePalettes) entry.named,
];
final _styles = {for (final p in recipes.polariscopePresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

/// STUDY: what the study's panel does to every theme.
PolariscopeThemeData Function(PolariscopeThemeData own)? studyTheme;

PolariscopeThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final base = colors.polariscopePalettes
      .firstWhere(
        (entry) => entry.id == palette,
        orElse: () => colors.polariscopePalettes.first,
      )
      .theme(brightness);
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  final own = p == null ? base : p.style(base);
  return studyTheme?.call(own) ?? own;
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.key, theme.colors.plate, theme.colors.stage];
}
