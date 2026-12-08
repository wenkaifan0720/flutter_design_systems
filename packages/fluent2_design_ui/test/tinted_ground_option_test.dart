// The brand-tinted ground is an option, off unless set: `tintedBackground: true` lays the brand's palest shade (by night
// its deepest but one) at 30% over Fluent's neutral layer, and the parts' wells, rails, disabled fills and greys become
// steps of ink over whatever stands under them, the brand tint a step deeper, so they show on it. A theme still on its
// own ground takes the new one when the option changes; a ground set by hand stays. Windows keeps Mica's either way.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/well.dart';

import 'palette_fixtures.dart';

void main() {
  for (final brightness in Brightness.values) {
    final dark = brightness == Brightness.dark;
    final plain = testTheme('lapis', brightness);
    final c = plain.colors;

    test('${brightness.name}: off unless set', () {
      expect(plain.tintedBackground, isFalse);
      expect(Fluent2ThemeData.lapis().tintedBackground, isFalse);
    });

    test('${brightness.name}: on, the ground is tinted by the brand', () {
      final tinted = plain.copyWith(tintedBackground: true);
      expect(tinted.tintedBackground, isTrue);
      final under = dark ? c.neutralBackground2 : c.neutralBackground3;
      final shade = dark ? plain.brandVariants[1] : plain.brandVariants[15];
      expect(
        tinted.background,
        Color.alphaBlend(shade.withValues(alpha: 0.3), under),
      );
      expect(tinted.background, isNot(under));
      // Off again, the neutral layer.
      expect(tinted.copyWith(tintedBackground: false).background, under);
    });

    test('${brightness.name}: on, the parts lay steps of ink', () {
      final tinted = plain.copyWith(tintedBackground: true);
      expect(fluent2Well(tinted), isNot(c.neutralBackground3));
      expect(fluent2Well(tinted).a, lessThan(1));
      expect(fluent2BrandWell(tinted), c.brandBackground2Hover);
      if (!dark) {
        expect(fluent2Rail(tinted), const Color(0x1A000000));
        expect(fluent2Step(tinted, c.neutralStroke2).a, lessThan(1));
      }
    });

    test('${brightness.name}: a ground set by hand stays', () {
      const own = Color(0xFF102030);
      final set = plain.copyWith(background: own);
      expect(set.copyWith(tintedBackground: true).background, own);
    });
  }

  test('the option takes part in equality, the hash and lerp', () {
    final a = Fluent2ThemeData.lapis();
    final b = a.copyWith(tintedBackground: true);
    expect(a == b, isFalse);
    expect(a.hashCode == b.hashCode, isFalse);
    expect(a.lerp(b, 0.4).tintedBackground, isFalse);
    expect(a.lerp(b, 0.6).tintedBackground, isTrue);
  });

  test("Windows keeps Mica's ground with the option on", () {
    final w = testTheme(
      'lapis',
      Brightness.light,
      Fluent2Flavor.windows,
    ).copyWith(tintedBackground: true);
    expect(w.background, const Color(0xFFF3F3F3));
    expect(fluent2Well(w), w.colors.neutralBackground3);
  });

  test('from() takes the option', () {
    final t = Fluent2ThemeData.from(
      brand: const Color(0xFF0F6CBD),
      brightness: Brightness.light,
      tintedBackground: true,
    );
    expect(t.tintedBackground, isTrue);
    expect(t.background, isNot(t.colors.neutralBackground3));
  });
}
