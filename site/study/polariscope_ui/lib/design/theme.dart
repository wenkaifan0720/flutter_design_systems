import 'package:polariscope_ui/polariscope_ui.dart';
// TEMPORARY, for the user's trial of the resting load by day (`dayhover=2`).
// ignore: implementation_imports
import 'package:polariscope_ui/src/material/surface.dart'
    show debugPolariscopeDayHover;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/polariscope_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.polariscopePalettes) entry.named,
];
final _styles = {for (final p in recipes.polariscopePresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

PolariscopeThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final base = colors.polariscopePalettes
      .firstWhere(
        (entry) => entry.id == palette,
        orElse: () => colors.polariscopePalettes.first,
      )
      .theme(brightness);
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  final theme = p == null ? base : p.style(base);
  if (Uri.base.query.split('&').contains('dayhover=2')) {
    debugPolariscopeDayHover = 2;
  }
  return _dye.isClear ? theme : theme.copyWith(dye: _dye);
}

/// The accent dye the page's query names (`accent=amber` or `accent=blue`);
/// clear plastic, Polariscope's own, otherwise.
final PolariscopeDye _dye = switch (Uri.base.query.split('&')) {
  final q when q.contains('accent=amber') => PolariscopeDye.amber,
  final q when q.contains('accent=blue') => PolariscopeDye.blue,
  _ => PolariscopeDye.clear,
};

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.key, theme.colors.plate, theme.colors.stage];
}
