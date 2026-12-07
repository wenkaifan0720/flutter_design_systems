// MinimalThemeData.from draws every role from an accent and a neutral: the
// accent as given is the fill and the focus ring, its label in Minimal's white
// or its ink as the named accent rule picks, and the accent's ink, the words
// and the rims in their own hues. A tinted grey stays a grey by night.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _briefs = {
  'navy': Color(0xFF1F3A68),
  'green': Color(0xFF2E7D32),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'pastel': Color(0xFFF4A7B9),
  'brick': Color(0xFFD9534F),
};

double _hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: accent) in _briefs.entries) {
      final t = MinimalThemeData.from(primary: accent, brightness: brightness);
      final where = '${brightness.name}, $name';

      test('$where: the accent as given is the primary', () {
        expect(t.primary, accent);
      });

      test("$where: the accent's ink stays in its own hue", () {
        expect(_hueApart(t.primaryText, accent), lessThan(2.5));
      });
    }
  }

  test('by day, a named colour that stands off the ground stays the fill', () {
    for (final name in ['navy', 'green', 'purple']) {
      final t = MinimalThemeData.from(primary: _briefs[name]!);
      expect(t.primary, _briefs[name], reason: name);
      expect(t.primaryForeground, const Color(0xFFFFFFFF), reason: name);
    }
  });

  test('a gold stays the fill, with the dark ink on it', () {
    const gold = Color(0xFFE0B000);
    final t = MinimalThemeData.from(primary: gold);
    expect(t.primary, gold);
    expect(t.primaryForeground, t.foreground);
  });

  test('a cream neutral tints the night greys without turning them brown', () {
    final t = MinimalThemeData.from(
      primary: _briefs['navy']!,
      neutral: const Color(0xFFF3E9D2),
      brightness: Brightness.dark,
    );
    for (final grey in [t.background, t.card, t.muted]) {
      expect(RawHct.fromColor(grey).chroma, lessThanOrEqualTo(6.5));
    }
  });
  test('a vivid neutral tints the greys, its chroma held to a grey\'s', () {
    for (final brightness in Brightness.values) {
      final t = MinimalThemeData.from(
        primary: _briefs['navy']!,
        neutral: const Color(0xFF2E5BFF),
        brightness: brightness,
      );
      for (final grey in [t.background, t.card, t.muted, t.border]) {
        expect(
          RawHct.fromColor(grey).chroma,
          // Capped at 8; a grey's 8-bit channels round it up a little.
          lessThanOrEqualTo(9),
          reason: '${brightness.name}: $grey',
        );
      }
    }
  });
}
