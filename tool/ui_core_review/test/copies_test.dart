// The review's copies of ui_core_test's shared readers, held equal to them.
// They are parts of each package's own library (each reads the other's
// private names), so the review carries a copy rather than importing them;
// only their `part of` lines differ.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final name in ['reading.dart', 'shape.dart']) {
    test("$name is ui_core_test's", () {
      String body(String path) =>
          File(path).readAsLinesSync().skip(1).join('\n');
      expect(
        body('lib/src/checks/shared/$name'),
        body('../../packages/ui_core_test/lib/src/checks/shared/$name'),
      );
    });
  }
}
