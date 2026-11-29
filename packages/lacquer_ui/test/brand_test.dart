// A brand's Lacquer holds the laws whatever its colour: LacquerColors.from
// tones a brand's brass until it reads 3:1 as a mark on the lacquer and 4.5:1
// under its own words, and derives a brass ink 4.5:1 on the ground. A navy
// brand by night drew a disclosure's chevron at 1.74:1, a pastel one by day
// at 1.51:1 (the contrast sweep's five briefs).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';

const _brands = <String, Color>{
  'navy': Color(0xFF1F3A68),
  'pastel': Color(0xFFF4A7B9),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'green': Color(0xFF2E7D32),
  'white': Color(0xFFFFFFFF),
  'black': Color(0xFF000000),
};

void main() {
  for (final base in LacquerThemeData.presets) {
    for (final b in Brightness.values) {
      for (final MapEntry(key: name, value: brand) in _brands.entries) {
        test('a $name brand on $base by ${b.name} holds brass to the laws', () {
          final c = LacquerColors.from(brightness: b, metal: brand, base: base);
          for (final (what, ground) in [
            ('ground', c.ground),
            ('surface', c.surface),
            ('raised', c.raised),
          ]) {
            expect(
              contrast(c.metal, ground),
              greaterThanOrEqualTo(3),
              reason: 'brass as a mark on the $what',
            );
          }
          expect(
            contrast(c.onMetal, c.metal),
            greaterThanOrEqualTo(4.5),
            reason: 'words on a brass fill',
          );
          expect(
            contrast(c.accent, c.ground),
            greaterThanOrEqualTo(4.5),
            reason: 'brass ink on the ground',
          );
        });
      }
    }
  }

  test('no brand is the lacquer itself', () {
    for (final base in LacquerThemeData.presets) {
      for (final b in Brightness.values) {
        expect(
          LacquerColors.from(brightness: b, base: base),
          LacquerColors.preset(base, b),
        );
      }
    }
  });

  test('a brand that already holds keeps its colour', () {
    const brass = Color(0xFFC9A44C);
    expect(
      LacquerColors.from(brightness: Brightness.dark, metal: brass).metal,
      brass,
    );
  });
}
