/// Carbon's typefaces: IBM Plex Sans for every word and number, IBM Plex Mono
/// for code and IBM Plex Sans Arabic for Arabic, all bundled (OFL 1.1), and
/// Carbon's icon font.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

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
};

/// Loads the typefaces Carbon bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(carbonLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
///
/// {@category Theme}
Future<void> carbonLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    carbonRegisteredFamily(family): [
      for (final file in files.values)
        carbonFontPackage == null
            ? 'assets/fonts/$file'
            : 'packages/$carbonFontPackage/assets/fonts/$file',
    ],
});
