// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => WeApp(home: home),
    ownTypeface: (home) => WeApp(
      theme: WeThemeData.light(typeface: const RawTypeface(family: 'Mine')),
      home: home,
    ),
    parts: () => [const WeKbd('⌘')],
  );
}
