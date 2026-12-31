// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => ExpressiveApp(home: home),
    ownTypeface: (home) => ExpressiveApp(
      theme: ExpressiveThemeData.baseline(Brightness.light).copyWith(
        type: const ExpressiveTextTheme(text: RawTypeface(family: 'Mine')),
      ),
      home: home,
    ),
  );
}
