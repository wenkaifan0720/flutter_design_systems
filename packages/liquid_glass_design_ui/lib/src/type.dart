import 'dart:math' as math;
import 'dart:ui' as ui show TextStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

// The space Apple adds to each letter of its system font, in points, at 6, 7, 8 and on to 54 points: the tracking table for SF Pro in the
// Human Interface Guidelines (Typography) for iOS; the one for macOS differs only at 52 and 53 points, by .02. Past that it falls to none at 80.
const _spaces = [
  .24, .23, .21, .17, .12, .06, 0.0, -.08, -.15, -.23, // 6 to 15
  -.31, -.43, -.44, -.45, -.45, -.36, -.26, -.10, .07, .15, // 16 to 25
  .22, .29, .38, .40, .40, .39, .41, .40, .40, .38, // 26 to 35
  .37, .36, .37, .38, .37, .36, .37, .38, .37, .35, // 36 to 45
  .36, .37, .35, .33, .34, .35, .33, .31, .32, // 46 to 54
];

/// The space Apple's system font has after each letter at [size] points.
double systemLetterSpacing(double size) {
  if (size >= 54) return _spaces.last * math.max(80 - size, 0) / (80 - 54);
  final at = math.max(size - 6, 0.0), i = at.floor();
  return _spaces[i] + (_spaces[i + 1] - _spaces[i]) * (at - i);
}

/// A style that sets Apple's system font as Apple does: spaced for its size, and in the letterforms drawn for it, as they show once the text
/// has been scaled.
///
/// Flutter leaves both out, and words come out up to 9 % wider than an iPhone's. [GlassHost] puts this style under its pages, so every part's
/// words and an app's own [Text] have it. It holds only while the font is the system's on an iPhone, an iPad or a Mac: merged with a style
/// that names a font it is a plain [TextStyle] again, and a letter spacing of its own stays.
///
/// Every line shares what it has over its letters above and below them ([TextLeadingDistribution.even]), as Apple's do, and so does every
/// style of a part that sets a [height]. The two ways must not meet: Flutter keeps the layout of the same words in the same font, size and
/// height, and gives it to a style that shares its height the other way too, so that the words stand where the first of them did.
///
/// The baseline Flutter reports is not where the letters are drawn. They are drawn on the whole point of the text's box nearest to it, on a
/// screen of any density: a third of a point in the reckoning is none or a whole one to the eye. To fit words to Apple's, measure a picture.
///
/// To change it use [merge]: [copyWith] gives a plain [TextStyle], which has it back once it is merged into the page's, as a [Text]'s is.
class SystemTextStyle extends TextStyle {
  /// Words in the system's font.
  const SystemTextStyle({
    super.color,
    super.fontSize,
    super.fontFamily,
    super.leadingDistribution,
    super.decoration,
  });

  /// The font's name, for the `fontFamily` of an app that reads from right to left; null elsewhere.
  ///
  /// The font has no Hebrew or Arabic letters. Flutter finds Apple's own for them only when the font is named, else others: Hebrew was up
  /// to 12 % narrower than an iPhone's, and Arabic of another hand. In Latin letters nothing changes. Chinese, Japanese and Korean do
  /// better without the name: with it a Chinese line is as low as its letters, and in Japanese the kana are lighter than the kanji.
  static String? nameFor(TextDirection direction) =>
      direction == TextDirection.rtl && _onApple ? '.AppleSystemUIFont' : null;

  SystemTextStyle._(TextStyle s)
    : super(
        inherit: s.inherit,
        color: s.color,
        backgroundColor: s.backgroundColor,
        fontFamily: s.fontFamily,
        fontSize: s.fontSize,
        fontWeight: s.fontWeight,
        fontStyle: s.fontStyle,
        letterSpacing: s.letterSpacing,
        wordSpacing: s.wordSpacing,
        textBaseline: s.textBaseline,
        height: s.height,
        leadingDistribution: s.leadingDistribution,
        locale: s.locale,
        foreground: s.foreground,
        background: s.background,
        shadows: s.shadows,
        fontFeatures: s.fontFeatures,
        fontVariations: s.fontVariations,
        decoration: s.decoration,
        decorationColor: s.decorationColor,
        decorationStyle: s.decorationStyle,
        decorationThickness: s.decorationThickness,
        debugLabel: s.debugLabel,
        overflow: s.overflow,
      );

  bool _system(TextStyle s) =>
      s.inherit &&
      s.fontFamily == fontFamily &&
      (s.fontFamilyFallback?.isEmpty ?? true);

  @override
  TextStyle merge(TextStyle? other) {
    if (other == null) return this;
    final merged = super.merge(other);
    return _system(merged) ? SystemTextStyle._(merged) : merged;
  }

  @override
  ui.TextStyle getTextStyle({
    double textScaleFactor = 1,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final scaler = textScaler == TextScaler.noScaling
        ? TextScaler.linear(textScaleFactor)
        : textScaler;
    final size = fontSize;
    if (size == null || !_onApple) {
      return super.getTextStyle(textScaler: scaler);
    }
    final shown = scaler.scale(size);
    return copyWith(
      letterSpacing: letterSpacing ?? systemLetterSpacing(shown),
      // The letterforms change from 17 points to 28 and are the same beyond. In whole points, so that words growing smoothly don't ask for a
      // font at every step.
      fontVariations: [
        FontVariation.opticalSize(shown.roundToDouble().clamp(17, 28)),
        ...?fontVariations,
      ],
    ).getTextStyle(textScaler: scaler);
  }

  // A browser draws the page in another font.
  static bool get _onApple =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
}

/// Whether the words at [context] are set in Apple's system font.
bool inSystemFont(BuildContext context) =>
    SystemTextStyle._onApple &&
    DefaultTextStyle.of(context).style is SystemTextStyle;
