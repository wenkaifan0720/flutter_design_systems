// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => PixelApp(home: home),
    ownTypeface: (home) => PixelApp(
      theme: PixelThemeData.light().copyWith(
        textTheme: PixelThemeData.light().textTheme.copyWith(
          body: PixelThemeData.light().textTheme.body.copyWith(
            fontFamily: 'Mine',
          ),
        ),
      ),
      home: home,
    ),
    parts: () => [const PixelKbd('⌘')],
  );
}
