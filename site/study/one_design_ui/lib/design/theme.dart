import 'package:one_design_ui/one_design_ui.dart';

import 'palettes.dart' as colors;

final sitePalettes = colors.onePalettes;

final Map<String, (String, OneFeel, OneBarPlace)> _styles = {
  'default': ('Default', const OneFeel(), OneBarPlace.floating),
  // No empty part over a page, tighter corners, a bar at the foot.
  'compact': (
    'Compact',
    const OneFeel(corners: 0.6, headroom: 0),
    OneBarPlace.fixed,
  ),
};

final siteStyles = <String, String>{
  for (final MapEntry(key: id, value: (name, _, _)) in _styles.entries)
    id: name,
};

/// One UI in [style] with the colours of [palette], for [brightness].
OneThemeData siteTheme(String? style, String? palette, Brightness brightness) {
  final (_, feel, bar) = _styles[style] ?? _styles['default']!;
  final own = colors.onePaletteColors(palette, brightness);
  return brightness == Brightness.dark
      ? OneThemeData.dark(colors: own, feel: feel, bar: bar)
      : OneThemeData.light(colors: own, feel: feel, bar: bar);
}

/// [siteTheme] for the device at [context].
OneThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(
  style,
  palette,
  brightness,
).copyWith(device: OneDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) => colors.paletteSwatches(palette, brightness);
