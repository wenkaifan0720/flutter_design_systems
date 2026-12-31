// In a browser the signs of the keyboard have a font, in Spectrum's typefaces
// and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => SpectrumApp(home: home),
    ownTypeface: (home) => SpectrumApp(
      theme: SpectrumThemeData.light(
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const SpectrumKbd('⌘')],
  );
}
