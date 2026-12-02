// Brutal's six palettes: raw first, each designed by day and by night, each
// its own, each keeping the look's black words on its blocks.
import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

const _six = ['raw', 'poster', 'zine', 'riso', 'blueprint', 'acid'];

void main() {
  test('six palettes, raw the default', () {
    expect([for (final p in brutalPalettes) p.id], _six);
  });

  test("raw is the look's own colours", () {
    expect(
      brutalPalette('raw').theme(Brightness.light).colors,
      const BrutalColors.light(),
    );
    expect(
      brutalPalette('raw').theme(Brightness.dark).colors,
      const BrutalColors.dark(),
    );
  });

  for (final brightness in Brightness.values) {
    final when = brightness == Brightness.dark ? 'night' : 'day';

    test(
      'by $when each palette is its own: no two share a signal or a lead',
      () {
        final colours = [
          for (final id in _six) brutalPalette(id).theme(brightness).colors,
        ];
        for (final c in colours) {
          expect(c.brightness, brightness);
        }
        expect(colours.map((c) => c.signal).toSet(), hasLength(6));
        expect(colours.map((c) => c.lead).toSet(), hasLength(6));
        expect(colours.map((c) => c.paper).toSet().length, greaterThan(2));
      },
    );

    for (final id in _six) {
      test("$id by $when keeps the look's black words on its blocks", () {
        final c = brutalPalette(id).theme(brightness).colors;
        expect(c.onBlock, const Color(0xFF000000));
        expect(c.onSignal, const Color(0xFF000000));
      });
    }
  }
}
