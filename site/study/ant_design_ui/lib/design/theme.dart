import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'presets/ant_presets.dart';
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (hue, label) in antPrimaries)
    RawNamedPalette(
      id: hue.name,
      label: label,
      swatches: siteSwatches(null, hue.name, Brightness.light),
      darkSwatches: siteSwatches(null, hue.name, Brightness.dark),
    ),
];

final siteStyles = <String, String>{
  'default': 'Default',
  for (final preset in antPresets) preset.id: preset.name,
};

AntThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness, {
  AntDensity density = AntDensity.standard,
}) {
  final chosen = antPrimaries
      .where((entry) => entry.$1.name == palette)
      .firstOrNull
      ?.$1;
  final preset = antPresets.where((entry) => entry.id == style).firstOrNull;
  if (preset != null) {
    return preset.theme(brightness, primary: chosen?.color, density: density);
  }
  final hue = chosen ?? AntHue.blue;
  return brightness == Brightness.dark
      ? AntThemeData.dark(primary: hue.color, density: density)
      : AntThemeData.light(primary: hue.color, density: density);
}

/// [siteTheme] as the device at [context] shows it, with what the page round it
/// has changed ([siteSettings]).
AntThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness, {
  AntDensity density = AntDensity.standard,
}) => siteSettings.on(
  context,
  siteTheme(
    style,
    palette,
    brightness,
    density: density,
  ).copyWith(device: AntDevice.adaptive(context)),
);

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.primary.base, colors.layout, colors.sider];
}
