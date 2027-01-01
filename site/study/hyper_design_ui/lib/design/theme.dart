import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'palettes.dart' as colors;
import 'presets/hyper_presets.dart' as presets;

final sitePalettes = colors.hyperPalettes;

/// The look as it ships, then the presets.
const siteStyles = <String, String>{
  'default': 'Default',
  'compact': 'Compact',
  'square': 'Square',
  'tint': 'Tint',
};

/// Hyper in [style] with the accent of [palette], for [brightness].
HyperThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  // Blue is the package's own accent; Square brings black in its place.
  final own =
      !sitePalettes.any((entry) => entry.id == palette) ||
      (palette == 'blue' && style != 'square');
  final accent = own ? null : colors.hyperPaletteAccent(palette, brightness);
  switch (style) {
    case 'compact':
      return presets.compactTheme(brightness, accent: accent);
    case 'square':
      return presets.squareTheme(brightness, accent: accent);
    case 'tint':
      return presets.tintTheme(brightness, accent: accent);
  }
  final feel = HyperFeel.standard.copyWith(accent: accent);
  return brightness == Brightness.dark
      ? HyperThemeData.dark(feel: feel)
      : HyperThemeData.light(feel: feel);
}

/// [siteTheme] for the device at [context].
HyperThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(
  style,
  palette,
  brightness,
).copyWith(device: HyperDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// accent, a card and the page.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [
    theme.feel.accent ?? theme.colors.accent,
    theme.colors.card,
    theme.colors.page,
  ];
}
