// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => LacquerApp(home: home),
    ownTypeface: (home) => LacquerApp(
      theme: LacquerThemeData.from(
        brightness: Brightness.dark,
        text: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const LacquerKbd(Text('⌘'))],
  );
}
