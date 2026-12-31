// The example speaks every language of ui_core, with no delegates of Material's.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("the example speaks ui_core's 30 languages through KeycapApp, with no Material's", () {
    final example = File('example/lib/main.dart').readAsStringSync();
    const line = 'supportedLocales: RawWidgetsLocalizations.supportedLocales,';
    expect(example, contains(line));
    expect(example, contains('KeycapApp('));
    expect(example, isNot(contains('GlobalMaterialLocalizations')));
    expect(example, isNot(contains('flutter_localizations')));
  });
}
