/// The colourways the tests run every part in: Keycap's own (classic) and
/// five an app could make, each moulded from an accent key and its alphas
/// through [KeycapThemeData.from], so every test proves that an app's own
/// colourways hold. The docs site carries the same five as copyable code.
library;

import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each colourway's accent key and alphas; classic is Keycap's own theme.
const Map<String, (String, Color?, Color?)> _colourways = {
  'classic': ('Classic', null, null),
  'retro': ('Retro', Color(0xFFE8892B), Color(0xFFF2EBDA)),
  'sage': ('Sage', Color(0xFF2F7D57), Color(0xFFE8F0E8)),
  'rose': ('Rose', Color(0xFFC2477A), Color(0xFFF5E6EA)),
  'lilac': ('Lilac', Color(0xFF6A4FC8), Color(0xFFECE8F6)),
  'ocean': ('Ocean', Color(0xFF0E7C86), Color(0xFFE6F1F3)),
};

/// The colourways' ids, classic first.
final List<String> testPresets = _colourways.keys.toList();

/// The colourways, classic first: each one's swatch is its accent key, a
/// modifier and an alpha, by day and by night.
final List<RawNamedPalette> testPalettes = [
  for (final MapEntry(key: id, value: (label, _, _)) in _colourways.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: _swatches(testTheme(id).colors),
      darkSwatches: _swatches(testTheme(id, Brightness.dark).colors),
    ),
];

List<Color> _swatches(KeycapColors c) => [
  c.accent.top,
  c.modifier.top,
  c.alpha.top,
];

final Map<(String, Brightness, RawDensity?), KeycapThemeData> _made = {};

/// [id]'s theme in [brightness]; the same arguments give the same instance.
KeycapThemeData testTheme(
  String id, [
  Brightness brightness = Brightness.light,
  RawDensity? density,
]) => _made[(id, brightness, density)] ??= switch (_colourways[id]) {
  null => throw ArgumentError.value(id, 'id'),
  (_, null, _) => KeycapThemeData.of(brightness, density: density),
  (_, final Color accent, final Color? alpha) => KeycapThemeData.from(
    brightness: brightness,
    accent: accent,
    alpha: alpha,
    density: density,
  ),
};
