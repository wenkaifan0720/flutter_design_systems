// minimalLoadFonts() loads every face Minimal's parts draw with: Geist,
// Geist Mono and Lucide, the glyphs (LucideIcons) every part's icon names,
// on its 300 cut and its own face. A face it skipped would draw its glyphs
// as empty boxes in the web's first frames.
@Tags(['alone'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart' show minimalLoadFonts;
import 'package:minimal_ui/src/minimal/helpers/fonts.dart';

/// The file an asset key names: the package's own beside the test, another
/// package's in its own folder.
Future<File> _file(String key) async {
  final match = RegExp(r'^packages/([^/]+)/(.+)$').firstMatch(key);
  if (match == null || match.group(1) == minimalFontPackage) {
    return File(match?.group(2) ?? key);
  }
  // The package's folder, from the nearest package config up from here.
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/.dart_tool/package_config.json').existsSync()) {
    dir = dir.parent;
  }
  final config = File('${dir.path}/.dart_tool/package_config.json');
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, Object?>)['packages']
          as List<Object?>;
  final entry = packages.cast<Map<String, Object?>>().firstWhere(
    (p) => p['name'] == match.group(1),
  );
  final root = config.uri.resolve('${entry['rootUri']}/');
  return File.fromUri(root.resolve(match.group(2)!));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the loader loads Lucide, the glyphs the parts draw with', () async {
    final asked = <String>{};
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final key = Uri.decodeFull(
        utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        ),
      );
      asked.add(key);
      return ByteData.sublistView((await _file(key)).readAsBytesSync());
    });
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));

    await minimalLoadFonts();

    // The 300 cut every preset's glyphs are re-cut onto, and the face's own.
    final package = LucideIcons.search.fontPackage;
    expect(
      asked,
      containsAll([
        'packages/$package/assets/build_font/LucideVariable-w300.ttf',
        'packages/$package/assets/lucide.ttf',
      ]),
      reason: 'minimalLoadFonts() skips Lucide',
    );
    expect(asked.where((key) => key.endsWith('Geist-400.ttf')), isNotEmpty);
  });
}
