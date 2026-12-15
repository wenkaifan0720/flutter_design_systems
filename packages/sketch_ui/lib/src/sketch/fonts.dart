/// Sketch's typefaces: Caveat for the text you scan, Shantell Sans for the
/// text you read, Noto Sans Arabic for Arabic, all bundled (OFL).
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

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
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
///
/// {@category Theme}
Future<void> sketchLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    sketchRegisteredFamily(family): [
      for (final file in files.values)
        sketchFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$sketchFontPackage/assets/fonts/$file',
    ],
});
