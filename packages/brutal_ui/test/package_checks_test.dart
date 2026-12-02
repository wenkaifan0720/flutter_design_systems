// ui_core_review's package checks on brutal_ui: the README works as an adopter follows it (its install line, what
// its blocks import, each block compiling), the example resolves from pub.dev alone, and the public docs speak to the
// people who use the package; a notice's four tones stay apart in every palette, day and night.
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_review/ui_core_review.dart';

import 'palettes.dart';

void main() {
  test('the README works as an adopter follows it', () async {
    const check = DesignReadmeCheck(look: 'Brutal');
    final readme = File('README.md').readAsStringSync();
    check
        .check(readme, pubspec: File('pubspec.yaml').readAsStringSync())
        .verify();
    final dir = Directory('test/zz_readme_blocks')..createSync(recursive: true);
    addTearDown(() => dir.deleteSync(recursive: true));
    for (final MapEntry(:key, :value) in check.libraries(readme).entries) {
      File('${dir.path}/$key').writeAsStringSync(value);
    }
    final root = Platform.environment['FLUTTER_ROOT'];
    final dart = root == null ? 'dart' : '$root/bin/dart';
    final analysis = await Process.run(dart, ['analyze', dir.path]);
    check.analysis('${analysis.stdout}').verify();
  }, timeout: const Timeout(Duration(minutes: 4)));

  test('the example resolves from pub.dev alone', () {
    const DesignExampleDepsCheck(look: 'Brutal')
        .check(
          File('example/pubspec.yaml').readAsStringSync(),
          package: 'brutal_ui',
          unpublished: {'ui_core_review'},
        )
        .verify();
  });

  test('the docs speak to the people who use the package', () {
    const DesignDocsCheck(look: 'Brutal').check({
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart')) f.path: f.readAsStringSync(),
    }).verify();
  });

  test("a notice's tones stay apart in every palette, day and night", () {
    const DesignToneCheck(look: 'Brutal').check([
      for (final palette in [for (final p in brutalPalettes) p.named])
        for (final brightness in Brightness.values)
          if (brutalPalette(palette.id).theme(brightness).colors case final c)
            DesignToneSet(
              palette: palette.label,
              brightness: brightness,
              tones: {
                for (final tone in BrutalNoticeTone.values)
                  tone.name: BrutalNotice.fillOf(c, tone),
              },
            ),
    ]).verify();
  });
}
