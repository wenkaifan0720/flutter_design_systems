// ui_core_test's tone check and ui_core_review's package checks, run on Ledger: the status tones stand apart in every
// palette, the docs speak to the people who use the package, the README works as an adopter follows it, and the example
// resolves from pub.dev.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_review/ui_core_review.dart';

import 'palette_fixtures.dart';

void main() {
  test(
    'the status tones stand apart in every palette, by day and by night',
    () {
      const DesignToneCheck(look: 'Ledger').check([
        for (final palette in testPalettes)
          for (final brightness in Brightness.values)
            if (testTheme(palette.id, brightness) case final t)
              DesignToneSet(
                palette: palette.label,
                brightness: brightness,
                // Money in (the accent), a goal behind (an ink pill: Ledger
                // has no amber) and over budget (vermilion).
                tones: {
                  'success': t.success,
                  'warning': t.warning,
                  'danger': t.danger,
                },
              ),
      ]).verify();
    },
  );

  test('the docs speak to the people who use the package', () {
    const DesignDocsCheck(look: 'Ledger').check({
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart')) f.path: f.readAsStringSync(),
    }).verify();
  });

  test('the README works as an adopter follows it', () async {
    const check = DesignReadmeCheck(look: 'Ledger');
    final readme = File('README.md').readAsStringSync();
    check
        .check(readme, pubspec: File('pubspec.yaml').readAsStringSync())
        .verify();
    final dir = Directory('test/zz_readme_check')..createSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    for (final MapEntry(:key, :value) in check.libraries(readme).entries) {
      File('${dir.path}/$key').writeAsStringSync(value);
    }
    // The SDK's dart, where the test runs under flutter (CI, a container without dart on its PATH).
    final root = Platform.environment['FLUTTER_ROOT'];
    final dart = root == null ? 'dart' : '$root/bin/dart';
    final analysis = await Process.run(dart, ['analyze', dir.path]);
    check.analysis('${analysis.stdout}').verify();
  }, timeout: const Timeout(Duration(minutes: 4)));

  test('the example resolves from pub.dev alone', () {
    const DesignExampleDepsCheck(look: 'Ledger')
        .check(
          File('example/pubspec.yaml').readAsStringSync(),
          package: 'ledger_ui',
          unpublished: {'ui_core_review'},
        )
        .verify();
  });
}
