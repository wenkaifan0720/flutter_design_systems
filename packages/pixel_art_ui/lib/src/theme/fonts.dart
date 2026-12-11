import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The package that bundles Pixel's typefaces, or null when the app bundles
/// them itself.
// ignore: unnecessary_nullable_for_final_variable_declarations, the package's build names it.
const String? pixelFontPackage = 'pixel_art_ui';

/// [family] under the name Flutter registers it by:
/// `packages/pixel_art_ui/Pixel Art 10` from the package.
String pixelRegisteredFamily(
  String family, {
  String? package = pixelFontPackage,
}) => package == null ? family : 'packages/$package/$family';

/// One of Pixel's pixel faces: its family, the font pixels of its em, cap
/// height, ascent and descent, the line pitch it is set on (and its tight
/// one, for labels), and the Unifont grid that draws what it lacks.
///
/// Every pitch keeps the leading (line less ascent and descent) even, so the
/// baseline falls on a whole font pixel.
///
/// {@category Text}
@immutable
class PixelFace {
  /// A face of these metrics, in font pixels.
  const PixelFace({
    required this.family,
    required this.em,
    required this.cap,
    required this.ascent,
    required this.descent,
    required this.line,
    required this.tightLine,
    required this.unifont,
    required this.cjkSize,
  });

  /// Fusion Pixel's 10-pixel proportional face: body, labels, captions.
  static const PixelFace ten = PixelFace(
    family: 'Pixel Art 10',
    em: 10,
    cap: 7,
    ascent: 11,
    descent: 3,
    line: 14,
    tightLine: 12,
    unifont: 'Pixel Art Unifont 10',
    cjkSize: 10,
  );

  /// Fusion Pixel's 12-pixel proportional face: titles, display.
  static const PixelFace twelve = PixelFace(
    family: 'Pixel Art 12',
    em: 12,
    cap: 9,
    ascent: 13,
    descent: 3,
    line: 16,
    tightLine: 14,
    unifont: 'Pixel Art Unifont 12',
    cjkSize: 12,
  );

  /// Both faces, smaller first: the ladder text climbs as it scales.
  static const List<PixelFace> values = [ten, twelve];

  /// Its family name.
  final String family;

  /// Font pixels an em.
  final int em;

  /// Cap height in font pixels.
  final int cap;

  /// Ascent in font pixels.
  final int ascent;

  /// Descent in font pixels.
  final int descent;

  /// The pitch it is set on, in font pixels.
  final int line;

  /// The tight pitch for one-line labels, in font pixels.
  final int tightLine;

  /// The Unifont grid for its marks, Hebrew, Arabic and Thai.
  final String unifont;

  /// The size of the CJK companion faces that pair with it.
  final int cjkSize;

  /// The face whose registered family is [family], if one is.
  static PixelFace? ofFamily(String? family) {
    if (family == null) return null;
    for (final face in values) {
      if (family == face.family ||
          family == pixelRegisteredFamily(face.family)) {
        return face;
      }
    }
    return null;
  }

  /// The families to fall back to, in order, for [locale]: Unifont's grid,
  /// then the CJK companion packages' faces (the locale's own first), then
  /// the platform's fonts.
  List<String> fallback(Locale? locale) {
    final cjk = <(String, String)>[
      ('ja', 'Ja'),
      ('zh_hans', 'ZhHans'),
      ('zh_hant', 'ZhHant'),
      ('ko', 'Ko'),
    ];
    final first = switch ((
      locale?.languageCode,
      locale?.scriptCode,
      locale?.countryCode,
    )) {
      ('ja', _, _) => 'ja',
      ('ko', _, _) => 'ko',
      ('zh', 'Hant', _) || ('zh', _, 'TW' || 'HK' || 'MO') => 'zh_hant',
      ('zh', _, _) => 'zh_hans',
      _ => 'ja',
    };
    cjk.sort((a, b) => (a.$1 == first ? 0 : 1) - (b.$1 == first ? 0 : 1));
    return [
      pixelRegisteredFamily(unifont),
      for (final (id, name) in cjk)
        pixelRegisteredFamily(
          'Pixel Art $name $cjkSize',
          package: 'pixel_art_ui_$id',
        ),
    ];
  }

  @override
  String toString() => 'PixelFace($family)';
}

/// Whether [locale]'s script stands taller than Latin in its pixel face
/// (Arabic, Hebrew, Thai from Unifont): its lines take more room.
bool pixelTallScript(Locale? locale) => const {
  'ar',
  'fa',
  'ur',
  'ps',
  'he',
  'iw',
  'yi',
  'th',
}.contains(locale?.languageCode);

const Map<String, String> _files = {
  'Pixel Art 10': 'PixelArt10.ttf',
  'Pixel Art 12': 'PixelArt12.ttf',
  'Pixel Art Unifont 10': 'PixelArtUnifont10.ttf',
  'Pixel Art Unifont 12': 'PixelArtUnifont12.ttf',
};

/// Loads the typefaces Pixel bundles into a widget test.
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` draws text in its test font until a test loads them:
///
/// ```dart
/// setUpAll(pixelLoadFonts);
/// ```
Future<void> pixelLoadFonts() => Future.wait([
  for (final MapEntry(key: family, value: file) in _files.entries)
    (FontLoader(pixelRegisteredFamily(family))..addFont(
          rootBundle.load(
            pixelFontPackage == null
                ? 'assets/fonts/$file'
                : 'packages/$pixelFontPackage/assets/fonts/$file',
          ),
        ))
        .load(),
]);
