// The six palettes: each reads in both appearances (Fluent's words on the ground and the card, the words on the brand
// fill, the brand's words and links, the brand stroke and the focus stroke), and each palette's swatches are its brand
// as it reads and its ground.
// flint has no hue to mark a choice, so its brand inks (a chosen page's, a link's) read stronger than the neutral
// inks a page not chosen stands in.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

void main() {
  test('six palettes for a picker, lapis the default', () {
    expect(
      [for (final palette in testPalettes) palette.id],
      ['lapis', 'iris', 'juniper', 'pumpkin', 'berry', 'flint'],
    );
    expect(() => testTheme('clover', Brightness.light), throwsArgumentError);
    for (final palette in testPalettes) {
      expect(palette.label, isNotEmpty);
      for (final brightness in Brightness.values) {
        final t = testTheme(palette.id, brightness);
        // As stored: the ground is a blend, so the swatch is its 8 bits.
        expect(
          [
            for (final swatch
                in brightness == Brightness.dark
                    ? palette.darkSwatches
                    : palette.swatches)
              swatch.toARGB32(),
          ],
          [
            t.colors.compoundBrandBackground.toARGB32(),
            t.background.toARGB32(),
          ],
          reason: '${palette.id} by ${brightness.name}',
        );
      }
    }
  });
}
