// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => MinimalApp(home: home),
    ownTypeface: (home) => MinimalApp(
      light: MinimalThemeData.standard().copyWith(
        typeface: const MinimalTypeface(sans: RawTypeface(family: 'Mine')),
      ),
      home: home,
    ),
    parts: () => [const MinimalKbd('⌘')],
  );
}
