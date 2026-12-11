// ClayThemeData.from draws a brand's accent as given: the one key's colour
// and what is on or chosen. The words on the key are Clay's ink or its
// light, whichever stands further from it. Its text ink is the accent's own
// hue at the tone of Clay's own accent ink, so its words sit on the ground as
// Clay's coral words do, by day and by night; its focus glow is the same hue
// at the tone of Clay's own glow, a light.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

const _briefs = {
  'navy': Color(0xFF1F3A68),
  'green': Color(0xFF2E7D32),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'blush': Color(0xFFF4A7B9),
  'coral': Color(0xFFFF7A5C),
  'brick': Color(0xFFD9534F),
};

double _hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  for (final brightness in Brightness.values) {
    final base = brightness == Brightness.dark
        ? const ClayColors.dark()
        : const ClayColors.light();
    for (final MapEntry(key: name, value: accent) in _briefs.entries) {
      final c = ClayThemeData.from(
        accent: accent,
        brightness: brightness,
      ).colors;

      test('${brightness.name}, $name: the key is the accent as given', () {
        expect(c.accent, accent);
      });

      test("${brightness.name}, $name: the key's words are the ink that "
          'stands further from it', () {
        expect([base.text, base.onInverse], contains(c.onAccent));
        final other = c.onAccent == base.text ? base.onInverse : base.text;
        expect(
          RawPalette.contrastRatio(c.onAccent, accent),
          greaterThanOrEqualTo(RawPalette.contrastRatio(other, accent)),
        );
      });

      test('${brightness.name}, $name: its text ink and focus glow are its '
          "hue at Clay's ink and glow tones", () {
        expect(
          RawHct.fromColor(c.focus).tone,
          closeTo(RawHct.fromColor(base.focus).tone, 1),
        );
        expect(c.focus.computeLuminance(), greaterThan(0.3), reason: 'a light');
        expect(
          RawHct.fromColor(c.accentText).tone,
          closeTo(RawHct.fromColor(base.accentText).tone, 1),
        );
        expect(_hueApart(c.accentText, accent), lessThan(2.5));
        expect(_hueApart(c.focus, accent), lessThan(2.5));
      });
    }
  }

  test("a light accent keeps dark words, as Clay's coral does", () {
    for (final name in ['gold', 'blush', 'coral']) {
      final c = ClayThemeData.from(accent: _briefs[name]!).colors;
      expect(c.onAccent, c.text, reason: name);
    }
  });

  test("a chart's first piece and first line are the accent as given, by "
      'day and by night', () {
    for (final brightness in Brightness.values) {
      for (final accent in _briefs.values) {
        final c = ClayThemeData.from(
          accent: accent,
          brightness: brightness,
        ).colors;
        expect(claySliceColor(c, 0), accent);
        expect(claySeriesColor(c, 0), accent);
      }
    }
  });
}
