import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'presets/spectrum_presets.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (hue, label) in spectrumAccents)
    RawNamedPalette(
      id: hue.name,
      label: label,
      swatches: siteSwatches(null, hue.name, Brightness.light),
      darkSwatches: siteSwatches(null, hue.name, Brightness.dark),
    ),
];

final siteStyles = <String, String>{
  'default': 'Default',
  for (final preset in spectrumPresets) preset.id: preset.name,
};

SpectrumThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final accent = spectrumAccents
      .where((entry) => entry.$1.name == palette)
      .firstOrNull
      ?.$1;
  final preset = spectrumPresets
      .where((entry) => entry.id == style)
      .firstOrNull;
  if (preset != null) return preset.theme(brightness, accent: accent);
  return brightness == Brightness.dark
      ? SpectrumThemeData.dark(accent: accent)
      : SpectrumThemeData.light(accent: accent);
}

/// [siteTheme] in the sizes of the device at [context].
SpectrumThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(
  style,
  palette,
  brightness,
).copyWith(device: SpectrumDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.fill(colors.accent), colors.neutral, colors.layer1];
}
