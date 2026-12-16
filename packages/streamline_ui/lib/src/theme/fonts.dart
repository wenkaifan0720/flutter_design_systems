import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The typeface Streamline sets its words in, Jost, bundled with the package.
const String streamlineFontFamily = 'Jost';

/// The package Jost comes from.
const String streamlineFontPackage = 'streamline_ui';

/// The typefaces Streamline sets letters in that Jost does not draw, bundled
/// with the package: Noto Kufi Arabic, a geometric Kufi drawn to Jost's
/// weights, for Arabic, Persian and Urdu.
///
/// Its line box is Jost's, so a line that mixes the two is as tall as a line
/// of Jost. Like [streamlineFontFamily], it is named from
/// [streamlineFontPackage]:
///
/// ```dart
/// const TextStyle(
///   fontFamily: streamlineFontFamily,
///   fontFamilyFallback: streamlineFontFamilyFallback,
///   package: streamlineFontPackage,
/// )
/// ```
///
/// {@category Theme}
const List<String> streamlineFontFamilyFallback = ['Noto Kufi Arabic'];

// Scripts Jost does not draw and that take no tracking: joined scripts break
// under letter spacing, and CJK, Thai and the Indic scripts need none.
final RegExp _untracked = RegExp(
  '[Ͱ-Ͽ֐-׿؀-ۿݐ-ݿࢠ-ࣿ'
  'ऀ-෿฀-๿ᄀ-ᇿἀ-῿　-鿿'
  '가-힯豈-﫿יִ-﷿ﹰ-﻿]',
);

// Scripts whose platform fonts render heavier than Jost at the same weight
// (Arabic is drawn in the bundled Kufi, to Jost's weights).
final RegExp _heavyFallback = RegExp(
  '[ऀ-෿฀-๿ᄀ-ᇿ　-鿿'
  '가-힯豈-﫿]',
);

/// [style] fitted to the script of [text]: no letter spacing on scripts Jost
/// does not draw, and one weight lighter where the platform's font for them
/// renders heavier than Jost.
TextStyle streamlineScriptStyle(TextStyle style, String text) {
  if (!_untracked.hasMatch(text)) return style;
  final weight = style.fontWeight;
  final lighter =
      weight != null && weight.value >= 600 && _heavyFallback.hasMatch(text);
  return style.copyWith(
    letterSpacing: 0,
    fontWeight: lighter
        ? FontWeight.lerp(weight, FontWeight.w400, 1 / 3)
        : weight,
  );
}

/// Loads Jost, Streamline's face, and Noto Kufi Arabic before the first
/// frame, so no text is first drawn in a fallback face. An app may await it
/// before `runApp`; a test calls it once:
///
/// ```dart
/// setUpAll(streamlineLoadFonts);
/// ```
///
/// It never fails: a face that cannot load (an asset left out of a build, a
/// damaged file) is reported to [FlutterError.onError] by name while the rest
/// load. Its text falls back to the platform's face, and an app that awaits
/// this starts.
///
/// {@category Theme}
Future<void> streamlineLoadFonts() => rawLoadFonts({
  for (final (family, file) in const [
    (streamlineFontFamily, 'Jost'),
    ('Noto Kufi Arabic', 'NotoKufiArabic'),
  ])
    'packages/$streamlineFontPackage/$family': [
      for (final weight in const [400, 500, 600])
        'packages/$streamlineFontPackage/assets/fonts/$file-$weight.ttf',
    ],
});
