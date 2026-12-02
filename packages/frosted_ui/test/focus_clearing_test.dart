// Keyboard focus clears a part's frost (FrostedClearPatch under it, its own
// glass thinner); a clearing at 0 leaves what is behind as it is.
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_parts.dart';

void main() {
  test('a clearing at 0 leaves what is behind as it is', () {
    final t = testTheme(testPalettes.first.id, Brightness.light);
    final (matrix, lift) = FrostedClearPatch.of(t, 0);
    expect(lift, 0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        expect(matrix[row * 5 + col], closeTo(row == col ? 1 : 0, 1e-9));
      }
    }
  });
}
