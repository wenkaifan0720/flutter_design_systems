// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => StreamlineApp(home: home),
    ownTypeface: (home) => StreamlineApp(
      theme: StreamlineThemeData.light().copyWith(
        textTheme: StreamlineTextTheme.from(
          StreamlineThemeData.light().colors,
          fontFamily: 'Mine',
        ),
      ),
      home: home,
    ),
    parts: () => [const StreamlineKbd('⌘')],
  );
}
