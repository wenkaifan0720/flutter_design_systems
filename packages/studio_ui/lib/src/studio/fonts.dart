/// [studioLoadFonts]: Studio's surfaces and glyphs, loaded before the first
/// frame.
library;

import 'package:ui_core/ui_core.dart' show rawLoadFonts;

import 'parts/fonts.dart';

const List<(String, int)> _faces = [
  ('Barlow-Regular.ttf', 400),
  ('Barlow-Medium.ttf', 500),
  ('Barlow-SemiBold.ttf', 600),
  ('Barlow-Bold.ttf', 700),
];

/// Loads Barlow, the Arabic chart surface and Lucide, the glyphs every part draws
/// ([LucideIcons]), for the first frame into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts, and
/// on the web before the first frame. `flutter_test` doesn't, and draws text in
/// its test font until a test loads them, as a golden does:
///
/// ```dart
/// setUpAll(studioLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> studioLoadFonts() => rawLoadFonts({
  studioRegisteredFamily(studioFontFamily): [
    for (final (file, _) in _faces)
      studioFontPackage == null
          ? 'assets/fonts/$file'
          : 'packages/$studioFontPackage/assets/fonts/$file',
  ],
  studioRegisteredFamily('NotoSansArabic'): const [
    studioFontPackage == null
        ? 'assets/fonts/NotoSansArabic-400.ttf'
        : 'packages/$studioFontPackage/assets/fonts/NotoSansArabic-400.ttf',
  ],
  // The family `LucideIcons` names, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});
