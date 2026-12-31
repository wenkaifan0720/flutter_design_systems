// retroDesktopLoadFonts: every file it names is in the package, and one that can't be fetched is reported by name while the rest
// load, so an app that waits for it before runApp always starts.
@Tags(['alone'])
library;

import 'dart:convert';

import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

// The files retroDesktopLoadFonts asks for and what it reports, the first one never arriving with [blockFirst].
Future<(Set<String>, List<FlutterErrorDetails>)> _load(
  WidgetTester tester, {
  bool blockFirst = false,
}) async {
  final asked = <String>{};
  final errors = <FlutterErrorDetails>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == 'flutter/assets') {
      final file = Uri.decodeFull(utf8.decode(Uint8List.sublistView(message!)));
      if (file.endsWith('.ttf')) asked.add(file);
      if (blockFirst && file == asked.first) return Future.value();
    }
    return handler?.call(message) ?? messenger.delegate.send(channel, message);
  };
  final onError = FlutterError.onError;
  FlutterError.onError = errors.add;
  await tester.runAsync(retroDesktopLoadFonts);
  FlutterError.onError = onError;
  messenger.allMessagesHandler = null;
  return (asked, errors);
}

void main() {
  testWidgets('one that fails is reported by name and stops no other, and the '
      'next call loads it', (tester) async {
    final (asked, errors) = await _load(tester, blockFirst: true);
    expect('${errors.single.context}', contains(asked.first));
    // The icons that Retro Desktop's parts draw are Lucide's, from its package.
    expect(RetroDesktopGlyphs.book.fontPackage, 'lucide_icons_flutter');
    expect(asked, contains('packages/lucide_icons_flutter/assets/lucide.ttf'));
    for (final (face, files) in const [
      ('Jersey15', 1),
      ('AtkinsonNext', 4),
      ('AtkinsonMono', 3),
    ]) {
      expect(
        asked.where((file) => file.contains('/$face-')),
        hasLength(files),
        reason: face,
      );
    }
    // What has loaded isn't asked for again.
    final (again, none) = await _load(tester);
    expect(again, {asked.first});
    expect(none, isEmpty);
  });
}
