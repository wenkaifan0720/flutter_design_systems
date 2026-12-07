// BrutalThemeData.from on ui_core's palette maths: the signal stays the
// main action's fill as given, with black or white words; the lead block
// takes the signal's hue at the look's own lime tone; the other blocks stay
// the look's own unless named; a named block wins; the focus ink is the
// signal as given.
import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter_test/flutter_test.dart';

// The briefs a look's palette is checked in: navy, green, gold, purple and
// a pastel blush.
const _briefs = <String, Color>{
  'navy': Color(0xFF1F3A68),
  'green': Color(0xFF2E7D32),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'pastel': Color(0xFFF4A7B9),
};

double _hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  for (final brightness in Brightness.values) {
    final own = brightness == Brightness.dark
        ? const BrutalColors.dark()
        : const BrutalColors.light();
    for (final MapEntry(key: name, value: signal) in _briefs.entries) {
      test('$name (${brightness.name}): the signal keeps its colour', () {
        final c = BrutalThemeData.from(
          signal: signal,
          brightness: brightness,
        ).colors;
        expect(c.signal, signal);
        expect(c.onSignal, BrutalColors.textOn(signal));
      });

      test('$name (${brightness.name}): the lead block takes the signal\'s '
          'hue at the look\'s lime tone', () {
        final c = BrutalThemeData.from(
          signal: signal,
          brightness: brightness,
        ).colors;
        expect(_hueApart(c.lead, signal), lessThan(6), reason: '${c.lead}');
        expect(
          RawHct.fromColor(c.lead).tone,
          moreOrLessEquals(RawHct.fromColor(own.lead).tone, epsilon: 1),
        );
        // The other blocks are a chart's series and the avatars' colours:
        // the look's own four hues.
        expect([c.blue, c.pink, c.violet], [own.blue, own.pink, own.violet]);
      });
    }

    test('a named block wins (${brightness.name})', () {
      const lead = Color(0xFFFFE066);
      const blue = Color(0xFF8AB4FF);
      final c = BrutalThemeData.from(
        signal: _briefs['navy']!,
        lead: lead,
        blue: blue,
        brightness: brightness,
      ).colors;
      expect(c.lead, lead);
      expect(c.blue, blue);
    });
  }

  test("the look's own orange keeps black words", () {
    final c = BrutalThemeData.from(signal: const Color(0xFFFF6A13)).colors;
    expect(c.signal, const Color(0xFFFF6A13));
    expect(c.onSignal, const Color(0xFF000000));
  });

  for (final brightness in Brightness.values) {
    test('the focus ink is the signal as given (${brightness.name})', () {
      final theme = BrutalThemeData.from(
        signal: _briefs['pastel']!,
        brightness: brightness,
      );
      expect(theme.focusColor, _briefs['pastel']);
    });
  }
}
