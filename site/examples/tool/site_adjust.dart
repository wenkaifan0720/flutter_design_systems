// The settings that the site's Adjust section offers, read from each look's list
// (site/study/<package>/lib/design/settings.dart) when the site is built, so that
// the section, the running app and the code to copy can't differ.
// site/tool/build.sh runs it before generating the pages:
//
//   flutter test tool/site_adjust.dart --dart-define=adjust=<file>
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/look_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('writes the settings under Adjust', () {
    final all = lookSettings.map((id, look) => MapEntry(id, look.toJson()));
    const out = String.fromEnvironment('adjust');
    if (out.isNotEmpty) File(out).writeAsStringSync(jsonEncode(all));
  });
}
