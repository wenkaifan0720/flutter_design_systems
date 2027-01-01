import 'package:terminal_ui/terminal_ui.dart';

import 'palettes.dart' as colors;
import 'presets/presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.termPalettes) entry,
];
final _styles = {for (final p in recipes.termStylePresets) p.palette.id: p};

/// The palettes drawn for one style, by the style's id: they stand in place
/// of [sitePalettes] there. The style's own colours come before them.
final siteStylePalettes = <String, List<RawNamedPalette>>{
  for (final MapEntry(key: id, value: style) in _styles.entries)
    if (style.palettes.isNotEmpty) id: style.palettes,
};

final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

TermThemeData siteTheme(String? style, String? palette, Brightness brightness) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (siteStylePalettes[style] case final own?) {
    return p!.theme(
      brightness,
      palette: own.where((entry) => entry.id == palette).firstOrNull,
    );
  }
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? TermThemeData.fromPalette(TermThemeData.defaultPalette, brightness)
        : p.theme(brightness);
  }
  final base = colors.termPaletteTheme(
    sitePalettes.firstWhere((entry) => entry.id == palette),
    brightness,
  );
  return p == null ? base : p.style(base);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
TermThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteSettings
    .on(context, siteTheme(style, palette, brightness))
    .copyWith(device: TermDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.accent, theme.background];
}
