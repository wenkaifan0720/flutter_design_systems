// glossLoadFonts loads Lucide's glyphs with Gloss's face, so a web page
// never draws its icons as empty boxes while the icon font is on its way;
// a font that can't be fetched is tried again, then skipped, never thrown.
@Tags(['alone'])
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('glossLoadFonts loads the icon font beside the face', () async {
    final asked = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    // Every fetch fails: the loader asks again, then goes on.
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      asked.add(
        utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        ),
      );
      return null;
    });
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));

    await glossLoadFonts();

    const icons = 'packages/lucide_icons_flutter/assets/lucide.ttf';
    expect(asked, contains(icons), reason: 'the icon font is loaded');
    expect(
      asked.where((key) => key.endsWith('PlusJakartaSans.ttf')),
      isNotEmpty,
      reason: 'the face is loaded',
    );
    expect(
      asked.where((key) => key == icons),
      hasLength(3),
      reason: 'a failed fetch is tried three times',
    );
  });
}
