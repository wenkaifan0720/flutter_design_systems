import 'package:comic_ui/comic_ui.dart';

import 'palettes.dart' as colors;
import 'presets/presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.printRunPalettes) entry,
];
final _styles = {for (final p in recipes.comicStylePresets) p.palette.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

ComicThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? ComicThemeData.fromPalette(ComicThemeData.defaultPalette, brightness)
        : p.theme(brightness);
  }
  final base = colors.printRunTheme(palette!, brightness);
  return p == null ? base : p.style(base);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
ComicThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteSettings
    .on(context, siteTheme(style, palette, brightness))
    .copyWith(device: ComicDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [
    theme.colors.primary,
    theme.colors.caption,
    theme.colors.shade,
    theme.colors.background,
  ];
}
