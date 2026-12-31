// The README's first app is the example's way in (RetroDesktopApp, one import), with no flutter_localizations.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test("the README's first app is the example's way in: RetroDesktopApp, the look's one import, no flutter_localizations", () {
    final readme = File('README.md').readAsStringSync();
    final example = File('example/lib/main.dart').readAsStringSync();
    expect(
      readme,
      contains(RegExp(r'^flutter pub add retro_desktop_ui\b', multiLine: true)),
    );
    final first = RegExp(r'## A first app\s+```dart\n([\s\S]*?)```')
        .firstMatch(readme)!
        .group(1)!;
    expect(
      RegExp(
        r"^import '([^']+)';",
        multiLine: true,
      ).allMatches(first).map((m) => m.group(1)),
      ['package:retro_desktop_ui/retro_desktop_ui.dart'],
    );
    expect(first, contains('RetroDesktopApp('));
    for (final source in [example, first]) {
      expect(source, isNot(contains('material_ui')));
      expect(source, isNot(contains('MaterialApp(')));
    }
    expect(example, contains('RetroDesktopApp('));
    const locales =
        'supportedLocales: RawWidgetsLocalizations.supportedLocales';
    expect(example, contains('$locales,'));
    expect(
      File('example/pubspec.yaml').readAsStringSync(),
      isNot(contains('flutter_localizations')),
    );
  });
}
