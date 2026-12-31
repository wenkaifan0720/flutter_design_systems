// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => TermApp(home: home),
    ownTypeface: (home) => TermApp(
      theme: TermThemeData.dark(
        font: const TermFont(family: 'Mine', advance: 0.6),
      ),
      home: home,
    ),
    parts: () => [const TermKey('⌘')],
  );
}
