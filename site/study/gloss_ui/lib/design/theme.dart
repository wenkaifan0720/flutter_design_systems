import 'package:gloss_ui/gloss_ui.dart';

import 'palettes.dart' as colors;
import 'presets/grand_piano.dart' as piano;
import 'presets/porcelain.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.glossPalettes) entry.named,
];
const _styles = recipes.porcelainEditions;

/// The palettes of a style that doesn't take [sitePalettes], by its id. Grand
/// piano is lacquer and ivory, and takes no other.
const siteStylePalettes = <String, List<RawNamedPalette>>{'grand_piano': []};

final siteStyles = <String, String>{
  'default': 'Default',
  for (final id in _styles.keys.skip(1))
    id: id[0].toUpperCase() + id.substring(1).replaceAll('_', ' '),
};

GlossThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (siteStylePalettes.containsKey(style) ||
      !sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? GlossThemeData.jade(brightness) : p(brightness);
  }
  final base = colors.glossPalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p(brightness).copyWith(colors: base.colors);
}

/// The theme of the app's bars over a page in [page]: the toolbar and the source
/// list, or a phone's two bars.
GlossThemeData siteBarTheme(
  BuildContext context,
  String? style,
  GlossThemeData page,
) => style == 'grand_piano'
    ? siteSettings.on(context, piano.grandPianoCase(page))
    : page;

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
GlossThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: GlossDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.jade, theme.colors.page];
}
