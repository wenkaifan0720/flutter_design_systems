/// Carbon's faces: IBM Plex Sans for every word and number, IBM Plex Mono
/// for code, IBM Plex Sans Arabic and IBM Plex Sans JP for Arabic and
/// Japanese, all bundled (OFL 1.1), and
/// Carbon's icon font.
library;

import 'package:flutter/services.dart';

import 'icons.dart' show carbonIconFamily;
import 'parts/fonts.dart';

const Map<String, Map<int, String>> _faces = {
  carbonTextFamily: {
    300: 'IBMPlexSans-300.ttf',
    400: 'IBMPlexSans-400.ttf',
    600: 'IBMPlexSans-600.ttf',
  },
  carbonMonoFamily: {400: 'IBMPlexMono-400.ttf'},
  carbonIconFamily: {400: 'CarbonIcons.ttf'},
  carbonArabicFamily: {
    400: 'IBMPlexSansArabic-400.ttf',
    600: 'IBMPlexSansArabic-600.ttf',
  },
  carbonJapaneseFamily: {
    400: 'IBMPlexSansJP-400.ttf',
    600: 'IBMPlexSansJP-600.ttf',
  },
};

/// Loads the faces Carbon bundles, so the first frame is set in them. Await
/// it before `runApp`: on the web a bundled face otherwise arrives after
/// the first frames, which flash in a fallback face.
///
/// ```dart
/// Future<void> main() async {WidgetsFlutterBinding.ensureInitialized(); await carbonLoadFonts(); runApp(const MyApp());}
/// ```
///
/// {@category Theme}
Future<void> carbonLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    () {
      final loader = FontLoader(carbonRegisteredFamily(family));
      for (final file in files.values) {
        loader.addFont(
          rootBundle.load(
            carbonFontPackage == null
                ? 'assets/fonts/$file'
                : 'packages/$carbonFontPackage/assets/fonts/$file',
          ),
        );
      }
      return loader.load();
    }(),
]);
