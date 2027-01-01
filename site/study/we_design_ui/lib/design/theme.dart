import 'package:ui_core/ui_core.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (id, label, _, _) in weAccents)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: siteSwatches(null, id, Brightness.light),
      darkSwatches: siteSwatches(null, id, Brightness.dark),
    ),
];

/// WeUI as everybody has it, and its care mode: stronger colours for whoever
/// reads with difficulty.
const siteStyles = <String, String>{'default': 'Default', 'care': 'Care mode'};

/// The system's own face, which a page brings along.
const _face = RawTypeface(family: 'Roboto');

WeThemeData siteTheme(String? style, String? palette, Brightness brightness) {
  final dark = brightness == Brightness.dark, care = style == 'care';
  final (_, _, light, night) = weAccents.firstWhere(
    (accent) => accent.$1 == palette,
    orElse: () => weAccents.first,
  );
  return dark
      ? WeThemeData.dark(accent: night, care: care, typeface: _face)
      : WeThemeData.light(accent: light, care: care, typeface: _face);
}

/// [siteTheme] for the device at [context].
WeThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(
  style,
  palette,
  brightness,
).copyWith(device: WeDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.accent, colors.page, colors.card];
}
