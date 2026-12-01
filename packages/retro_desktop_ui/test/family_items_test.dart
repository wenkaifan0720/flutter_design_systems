// The loader brings Lucide's glyphs with the faces, so a web build never
// draws an icon as an empty box, and the README's first app is the example's
// way in (RetroDesktopApp, the look's one import), with no flutter_localizations.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  test('retroDesktopLoadFonts loads the faces and the icon font the parts draw with', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final asked = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      asked.add(utf8.decode(message!.buffer.asUint8List()));
      return ByteData(8);
    });
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
    await retroDesktopLoadFonts();
    // The glyphs Retro Desktop's parts draw are Lucide's, from its package.
    expect(RetroDesktopGlyphs.book.fontFamily, 'Lucide');
    expect(RetroDesktopGlyphs.book.fontPackage, 'lucide_icons_flutter');
    expect(asked, contains('packages/lucide_icons_flutter/assets/lucide.ttf'));
    int files(String face) => asked
        .where((key) => key.endsWith('.ttf') && key.contains('/$face-'))
        .length;
    expect(files('Jersey15'), 1);
    expect(files('AtkinsonNext'), 4);
    expect(files('AtkinsonMono'), 3);
  });

  test("the README's first app is the example's way in: RetroDesktopApp, the look's one import, no flutter_localizations", () {
    final readme = File('README.md').readAsStringSync();
    final flat = readme.replaceAll(RegExp(r'\s+'), ' ');
    final example = File('example/lib/main.dart').readAsStringSync();
    expect(readme, contains('flutter pub add retro_desktop_ui\n'));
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
    expect(flat, contains(locales));
    expect(flat, contains('no `flutter_localizations` is needed'));
    expect(
      File('example/pubspec.yaml').readAsStringSync(),
      isNot(contains('flutter_localizations')),
    );
  });
}
