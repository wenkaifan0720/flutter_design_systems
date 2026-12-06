/// Where Comic's typefaces come from. An app the host builds bundles Bangers and ShantellSans itself; the `comic_ui` package bundles them in the
/// package, and its build sets [comicFontPackage] to its own name, which is the one line in which the package differs
/// from this source.
library;

import 'package:flutter/services.dart';

/// The package that bundles Comic's typefaces, or null when the app does. Every Comic text style passes it as
/// `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? comicFontPackage = 'comic_ui';

/// [family] under the name Flutter registers it by: `ShantellSans` when the app bundles it, `packages/comic_ui/ShantellSans` from the
/// package. A test that loads the typefaces itself loads them under this name.
///
/// ```dart
/// final loader = FontLoader(comicFontFamily('ShantellSans'))..addFont(bytes);
/// await loader.load();
/// ```
String comicFontFamily(String family) =>
    comicFontPackage == null ? family : 'packages/$comicFontPackage/$family';

/// The typefaces Comic bundles, by family, each file's name under `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Bangers': ['Bangers-Regular'],
  'ShantellSans': [
    'ShantellSans-400',
    'ShantellSans-500',
    'ShantellSans-600',
    'ShantellSans-700',
    'ShantellSans-800',
  ],
};

/// Loads the typefaces Comic bundles and the Lucide icon font its parts draw their glyphs from (`ComicGlyphs`) into
/// a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and on the web before the first frame.
/// `flutter_test` doesn't, and draws text in its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(comicLoadFonts);
/// ```
Future<void> comicLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
  _icons().load(),
]);

/// The Lucide icon font under the family `ComicGlyphs` names, as Flutter registers a package's font.
FontLoader _icons() => FontLoader('packages/lucide_icons_flutter/Lucide')
  ..addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(comicFontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        comicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$comicFontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
