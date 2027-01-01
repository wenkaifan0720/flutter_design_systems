import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';
import 'settings.dart';

// Four colours that tell the palettes apart.
List<Color> _chip(AuroraLights lights) => [
  lights.green,
  lights.blue,
  lights.violet,
  lights.rose,
];

final sitePalettes = <RawNamedPalette>[
  for (final p in northernLightsPalettes)
    RawNamedPalette(
      id: p.id,
      label: p.label,
      swatches: _chip(p.lights),
      darkSwatches: _chip(p.lights),
    ),
];

const siteStyles = <String, String>{
  'default': 'Default',
  'quiet': 'Quiet',
  'line': 'Line',
  'plain': 'Plain',
};

AuroraThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final lights = northernLightsPalettes
      .firstWhere(
        (entry) => entry.id == palette,
        orElse: () => northernLightsPalettes.first,
      )
      .lights;
  final effects = switch (style) {
    'quiet' => AuroraEffects.quiet,
    'line' => AuroraEffects.line,
    'plain' => AuroraEffects.plain,
    _ => AuroraEffects.full,
  };
  return brightness == Brightness.dark
      ? AuroraThemeData.dark(lights: lights, effects: effects)
      : AuroraThemeData.light(lights: lights, effects: effects);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
AuroraThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteSettings
    .on(context, siteTheme(style, palette, brightness))
    .copyWith(device: AuroraDevice.adaptive(context));

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return style == 'plain'
      ? [theme.colors.ink, theme.colors.panel, theme.colors.ground]
      : _chip(theme.lights);
}
