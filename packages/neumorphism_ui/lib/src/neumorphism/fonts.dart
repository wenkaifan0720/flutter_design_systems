/// Where Neumorphism's typefaces come from: Manrope, bundled in the package, and [neumorphicLoadFonts], which loads them
/// before the first frame.
library;

import 'package:flutter/services.dart';

import 'helpers/fonts.dart';

/// The typefaces Neumorphism bundles, by family, each file's name under `assets/fonts/`.
const Map<String, List<String>> _faces = {
  'Manrope': [
    'Manrope-250',
    'Manrope-300',
    'Manrope-400',
    'Manrope-500',
    'Manrope-600',
    'Manrope-700',
    'Manrope-800',
  ],
};

/// Loads the typefaces Neumorphism bundles and the Lucide icon font its glyphs
/// ([NeumorphicGlyphs]) are drawn in into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(neumorphicLoadFonts);
/// ```
Future<void> neumorphicLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: files) in _faces.entries)
    _loader(family, files).load(),
  // The family `LucideIcons` names, as Flutter registers a package's font.
  (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
        rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
      ))
      .load(),
]);

FontLoader _loader(String family, List<String> files) {
  final loader = FontLoader(neumorphicFontFamily(family));
  for (final file in files) {
    loader.addFont(
      rootBundle.load(
        neumorphicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$neumorphicFontPackage/assets/fonts/$file.ttf',
      ),
    );
  }
  return loader;
}
