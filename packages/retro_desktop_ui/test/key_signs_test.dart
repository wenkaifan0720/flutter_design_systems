// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => RetroDesktopApp(home: home),
    ownTypeface: (home) => RetroDesktopApp(
      theme: RetroDesktopThemeData.classic().copyWith(
        typeface: const RetroDesktopTypeface(body: RawTypeface(family: 'Mine')),
      ),
      home: home,
    ),
    parts: () => [const RetroDesktopKbd('⌘')],
  );
}
