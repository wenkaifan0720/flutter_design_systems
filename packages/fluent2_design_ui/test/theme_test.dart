import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  final themes = [
    for (final id in testPalettes.map((p) => p.id))
      for (final b in Brightness.values) testTheme(id, b),
  ];

  test('a theme from Fluent\'s own blue is the lapis preset\'s brand', () {
    for (final b in Brightness.values) {
      final own = testTheme('lapis', b);
      final made = Fluent2ThemeData.from(
        brand: own.brandVariants[7],
        brightness: b,
        density: Fluent2Density.compact,
      );
      expect(made.brandVariants[7], own.brandVariants[7]);
      expect(made.colors.neutralBackground1, own.colors.neutralBackground1);
      expect(made.density, Fluent2Density.compact);
    }
  });

  test('the presets are six, the first the default, each designed twice', () {
    expect(testPalettes.map((p) => p.id), [
      'lapis',
      'iris',
      'juniper',
      'pumpkin',
      'berry',
      'flint',
    ]);
    for (final id in testPalettes.map((p) => p.id)) {
      final light = testTheme(id, Brightness.light);
      final dark = testTheme(id, Brightness.dark);
      expect(light.isDark, isFalse);
      expect(dark.isDark, isTrue);
      expect(light.brandVariants, hasLength(16));
      expect(light.brandVariants, dark.brandVariants, reason: id);
      expect(
        dark.surface.computeLuminance(),
        lessThan(light.surface.computeLuminance()),
      );
      expect(identical(testTheme(id, Brightness.light), light), isTrue);
    }
    expect(() => testTheme('fluent', Brightness.light), throwsArgumentError);
  });

  test('the lapis preset is Fluent web light and dark', () {
    final light = testTheme('lapis', Brightness.light);
    final dark = testTheme('lapis', Brightness.dark);
    expect(light.colors.brandBackground, const Color(0xFF0F6CBD));
    expect(light.colors.neutralBackground1, const Color(0xFFFFFFFF));
    expect(light.colors.neutralForeground1, const Color(0xFF242424));
    expect(dark.colors.neutralBackground1, const Color(0xFF292929));
    expect(dark.colors.brandBackground, const Color(0xFF115EA3));
  });

  test('the colours round-trip through their map', () {
    for (final t in themes) {
      expect(Fluent2Colors.fromMap(t.colors.toMap()).toMap(), t.colors.toMap());
    }
  });

  test('the type ramp is Fluent\'s, in Fluent2 Text', () {
    final t = themes.first;
    expect(t.body1.fontFamily, Fluent2ThemeData.face);
    expect(t.body1.fontSize, 14);
    expect(t.body1.fontSize! * t.body1.height!, closeTo(20, 0.001));
    expect(t.subtitle1.fontSize, 20);
    expect(t.subtitle1.fontWeight, FontWeight.w600);
    expect(t.title2.fontSize! * t.title2.height!, closeTo(36, 0.001));
    expect(t.caption1.fontSize, 12);
  });
}
