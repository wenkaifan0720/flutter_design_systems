// By night Fluent's status danger ink is its own: cranberry tint30, #DC626D, as @fluentui/tokens' webDarkTheme sets
// statusDangerForeground1 (its Foreground3 alone is lifted to tint40, #EEACB2). By day shade10, #B10E1C. Every preset
// and a theme built from a brand of your own carry it: status inks do not follow the brand.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'palette_fixtures.dart';

void main() {
  for (final palette in testPalettes) {
    test(
      "${palette.id}: the danger ink is Fluent's own by day and by night",
      () {
        final night = testTheme(palette.id, Brightness.dark).colors;
        final day = testTheme(palette.id, Brightness.light).colors;
        expect(night.statusDangerForeground1, const Color(0xFFDC626D));
        expect(night.statusDangerForeground3, const Color(0xFFEEACB2));
        expect(day.statusDangerForeground1, const Color(0xFFB10E1C));
      },
    );
  }

  test("a theme from a brand of your own keeps Fluent's danger ink", () {
    final night = Fluent2ThemeData.from(
      brand: const Color(0xFF6B2FB3),
      brightness: Brightness.dark,
    ).colors;
    expect(night.statusDangerForeground1, const Color(0xFFDC626D));
  });
}
