/// [studioLoadFonts]: Studio's surfaces and glyphs, loaded before the first
/// frame.
library;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
Future<void> studioLoadFonts() async {
  final assets = studioFontPackage == null
      ? 'assets/fonts'
      : 'packages/$studioFontPackage/assets/fonts';
  final loader = FontLoader(studioRegisteredFamily(studioFontFamily));
  for (final (file, _) in _faces) {
    loader.addFont(rootBundle.load('$assets/$file'));
  }
  final arabic = FontLoader(studioRegisteredFamily('NotoSansArabic'))
    ..addFont(rootBundle.load('$assets/NotoSansArabic-400.ttf'));
  // Lucide from its own package, under the family its glyphs name.
  const glyph = LucideIcons.mic;
  final glyphs = FontLoader('packages/${glyph.fontPackage}/${glyph.fontFamily}')
    ..addFont(
      rootBundle.load('packages/${glyph.fontPackage}/assets/lucide.ttf'),
    );
  await Future.wait([loader.load(), arabic.load(), glyphs.load()]);
}
