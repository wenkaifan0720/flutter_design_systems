/// The themes the tests run every part in: Expressive's own (Baseline) and
/// five an app could make, each written out role by role
/// (`palette_colors.dart`) and built as an app builds its own, through the
/// [ExpressiveThemeData] constructor, so every test proves that an app's own
/// palettes hold. The docs site carries the same five as copyable code.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_colors.dart';

// Each theme's label.
const Map<String, String> _labels = {
  'baseline': 'Baseline',
  'slate': 'Slate',
  'bloom': 'Bloom',
  'grove': 'Grove',
  'ember': 'Ember',
  'tide': 'Tide',
};

/// The themes' ids, the default (Baseline) first.
final List<String> testThemeIds = List.unmodifiable(_labels.keys);

final Map<(String, Brightness, double), ExpressiveThemeData> _made = {};

/// [id]'s theme in [brightness] at [contrastLevel] (0 or 1); the same
/// arguments give the same instance. At contrast 1 a palette takes its tuned
/// high-contrast colours; any other level takes the colours its seed makes.
ExpressiveThemeData testTheme(
  String id,
  Brightness brightness, {
  double contrastLevel = 0,
}) {
  if (!_labels.containsKey(id)) throw ArgumentError.value(id, 'id');
  return _made[(id, brightness, contrastLevel)] ??= _chartOf(
    id,
    brightness,
    id == 'baseline'
        ? ExpressiveThemeData.baseline(brightness, contrastLevel)
        : _paletteTheme(id, brightness, contrastLevel),
  );
}

ExpressiveThemeData _paletteTheme(
  String id,
  Brightness brightness,
  double contrastLevel,
) {
  final p = testPaletteRecords[id]!;
  final light = brightness == Brightness.light;
  final high = light ? p.lightHigh : p.darkHigh;
  return ExpressiveThemeData(
    id: id,
    brightness: brightness,
    colors: switch (contrastLevel) {
      0 => light ? p.light : p.dark,
      1 when high != null => high,
      _ => ExpressiveThemeData.from(
        seed: Color(p.seed),
        brightness: brightness,
        contrastLevel: contrastLevel,
        variant: p.variant,
      ).colors,
    },
    type: ExpressiveThemeData.baseline(brightness).type,
    motion: ExpressiveMotion(scheme: p.motion),
    status: light ? p.lightStatus : p.darkStatus,
  );
}

/// [theme] with the chart colours its palette sets where the roles alone
/// would not read: by night bloom's and ember's vibrant primary containers
/// are bright, so a light series is lost on a band of them; their band takes
/// the deep secondary container, which both series read on and which stands
/// off the page.
ExpressiveThemeData _chartOf(
  String id,
  Brightness brightness,
  ExpressiveThemeData theme,
) => switch ((id, brightness)) {
  ('bloom' || 'ember', Brightness.dark) => theme.copyWith(
    chartColors: ExpressiveChartColors(band: theme.colors.secondaryContainer),
  ),
  _ => theme,
};

/// The palettes, the default first: each one's primary and surface, by day
/// and by night.
final List<RawNamedPalette> testPalettes = [
  for (final id in testThemeIds)
    RawNamedPalette(
      id: id,
      label: _labels[id]!,
      swatches: [
        testTheme(id, Brightness.light).colors.primary,
        testTheme(id, Brightness.light).colors.surface,
      ],
      darkSwatches: [
        testTheme(id, Brightness.dark).colors.primary,
        testTheme(id, Brightness.dark).colors.surface,
      ],
    ),
];

/// [palette]'s theme in [brightness] at [contrastLevel]: one of
/// [testPalettes] is that theme, an app's own is
/// [ExpressiveThemeData.from] its first swatch.
ExpressiveThemeData testPaletteTheme(
  RawNamedPalette palette,
  Brightness brightness, {
  double contrastLevel = 0,
}) => testPalettes.contains(palette)
    ? testTheme(palette.id, brightness, contrastLevel: contrastLevel)
    : ExpressiveThemeData.from(
        seed: palette.swatchesFor(brightness).first,
        brightness: brightness,
        contrastLevel: contrastLevel,
      );
