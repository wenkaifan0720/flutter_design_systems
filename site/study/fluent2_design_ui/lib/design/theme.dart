import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'palettes.dart' as colors;
import 'presets/fluent2_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.fluent2Palettes) entry.named,
];
final _styles = {for (final p in recipes.fluent2Presets) p.id: p};

/// The palettes of a style that doesn't take [sitePalettes], by its id. High
/// contrast has its own few colours, and takes no other.
const siteStylePalettes = <String, List<RawNamedPalette>>{'high_contrast': []};

final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

Fluent2ThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (siteStylePalettes.containsKey(style) ||
      !sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? Fluent2ThemeData.lapis(brightness) : p.theme(brightness);
  }
  final base = colors.fluent2Palettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.theme(brightness).copyWith(colors: base.colors);
}

/// [siteTheme] as the device at [context] shows it, with what the page round it
/// has changed ([siteSettings]). A style for Windows stays one everywhere.
Fluent2ThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return siteSettings.on(
    context,
    theme.device == Fluent2Device.web
        ? theme.copyWith(device: Fluent2Device.adaptive(context))
        : theme,
  );
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.brandBackground, theme.background];
}
