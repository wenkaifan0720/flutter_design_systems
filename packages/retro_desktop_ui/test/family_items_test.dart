// The loader brings Lucide's glyphs with the faces, so a web build never
// draws an icon as an empty box, and the README gives one list of delegates,
// the example's, with no flutter_localizations anywhere.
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

  test(
    "the README's delegates are the example's, with no flutter_localizations",
    () {
      final readme = File('README.md').readAsStringSync();
      final example = File('example/lib/main.dart').readAsStringSync();
      for (final line in [
        'supportedLocales: RawWidgetsLocalizations.supportedLocales,',
        'RawWidgetsLocalizations.delegate,',
        'RetroDesktopLocalizations.delegate,',
        '...GlobalMaterialLocalizations.delegates,',
      ]) {
        expect(RegExp(RegExp.escape(line)).allMatches(readme), hasLength(1));
        expect(example, contains(line));
      }
      expect(readme, contains('needs no `flutter_localizations` dependency'));
      expect(
        File('example/pubspec.yaml').readAsStringSync(),
        isNot(contains('flutter_localizations')),
      );
    },
  );
}
