/// Where Minimal's typefaces come from: the `minimal_ui` package bundles Geist
/// and Geist Mono, and [minimalLoadFonts] loads them before the first frame.
library;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
Future<void> minimalLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
  for (final (family, file) in _glyphs) _glyphLoader(family, file).load(),
]);

/// Lucide's families Minimal draws, each with its file in Lucide's package:
/// the 300 cut a glyph is re-cut onto, and the typeface's own.
const List<(String, String)> _glyphs = [
  ('Lucide300', 'assets/build_font/LucideVariable-w300.ttf'),
  ('Lucide', 'assets/lucide.ttf'),
];

/// [family] from Lucide's own package, under the name its glyphs ask for.
FontLoader _glyphLoader(String family, String file) {
  final package = LucideIcons.search.fontPackage;
  return FontLoader('packages/$package/$family')
    ..addFont(rootBundle.load('packages/$package/$file'));
}

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(minimalFontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        minimalFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$minimalFontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
