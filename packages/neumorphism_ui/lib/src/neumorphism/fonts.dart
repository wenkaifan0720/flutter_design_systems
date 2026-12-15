/// Where Neumorphism's typefaces come from: Manrope, bundled in the package, and [neumorphicLoadFonts], which loads them
/// before the first frame.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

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
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> neumorphicLoadFonts() => rawLoadFonts({
  for (final MapEntry(key: family, value: files) in _faces.entries)
    neumorphicFontFamily(family): [
      for (final file in files)
        neumorphicFontPackage == null
            ? 'assets/fonts/$file.ttf'
            : 'packages/$neumorphicFontPackage/assets/fonts/$file.ttf',
    ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
