// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => CarbonApp(home: home),
    ownTypeface: (home) => CarbonApp(
      theme: CarbonThemeData.from(
        brightness: Brightness.light,
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const CarbonKbd(Text('⌘'))],
  );
}
