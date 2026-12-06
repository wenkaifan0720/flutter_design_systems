/// The palettes the tests run every part in: Fluent 2's own and five an app
/// could make, each from one brand colour through [Fluent2ThemeData.from],
/// so every test proves that an app's own palettes hold. The docs site
/// carries the same five as copyable code.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each palette's brand colour, at shade 80 of its ramp; lapis is Fluent 2's
// own theme.
const Map<String, (String, Color?)> _palettes = {
  'lapis': ('Lapis', null),
  'iris': ('Iris', Color(0xFF5B5FC7)),
  'juniper': ('Juniper', Color(0xFF0D7579)),
  'pumpkin': ('Pumpkin', Color(0xFFA74411)),
  'berry': ('Berry', Color(0xFFA53398)),
  'flint': ('Flint', Color(0xFF5F656A)),
};

/// The palettes, Fluent 2's own first: each one's swatch is its theme's brand
/// fill and ground, by day and by night.
final List<RawNamedPalette> testPalettes = [
  for (final MapEntry(key: id, value: (label, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [
        testTheme(id).colors.compoundBrandBackground,
        testTheme(id).background,
      ],
      darkSwatches: [
        testTheme(id, Brightness.dark).colors.compoundBrandBackground,
        testTheme(id, Brightness.dark).background,
      ],
    ),
];

final Map<(String, Brightness, Fluent2Flavor), Fluent2ThemeData> _made = {};

/// [id]'s theme in [brightness], drawing [flavor]'s Fluent 2; the same
/// arguments give the same instance.
Fluent2ThemeData testTheme(
  String id, [
  Brightness brightness = Brightness.light,
  Fluent2Flavor flavor = Fluent2Flavor.web,
]) => _made[(id, brightness, flavor)] ??= id == 'lapis'
    ? Fluent2ThemeData.lapis(brightness, flavor)
    : Fluent2ThemeData.from(
        brand: _palettes[id]?.$2 ?? (throw ArgumentError.value(id, 'id')),
        brightness: brightness,
        id: id,
        flavor: flavor,
      );
