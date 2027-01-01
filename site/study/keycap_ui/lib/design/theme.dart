import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/keycap_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.keycapColourways) entry.named,
];
final _styles = {for (final p in recipes.keycapPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

KeycapThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? KeycapThemeData.of(brightness) : p.theme(brightness);
  }
  final base = colors.keycapColourways
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p.style(base.colors, brightness);
}

/// [siteTheme] with what the page round it has changed ([siteSettings]), for
/// the device at [context].
KeycapThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
  return theme.copyWith(device: KeycapDevice.adaptive(context));
}

/// [theme] with Stint's quiet keys. A page of an app has more to read than to
/// press: its keys lie shallow in the colour of what they stand on, the main
/// action alone is a full key, and tabs share one tray.
KeycapThemeData quietKeys(KeycapThemeData theme) {
  KeycapStyle keys(KeycapStrength strength, KeycapStyle? style) =>
      KeycapButton.styleFrom(strength: strength).merge(style);
  const half = KeycapStrength.half;
  return theme.copyWith(
    strength: KeycapStrength.low,
    buttonStyle: keys(half, theme.buttonStyle),
    modifierButtonStyle: keys(half, theme.modifierButtonStyle),
    accentButtonStyle: keys(KeycapStrength.full, theme.accentButtonStyle),
    iconButtonStyle: keys(half, theme.iconButtonStyle),
    keyRowStyle: keys(half, theme.keyRowStyle),
    navigationStyle: keys(half, theme.navigationStyle),
    confirmStyle: keys(half, theme.confirmStyle),
    sockets: false,
    tabTray: true,
    backlight: theme.backlight.copyWith(mainOnly: true),
  );
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [
    theme.colors.accent.top,
    theme.colors.modifier.top,
    theme.colors.alpha.top,
  ];
}
