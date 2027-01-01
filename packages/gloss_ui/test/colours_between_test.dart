// A face that comes or goes, such as the key of a toggle, goes from one colour
// to the other by the shortest way: with Color.lerp the black in a clear colour
// made it a dull grey, darker than both ends.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('a key that comes up lies between its well and itself, '
        '${brightness.name}', () {
      final c = GlossThemeData.jade(brightness).colors;
      const clear = Color(0x00000000);
      final key = GlossSurfaceDecoration.pearl(c);
      final none = key.copyWith(top: clear, middle: clear, bottom: clear);
      double seen(Color color) =>
          Color.alphaBlend(color, c.well).computeLuminance();
      for (final t in [.1, .25, .5, .75, .9]) {
        for (final now in [
          GlossSurfaceDecoration.lerp(none, key, t),
          GlossSurfaceDecoration.lerp(key, none, 1 - t),
        ]) {
          for (final (at, to) in [
            (now.top, key.top),
            (now.middle, key.middle),
            (now.bottom, key.bottom),
          ]) {
            final ends = [c.well.computeLuminance(), seen(to)];
            expect(
              seen(at),
              inInclusiveRange(
                ends.reduce(math.min) - .005,
                ends.reduce(math.max) + .005,
              ),
              reason: '$t of the way',
            );
          }
        }
      }
    });
  }
}
