// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => OneApp(home: home),
    ownTypeface: (home) => OneApp(
      theme: OneThemeData.light(typeface: const RawTypeface(family: 'Mine')),
      home: home,
    ),
    parts: () => [const OneKbd('⌘')],
  );
}
