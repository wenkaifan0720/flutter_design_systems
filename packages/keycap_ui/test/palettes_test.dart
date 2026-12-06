// Keycap's own colourway (classic) and five an app could mould with
// KeycapThemeData.from (palette_fixtures.dart), each with an accent key of its
// own and its plastics at classic's tones, by day and by night.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palette_fixtures.dart';

typedef _Pick = Color Function(KeycapColors c);

void main() {
  for (final b in Brightness.values) {
    final classic = b == Brightness.dark
        ? KeycapColors.dark
        : KeycapColors.light;

    test('${b.name}: classic is the look by day and by night', () {
      expect(KeycapThemeData.of(b).colors, classic);
      expect(testTheme('classic', b).colors, classic);
    });

    test('${b.name}: each colourway its own accent key', () {
      final keys = {
        for (final name in testPresets) testTheme(name, b).colors.accent.top,
      };
      expect(keys, hasLength(testPresets.length));
    });

    for (final name in testPresets) {
      final c = testTheme(name, b).colors;

      test('${b.name}, $name: its theme wears its colours', () {
        expect(c.brightness, b);
      });

      test("${b.name}, $name: its plastics at classic's tones", () {
        for (final (pair, a, z) in <(String, _Pick, _Pick)>[
          ('ink on the case', (p) => p.ink, (p) => p.ground),
          ('muted ink on a well', (p) => p.inkMuted, (p) => p.well),
          ('disabled ink on a page', (p) => p.inkDisabled, (p) => p.page),
          ('a well in the case', (p) => p.well, (p) => p.ground),
          ('a page in the case', (p) => p.page, (p) => p.ground),
          ('an alpha on the case', (p) => p.alpha.top, (p) => p.ground),
          ('an alpha\'s front', (p) => p.alpha.front, (p) => p.alpha.top),
          ('a modifier on the case', (p) => p.modifier.top, (p) => p.ground),
          (
            'a modifier\'s legend',
            (p) => p.modifier.legend,
            (p) => p.modifier.top,
          ),
        ]) {
          final own = RawPalette.contrastRatio(a(classic), z(classic));
          expect(
            RawPalette.contrastRatio(a(c), z(c)),
            closeTo(own, own * 0.02),
            reason: pair,
          );
        }
      });
    }
  }
}
