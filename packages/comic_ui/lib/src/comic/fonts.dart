/// Where Comic's typefaces come from: the `comic_ui` package bundles Bangers and ShantellSans, and every Comic text
/// style loads them from the package [comicFontPackage] names.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The package that bundles Comic's typefaces, or null when the app does. Every Comic text style passes it as
/// `TextStyle.package`.
// ignore: unnecessary_nullable_for_final_variable_declarations, null where an app bundles the fonts itself.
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
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> comicLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    comicFontFamily(family): [
      for (final file in files)
        comicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$comicFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `ComicGlyphs` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
