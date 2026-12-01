// The six palettes the tests run in (testThemeIds): Baseline first,
// Compose's own scheme and the package's one theme, then five an app grows
// from a seed (slate, bloom, grove, ember and tide). Each is its own seed,
// built by day and by night, at standard contrast and at high.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';

void main() {
  test('six palettes by name, baseline first', () {
    expect([for (final p in testPalettes) p.id], testThemeIds);
    expect(
      [for (final p in testPalettes) p.label],
      ['Baseline', 'Slate', 'Bloom', 'Grove', 'Ember', 'Tide'],
    );
  });

  for (final b in Brightness.values) {
    test('${b.name}: a palette shows its theme\'s primary and surface', () {
      for (final p in testPalettes) {
        final colors = testTheme(p.id, b).colors;
        expect(p.swatchesFor(b), [
          colors.primary,
          colors.surface,
        ], reason: p.id);
        expect(testPaletteTheme(p, b), testTheme(p.id, b));
      }
    });
  }

  test("an app's own palette seeds its scheme", () {
    const own = RawNamedPalette(
      id: 'teal',
      label: 'Teal',
      swatches: [Color(0xFF00695C)],
      darkSwatches: [Color(0xFF80CBC4)],
    );
    expect(
      testPaletteTheme(own, Brightness.dark),
      ExpressiveThemeData.from(
        seed: const Color(0xFF80CBC4),
        brightness: Brightness.dark,
      ),
    );
  });

  testWidgets("the host wears an app's palette by day and by night", (
    tester,
  ) async {
    late ExpressiveThemeData seen;
    Widget host(Brightness b) => ExpressiveHost(
      brightness: b,
      theme: testPaletteTheme(testPalettes[3], Brightness.light),
      darkTheme: testPaletteTheme(testPalettes[3], Brightness.dark),
      child: Builder(
        builder: (context) {
          seen = ExpressiveTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        Directionality(textDirection: TextDirection.ltr, child: host(b)),
      );
      await tester.pumpAndSettle();
      expect(seen.colors.primary, testTheme('grove', b).colors.primary);
    }
  });

  test('six palettes, baseline first and the default', () {
    expect(testThemeIds, [
      'baseline',
      'slate',
      'bloom',
      'grove',
      'ember',
      'tide',
    ]);
    expect(testThemeIds.first, 'baseline');
  });

  for (final b in Brightness.values) {
    test('${b.name}: each palette its own primary', () {
      final primaries = {
        for (final name in testThemeIds) testTheme(name, b).colors.primary,
      };
      expect(primaries, hasLength(testThemeIds.length));
    });

    for (final name in testThemeIds) {
      for (final level in [0.0, 1.0]) {
        test('${b.name}, $name at contrast $level builds', () {
          final theme = testTheme(name, b, contrastLevel: level);
          expect(theme.brightness, b);
        });
      }
    }
  }
}
