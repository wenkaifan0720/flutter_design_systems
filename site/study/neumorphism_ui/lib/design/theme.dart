import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'palettes.dart' as colors;
import 'presets/neumorphic_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.neumorphicPalettes) entry,
];
final _styles = {for (final p in recipes.neumorphicPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

NeumorphicThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? NeumorphicThemeData.porcelain(brightness)
        : p.theme(brightness);
  }
  final base = colors.neumorphicPaletteTheme(palette!, brightness);
  return p == null ? base : p.style(base.colors);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
NeumorphicThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: NeumorphicDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.accent, theme.colors.background];
}
