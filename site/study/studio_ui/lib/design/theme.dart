import 'package:studio_ui/studio_ui.dart';

import 'palettes.dart' as colors;
import 'presets/presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.palettes()) entry,
];
final _styles = {
  for (final p in recipes.studioPresets)
    p.name.toLowerCase().replaceAll(' ', '-'): p,
};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries) id: p.name,
};

StudioThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? StudioThemeData.anodised(brightness)
        : recipes.presetTheme(p, brightness);
  }
  final base = switch (palette) {
    'cobalt' => colors.cobalt(brightness),
    'teal' => colors.teal(brightness),
    'moss' => colors.moss(brightness),
    'violet' => colors.violet(brightness),
    'graphite' => colors.graphite(brightness),
    _ => StudioThemeData.anodised(brightness),
  };
  return p == null ? base : p.style(base);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
StudioThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: StudioDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.indicator, theme.colors.panel];
}
