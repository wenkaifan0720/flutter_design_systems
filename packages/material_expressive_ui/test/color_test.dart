/// Color roles and contrast levels across the generated theme presets.
library;

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';

/// WCAG's contrast ratio of two opaque colours (ui_core's).
const _contrast = RawPalette.contrastRatio;

const _brightnesses = <Brightness>[Brightness.light, Brightness.dark];

void main() {
  test('copyWith replaces the roles given and keeps every other', () {
    final base = ExpressiveThemeData.baseline(Brightness.light).colors;
    const brand = Color(0xff006a60);
    final copy = base.copyWith(primary: brand, shadow: const Color(0xff000001));
    expect(copy.primary, brand);
    expect(copy.shadow, const Color(0xff000001));
    for (final role in ExpressiveColorRole.values) {
      if (role == ExpressiveColorRole.primary) continue;
      expect(copy.role(role), base.role(role), reason: role.name);
    }
    expect(base.copyWith(), base);
  });

  test("from(seed) takes Material's contrast level, standard by default", () {
    const seed = Color(0xff00695c);
    for (final brightness in Brightness.values) {
      ExpressiveColorScheme at(double level) => ExpressiveThemeData.from(
        seed: seed,
        brightness: brightness,
        contrastLevel: level,
      ).colors;
      final standard = ExpressiveThemeData.from(
        seed: seed,
        brightness: brightness,
      ).colors;
      expect(standard, at(0));
      expect(at(1), isNot(standard));
      // Raising contrast widens the primary pair.
      expect(
        _contrast(at(1).onPrimary, at(1).primary),
        greaterThan(_contrast(standard.onPrimary, standard.primary)),
      );
    }
    // Every level Material takes, reduced and between too, as given.
    ExpressiveColorScheme level(double contrast) =>
        ExpressiveThemeData.from(seed: seed, contrastLevel: contrast).colors;
    for (final contrast in const [-1.0, -.5, .3, .5]) {
      expect(level(contrast), isNot(level(0)), reason: '$contrast');
    }
    expect(
      _contrast(level(-1).onPrimary, level(-1).primary),
      lessThan(_contrast(level(0).onPrimary, level(0).primary)),
    );
  });

  test('from(seed) takes every Material scheme variant', () {
    const seed = Color(0xff00695c);
    final tonal = ExpressiveThemeData.from(seed: seed).colors;
    expect(
      ExpressiveThemeData.from(
        seed: seed,
        variant: ExpressiveSchemeVariant.tonalSpot,
      ).colors,
      tonal,
    );
    for (final variant in ExpressiveSchemeVariant.values) {
      if (variant == ExpressiveSchemeVariant.tonalSpot) continue;
      expect(
        ExpressiveThemeData.from(seed: seed, variant: variant).colors,
        isNot(tonal),
        reason: variant.name,
      );
    }
    final mono = ExpressiveThemeData.from(
      seed: seed,
      variant: ExpressiveSchemeVariant.monochrome,
    ).colors;
    expect(mono.primary.r, closeTo(mono.primary.g, .01));
    expect(mono.primary.g, closeTo(mono.primary.b, .01));
  });

  test('from(seed, harmonizeStatus) turns the status hues toward the seed', () {
    const seed = Color(0xffc2185b);
    final plain = ExpressiveThemeData.from(seed: seed);
    final turned = ExpressiveThemeData.from(seed: seed, harmonizeStatus: true);
    expect(plain.status, ExpressiveThemeData.baseline().status);
    expect(turned.status.success.color, isNot(plain.status.success.color));
    expect(turned.status.warning.color, isNot(plain.status.warning.color));
    expect(turned.colors, plain.colors);
  });

  group('baseline', () {
    test('is Compose\'s default scheme in both brightnesses', () {
      final light = ExpressiveThemeData.baseline(Brightness.light);
      final dark = ExpressiveThemeData.baseline(Brightness.dark);
      // The default light and dark palettes follow Material’s color schemes.
      expect(light.colors.primary, const Color(0xFF6750A4));
      expect(light.colors.onPrimaryContainer, const Color(0xFF4F378B));
      expect(light.colors.onSecondaryContainer, const Color(0xFF4A4458));
      expect(dark.colors.primary, const Color(0xFFD0BCFF));
      expect(dark.colors.onPrimaryContainer, const Color(0xFFEADDFF));
      expect(light.colors.surface, isNot(dark.colors.surface));
    });

    test('light is expressiveLightColorScheme(): four roles at tone 30', () {
      final light = ExpressiveThemeData.baseline(Brightness.light).colors;
      // ColorLightTokens has these at tone 10; expressiveLightColorScheme()
      // passes PaletteTokens.*30 instead.
      expect(light.onPrimaryContainer, const Color(0xFF4F378B));
      expect(light.onSecondaryContainer, const Color(0xFF4A4458));
      expect(light.onTertiaryContainer, const Color(0xFF633B48));
      expect(light.onErrorContainer, const Color(0xFF8C1D18));
      // The fixed roles keep ColorLightTokens' tone 10.
      expect(light.onPrimaryFixed, const Color(0xFF21005D));
    });

    test('surfaceTint is primary, as lightColorScheme() defaults it', () {
      for (final brightness in _brightnesses) {
        final c = ExpressiveThemeData.baseline(brightness).colors;
        expect(c.surfaceTint, c.primary);
      }
    });
  });

  group('the seeded themes', () {
    test('are the themes after baseline, the default', () {
      expect(testThemeIds, <String>[
        'baseline',
        'slate',
        'bloom',
        'grove',
        'ember',
        'tide',
      ]);
    });

    test('dark is its own scheme, not light inverted', () {
      for (final id in <String>['slate', 'bloom', 'grove', 'ember', 'tide']) {
        final light = testTheme(id, Brightness.light).colors;
        final dark = testTheme(id, Brightness.dark).colors;
        expect(dark.surface.computeLuminance(), lessThan(0.05));
        expect(light.surface.computeLuminance(), greaterThan(0.8));
        // The fixed roles keep their tone across brightnesses (their L*;
        // the 2025 tonal spot draws its dark palettes less chromatic, so
        // grove's fixed roles keep their tone, not their ARGB).
        expect(
          _tone(dark.primaryFixed),
          closeTo(_tone(light.primaryFixed), 0.5),
        );
        expect(
          _tone(dark.onTertiaryFixed),
          closeTo(_tone(light.onTertiaryFixed), 0.5),
        );
      }
    });
  });

  group('every preset in both brightnesses', () {
    for (final id in testThemeIds) {
      for (final brightness in _brightnesses) {
        final label = '$id ${brightness.name}';

        test('$label gives every ExpressiveColorRole, opaque', () {
          final c = testTheme(id, brightness).colors;
          for (final role in ExpressiveColorRole.values) {
            expect(c.role(role).a, 1, reason: role.name);
          }
          expect(c.shadow, const Color(0xFF000000));
          expect(c.scrim.a, 1);
        });
      }
    }
  });

  // Seeded themes include both regular and high-contrast palettes.
  group('contrast levels', () {
    test('every theme widens its primary pair at high contrast', () {
      for (final id in testThemeIds) {
        for (final brightness in _brightnesses) {
          final own = testTheme(id, brightness).colors;
          final high = testTheme(id, brightness, contrastLevel: 1).colors;
          expect(high, isNot(own), reason: '$id ${brightness.name}');
          expect(
            _contrast(high.onPrimary, high.primary),
            greaterThanOrEqualTo(_contrast(own.onPrimary, own.primary)),
            reason: '$id ${brightness.name}',
          );
        }
      }
    });

    test('only the colours move with the contrast level', () {
      for (final id in testThemeIds) {
        for (final brightness in _brightnesses) {
          final own = testTheme(id, brightness);
          expect(testTheme(id, brightness, contrastLevel: 0), own);
          final at = testTheme(id, brightness, contrastLevel: 1);
          final label = '$id ${brightness.name} at 1';
          // The id, motion, type and shapes stay.
          expect(
            at.copyWith(colors: own.colors, chartColors: own.chartColors),
            own,
            reason: label,
          );
          expect(at.colors, isNot(own.colors), reason: label);
        }
      }
      // Baseline, Compose's fixed scheme, takes other levels from its seed.
      for (final brightness in _brightnesses) {
        expect(
          ExpressiveThemeData.baseline(brightness, 1).colors,
          ExpressiveThemeData.from(
            seed: const Color(0xFF6750A4),
            brightness: brightness,
            contrastLevel: 1,
          ).colors,
        );
      }
    });
  });

  group('the contrast measure', () {
    test('is WCAG 2\'s ratio, whichever colour is lighter', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      expect(RawPalette.contrastRatio(black, white), closeTo(21, 1e-9));
      expect(RawPalette.contrastRatio(white, black), closeTo(21, 1e-9));
      expect(RawPalette.contrastRatio(white, white), 1);
    });

    test('names every pair below the levels asked, with its ratio', () {
      final c = ExpressiveThemeData.baseline(Brightness.light).colors;
      expect(c.contrastShortfalls(content: 1, boundary: 1), isEmpty);
      final strict = c.contrastShortfalls(content: 22, boundary: 22);
      expect(strict.keys, contains('content on primary'));
      expect(
        strict.keys,
        contains('onSurfaceVariant on surfaceContainerHighest'),
      );
      expect(strict['outline on surface'], _contrast(c.outline, c.surface));
    });
  });

  group('ExpressiveColorScheme', () {
    final c = ExpressiveThemeData.baseline(Brightness.light).colors;

    test('role() resolves a token\'s symbolic colour', () {
      expect(c.role(ExpressiveColorRole.primary), c.primary);
      expect(
        c.role(ExpressiveColorRole.surfaceContainerHigh),
        c.surfaceContainerHigh,
      );
      expect(
        c.role(ExpressiveColorRole.onTertiaryFixedVariant),
        c.onTertiaryFixedVariant,
      );
    });

    test('contentColorFor() pairs like Compose\'s', () {
      expect(c.contentColorFor(c.primary), c.onPrimary);
      expect(c.contentColorFor(c.secondaryContainer), c.onSecondaryContainer);
      expect(c.contentColorFor(c.surfaceContainerLowest), c.onSurface);
      expect(c.contentColorFor(c.primaryFixedDim), c.onPrimaryFixed);
      expect(c.contentColorFor(const Color(0x00123456)), isNull);
    });

    test('equality is by every role', () {
      final again = ExpressiveThemeData.baseline(Brightness.light);
      expect(again.colors, c);
      expect(again.colors.hashCode, c.hashCode);
      expect(testTheme('slate', Brightness.light).colors, isNot(c));
    });
  });

  group('ExpressiveColorScheme.lerp', () {
    final a = ExpressiveThemeData.baseline(Brightness.light).colors;
    final b = testTheme('bloom', Brightness.dark).colors;

    test('is each end at 0 and 1', () {
      expect(ExpressiveColorScheme.lerp(a, b, 0), a);
      expect(ExpressiveColorScheme.lerp(a, b, 1), b);
      expect(identical(ExpressiveColorScheme.lerp(a, a, 0.3), a), isTrue);
    });

    test('interpolates every role, as Color.lerp does', () {
      final half = ExpressiveColorScheme.lerp(a, b, 0.5);
      for (final role in ExpressiveColorRole.values) {
        expect(
          half.role(role),
          Color.lerp(a.role(role), b.role(role), 0.5),
          reason: role.name,
        );
      }
      expect(half.shadow, a.shadow);
    });

    test('clamps a spring\'s overshoot to the gamut', () {
      final over = ExpressiveColorScheme.lerp(a, b, 1.2);
      for (final role in ExpressiveColorRole.values) {
        final color = over.role(role);
        for (final channel in <double>[color.r, color.g, color.b, color.a]) {
          expect(channel, inInclusiveRange(0, 1), reason: role.name);
        }
      }
    });
  });
}

/// CIE L* of [c]: HCT's tone.
double _tone(Color c) {
  final y = c.computeLuminance();
  return y > 216 / 24389 ? 116 * math.pow(y, 1 / 3) - 16 : y * 24389 / 27;
}
