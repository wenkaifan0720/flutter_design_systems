// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => Fluent2App(home: home),
    ownTypeface: (home) => Fluent2App(
      light: Fluent2ThemeData.lapis().copyWith(
        typeface: const Fluent2Typeface(family: 'Mine', package: null),
      ),
      home: home,
    ),
    parts: () => [
      const Fluent2Kbd(['⌘']),
    ],
  );
}
