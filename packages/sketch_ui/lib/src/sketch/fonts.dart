/// Sketch's typefaces: Caveat for the text you scan, Shantell Sans for the
/// text you read, Noto Sans Arabic for Arabic, all bundled (OFL).
library;

import 'package:flutter/services.dart';

import 'parts/fonts.dart';

const Map<String, Map<int, String>> _faces = {
  sketchHandFamily: {700: 'Caveat-700.ttf'},
  sketchTextFamily: {
    400: 'ShantellSans-Calm-400.ttf',
    700: 'ShantellSans-Calm-700.ttf',
  },
  sketchArabicFamily: {
    400: 'NotoSansArabic-400.ttf',
    700: 'NotoSansArabic-700.ttf',
  },
};

/// Loads the typefaces Sketch bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(sketchLoadFonts);
/// ```
///
/// {@category Theme}
Future<void> sketchLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    () {
      final loader = FontLoader(sketchRegisteredFamily(family));
      for (final file in files.values) {
        loader.addFont(
          rootBundle.load(
            sketchFontPackage == null
                ? 'assets/fonts/$file'
                : 'packages/$sketchFontPackage/assets/fonts/$file',
          ),
        );
      }
      return loader.load();
    }(),
]);
