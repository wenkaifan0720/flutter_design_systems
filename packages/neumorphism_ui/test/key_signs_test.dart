// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => NeumorphicApp(home: home),
    ownTypeface: (home) => NeumorphicApp(
      theme: NeumorphicThemeData.light().copyWith(
        typeface: const NeumorphicTypeface.app(display: 'Mine', text: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [
      const NeumorphicKbd(['⌘']),
    ],
  );
}
