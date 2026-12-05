// The files this package carries a copy of, held equal to their other copy
// in the repository: ui_core's label_line.dart, which ui_core_test cannot
// import from ui_core's internals.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("label_line.dart is ui_core's", () {
    final ours = File('lib/src/internal/label_line.dart');
    final theirs = File('../ui_core/lib/src/internal/label_line.dart');
    if (!theirs.existsSync()) {
      markTestSkipped('no ui_core beside this package');
      return;
    }
    expect(ours.readAsStringSync(), theirs.readAsStringSync());
  });
}
