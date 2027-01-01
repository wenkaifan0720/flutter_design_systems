import 'package:appliance_ui/appliance_ui.dart';

import 'palettes.dart' as colors;
import 'presets/appliance_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.appliancePalettes) entry.named,
];
final _styles = {for (final p in recipes.appliancePresets) p.id: p};

/// The palettes drawn for one style, by the style's id: they stand in place
/// of [sitePalettes] there. The style's own colours come before them.
final siteStylePalettes = <String, List<RawNamedPalette>>{
  for (final MapEntry(key: id, value: style) in _styles.entries)
    if (style.palettes.isNotEmpty)
      id: [
        for (final palette in style.palettes.skip(1))
          RawNamedPalette(
            id: palette.id,
            label: palette.name,
            swatches: _swatches(palette.colors(Brightness.light)),
            darkSwatches: _swatches(palette.colors(Brightness.dark)),
          ),
      ],
};

// The palettes of one style differ in the housing: its chips show that.
List<Color> _swatches(ApplianceColors colors) => [
  colors.signal,
  colors.housingTop,
];

final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

ApplianceThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  final own = siteStylePalettes[style];
  if (!(own ?? sitePalettes).any((entry) => entry.id == palette)) {
    return p == null
        ? ApplianceThemeData.fromPalette(
            ApplianceThemeData.defaultPalette,
            brightness,
          )
        : p.theme(brightness);
  }
  if (own != null) {
    return p!.style(recipes.appliancePresetPalette(palette!, brightness));
  }
  final base = colors.appliancePalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base.colors);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
ApplianceThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: ApplianceDevice.adaptive(context));
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return siteStylePalettes.containsKey(style)
      ? _swatches(colors)
      : [colors.signal, colors.surface];
}
