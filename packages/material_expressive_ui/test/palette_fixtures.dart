/// The themes the tests run every part in: Expressive's own (Baseline) and
/// five an app could make, each baked from one seed by Expressive's theme
/// tool and built as an app builds its own, through
/// [ExpressiveThemeData.fromBaked], so every test proves that an app's own
/// palettes hold. The docs site carries the same five as copyable code.
library;

import 'package:material_expressive_ui/material_expressive_parts.dart';

import 'baked_presets.dart';

/// The six baked records by id, Baseline first.
const Map<String, ExpressiveBakedTheme> testBakedThemes = {
  'baseline': expressiveBaselineTheme,
  'slate': expressiveSlateTheme,
  'bloom': expressiveBloomTheme,
  'grove': expressiveGroveTheme,
  'ember': expressiveEmberTheme,
  'tide': expressiveTideTheme,
};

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
final List<String> testThemeIds = List.unmodifiable(testBakedThemes.keys);

/// [baked] as the spec an app writes: the record the theme tool bakes.
ExpressiveThemeSpec _specOf(ExpressiveBakedTheme baked) => ExpressiveThemeSpec(
  id: baked.id,
  seed: baked.seed,
  variant: ExpressiveSchemeVariant.values.byName(baked.variant),
  contrast: baked.contrast,
  motion: ExpressiveMotionScheme.values.byName(baked.motion.scheme),
  expression: ExpressiveExpression.values.byName(baked.expression),
  light: baked.colors.light,
  dark: baked.colors.dark,
  statusLight: baked.colors.statusLight,
  statusDark: baked.colors.statusDark,
);

final Map<(String, Brightness, double), ExpressiveThemeData> _made = {};

/// [id]'s theme in [brightness] at [contrastLevel] (0 or 1); the same
/// arguments give the same instance. At contrast 1 an app's theme takes the
/// level its record bakes.
ExpressiveThemeData testTheme(
  String id,
  Brightness brightness, {
  double contrastLevel = 0,
}) {
  final baked = testBakedThemes[id];
  if (baked == null) throw ArgumentError.value(id, 'id');
  return _made[(id, brightness, contrastLevel)] ??= _chartOf(
    id,
    brightness,
    id == 'baseline'
        ? ExpressiveThemeData.baseline(brightness, contrastLevel)
        : contrastLevel == 0
        ? ExpressiveThemeData.fromBaked(_specOf(baked), brightness)
        : ExpressiveThemeData.fromBaked(_specOf(baked), brightness).copyWith(
            colors: expressiveBakedAtContrast(baked, contrastLevel)
                ? expressiveResolveColors(
                    baked,
                    brightness,
                    contrast: contrastLevel,
                  )
                : ExpressiveThemeData.from(
                    seed: Color(baked.seed),
                    brightness: brightness,
                    contrastLevel: contrastLevel,
                    variant: ExpressiveSchemeVariant.values.byName(
                      baked.variant,
                    ),
                  ).colors,
          ),
  );
}

/// [theme] with the chart colours its palette sets where the roles alone
/// would not read: by night bloom's and ember's vibrant primary containers
/// are bright, so a series of light ink is lost on a band of them; their
/// band takes the deep secondary container, which both series read on and
/// which stands off the page.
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
