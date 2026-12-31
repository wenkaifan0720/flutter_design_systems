// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => GlossApp(home: home),
    ownTypeface: (home) => GlossApp(
      theme: GlossThemeData.light().copyWith(
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const GlossKbd('⌘')],
  );
}
