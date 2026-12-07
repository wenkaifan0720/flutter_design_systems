// Clay's own palette and five an app builds on the public API
// (test/palettes.dart, the five that left the package in 1.0.0), each a clay
// of its own at Clay's tones with a key of its own, by day and by night: a
// custom palette built as the docs show keeps Clay's tones.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

void main() {
  test("six palettes, Clay's own first", () {
    expect(
      [for (final p in clayPalettes) p.id],
      ['clay', 'mint', 'sky', 'butter', 'peach', 'lavender'],
    );
  });

  for (final b in Brightness.values) {
    final own = b == Brightness.dark
        ? const ClayColors.dark()
        : const ClayColors.light();

    test("${b.name}: clay is Clay's own", () {
      expect(clay.theme(b).colors, own);
      expect(ClayThemeData.clay(b).colors, own);
      expect(
        ClayThemeData.fromPalette(ClayThemeData.defaultPalette, b).colors,
        own,
      );
    });

    test('${b.name}: each palette its own key', () {
      final keys = {
        for (final palette in clayPalettes) palette.theme(b).colors.accent,
      };
      expect(keys, hasLength(clayPalettes.length));
    });

    for (final palette in clayPalettes) {
      final name = palette.id;
      final c = palette.theme(b).colors;

      test('${b.name}, $name: its theme wears its colours', () {
        expect(c, b == Brightness.dark ? palette.night : palette.day);
        expect(c.brightness, b);
      });

      test("${b.name}, $name: its clay at Clay's own tones", () {
        double gap(
          ClayColors p,
          Color Function(ClayColors) a,
          Color Function(ClayColors) z,
        ) => RawPalette.contrastRatio(a(p), z(p));
        for (final (pair, a, z)
            in <
              (String, Color Function(ClayColors), Color Function(ClayColors))
            >[
              ('ink on ground', (p) => p.text, (p) => p.background),
              ('secondary on clay', (p) => p.textSecondary, (p) => p.clay),
              ('secondary on well', (p) => p.textSecondary, (p) => p.well),
              (
                'disabled on ground',
                (p) => p.textDisabled,
                (p) => p.background,
              ),
              ('clay on ground', (p) => p.clay, (p) => p.background),
              ('well on ground', (p) => p.well, (p) => p.background),
            ]) {
          final mine = gap(own, a, z);
          expect(gap(c, a, z), closeTo(mine, mine * 0.02), reason: pair);
        }
      });
    }
  }
}
