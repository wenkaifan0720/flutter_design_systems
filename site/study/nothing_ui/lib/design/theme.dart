import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final p in nothingPalettes)
    RawNamedPalette(
      id: p.id,
      label: p.label,
      swatches: siteSwatches(null, p.id, Brightness.light),
      darkSwatches: siteSwatches(null, p.id, Brightness.dark),
    ),
];

const siteStyles = <String, String>{
  'default': 'Dots and slab',
  'plain': 'Plain',
  'square': 'Square',
};

NothingThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final accent = nothingPalettes
      .where((entry) => entry.id == palette)
      .firstOrNull
      ?.accent;
  final plain = style == 'plain';
  final make = brightness == Brightness.dark
      ? NothingThemeData.dark
      : NothingThemeData.light;
  return make(
    accent: accent,
    titles: plain ? NothingTitles.plain : NothingTitles.slab,
    figures: plain ? NothingFigures.plain : NothingFigures.dots,
    corners: style == 'square'
        ? const NothingCorners.all(4)
        : const NothingCorners(),
  );
}

/// [siteTheme] for the device at [context].
NothingThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(
  style,
  palette,
  brightness,
).copyWith(device: NothingDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.accent, colors.main, colors.card, colors.page];
}
