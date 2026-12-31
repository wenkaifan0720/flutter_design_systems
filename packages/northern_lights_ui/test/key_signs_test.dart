// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => AuroraApp(home: home),
    ownTypeface: (home) => AuroraApp(
      theme: AuroraThemeData.dark(typeface: const RawTypeface(family: 'Mine')),
      home: home,
    ),
    parts: () => [const AuroraKbd('⌘')],
  );
}
