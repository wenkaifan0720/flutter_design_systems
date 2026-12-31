// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => ApplianceApp(home: home),
    ownTypeface: (home) => ApplianceApp(
      theme: ApplianceThemeData.light().copyWith(
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const ApplianceKbd(Text('⌘'))],
  );
}
