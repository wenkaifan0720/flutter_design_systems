import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/laws.dart';

// Every dot that glass paints costs a phone's graphics chip time, so it paints no further round itself than its shadow is seen.
void main() {
  // What the shadow takes from a colour of 255 steps, [away] points outside the box that casts it (shadowAt in pane.glsl).
  double steps(GlassLaws laws, double away) {
    final [amount, blur, _] = laws.shadow;
    final z = away / blur;
    return 255 * amount / (1 + math.exp(1.6 * z + .1 * z * z * z));
  }

  for (final (name, size, read, column) in const [
    ('a button', Size(44, 44), false, false),
    ('a tab bar', Size(372, 62), false, false),
    ('a panel', Size(300, 220), false, false),
    ('a sheet', Size(386, 700), false, false),
    ("a Mac's menu", Size(181, 141), true, false),
    ('a column', Size(280, 1210), false, true),
  ]) {
    for (final dark in const [false, true]) {
      test('$name in the ${dark ? 'dark' : 'light'}', () {
        final laws = GlassLaws(
          size: size,
          radius: math.min(size.shortestSide / 2, 26),
          kind: GlassKind.regular,
          dark: dark,
          read: read,
          column: column,
          rounded: true,
        );
        final (:beside, :over, :under) = laws.reach;
        final drop = laws.shadow[2];
        for (final (side, away) in [
          ('beside', beside),
          ('over', over + drop),
          ('under', under - drop),
        ]) {
          // Half a step is where a colour would change.
          expect(steps(laws, away), lessThan(.3), reason: side);
        }
        // And hardly further: three points nearer the shadow is seen.
        if (laws.shadow[0] > 0) {
          expect(steps(laws, under - drop - 4), greaterThan(.25));
        }
        final box = laws.painted(size, 3);
        expect(box.left, -(beside * 3).ceilToDouble());
        expect(box.top, -(over * 3).ceilToDouble());
        expect(box.right, size.width * 3 + (beside * 3).ceilToDouble());
        expect(box.bottom, size.height * 3 + (under * 3).ceilToDouble());
      });
    }
  }

  test('a button paints less than 17 points round itself', () {
    final laws = GlassLaws(
      size: const Size(44, 44),
      radius: 22,
      kind: GlassKind.regular,
      dark: false,
      rounded: true,
    );
    final box = laws.painted(const Size(44, 44), 1);
    expect(box.width * box.height, lessThan(.6 * 78 * 78));
  });
}
