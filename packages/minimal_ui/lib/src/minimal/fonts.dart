/// Where Minimal's typefaces come from: the `minimal_ui` package bundles Geist
/// and Geist Mono, and [minimalLoadFonts] loads them before the first frame.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'helpers/fonts.dart';

/// The typefaces Minimal bundles, by family, each file's name under
/// `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Geist': ['Geist-400', 'Geist-500', 'Geist-600'],
  'GeistMono': ['GeistMono-400', 'GeistMono-500', 'GeistMono-600'],
};

/// Loads the typefaces Minimal bundles and Lucide, the glyphs every part draws
/// ([LucideIcons], on its 300 cut and its own typeface) into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(minimalLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> minimalLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    minimalFontFamily(family): [
      for (final file in files)
        minimalFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$minimalFontPackage/assets/fonts/$file.ttf',
    ],
  // Lucide's families Minimal draws, as Flutter registers a package's fonts:
  // the 300 cut a glyph is re-cut onto, and the typeface's own.
  'packages/lucide_icons_flutter/Lucide300': const [
    'packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf',
  ],
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
