// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => PolariscopeApp(home: home),
    ownTypeface: (home) => PolariscopeApp(
      theme: PolariscopeThemeData.light().copyWith(
        textTheme: PolariscopeTextTheme.from(
          const PolariscopeColors.light(),
          fontFamily: 'Mine',
        ),
      ),
      home: home,
    ),
    parts: () => [const PolariscopeKbd('⌘')],
  );
}
