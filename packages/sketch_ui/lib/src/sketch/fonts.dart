/// Sketch's faces: Caveat for the words you scan, Shantell Sans for the
/// words you read, Noto Sans Arabic for Arabic, all bundled (OFL).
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

/// Loads the faces Sketch bundles, so the first frame is set in them. Await
/// it before `runApp`: on the web a bundled face otherwise arrives after
/// the first frames, which flash in a fallback face.
///
/// ```dart
/// Future<void> main() async {WidgetsFlutterBinding.ensureInitialized(); await sketchLoadFonts(); runApp(const MyApp());}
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
