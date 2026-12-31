// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => ComicApp(home: home),
    ownTypeface: (home) => ComicApp(
      theme: ComicThemeData(
        typeface: const ComicTypeface(
          display: RawTypeface(family: 'Mine'),
          text: RawTypeface(family: 'Mine'),
        ),
      ),
      home: home,
    ),
    parts: () => [
      const ComicKbd(['⌘']),
    ],
  );
}
