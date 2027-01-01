import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart' as colors;
import 'presets/presets.dart' as recipes;
import 'settings.dart';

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

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
RetroDesktopThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: RetroDesktopDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.desktop, theme.colors.highlight, theme.colors.platinum];
}
