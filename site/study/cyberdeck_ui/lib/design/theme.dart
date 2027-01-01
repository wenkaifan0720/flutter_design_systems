import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'palettes.dart' as colors;
import 'presets/cyberdeck_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.cyberdeckPalettes) entry,
];
final _styles = {for (final p in recipes.cyberdeckPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

CyberdeckThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? CyberdeckThemeData.fromPalette(
            CyberdeckThemeData.defaultPalette,
            brightness,
          )
        : p.theme(brightness);
  }
  final base = colors.cyberdeckPreset(palette!, brightness);
  return p == null ? base : p.style(base.colors);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
CyberdeckThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: CyberdeckDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  return colors.paletteSwatches(siteTheme(style, palette, brightness).colors);
}
