// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => StudioApp(home: home),
    ownTypeface: (home) => StudioApp(
      theme: StudioThemeData.light(typeface: const RawTypeface(family: 'Mine')),
      home: home,
    ),
    parts: () => [
      const StudioKbd(['⌘']),
    ],
  );
}
