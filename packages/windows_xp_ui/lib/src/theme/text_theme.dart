import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawKeySignsFamily;

import '../grid/grid.dart';
import 'fonts.dart';

/// This package's text styles.
///
/// All text has one size, with bold letters for titles. [WinXpTheme.of] gives
/// the styles in the size for the screen and for the user's text size, always in
/// letters made of whole pixels.
///
/// ```dart
/// WinXpText('Due today', style: WinXpTheme.of(context).textTheme.title)
/// ```
///
/// {@category Text}
@immutable
class WinXpTextTheme with Diagnosticable {
  /// Text styles with every value given, for a mouse and for pixels of 1 logical
  /// pixel.
  const WinXpTextTheme({
    required this.body,
    required this.title,
    required this.heading,
    required this.caption,
    required this.windowTitle,
  });

  /// This package's own text styles.
  factory WinXpTextTheme.standard() => const WinXpTextTheme(
    body: _plain,
    title: _bold,
    heading: _bold,
    caption: _plain,
    windowTitle: _smooth,
  );

  static const TextStyle _plain = TextStyle(
    fontFamily: 'packages/$winXpFontPackage/$winXpFontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: winXpLine / winXpFontSize,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  static const TextStyle _bold = TextStyle(
    fontFamily: 'packages/$winXpFontPackage/$winXpFontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: winXpLine / winXpFontSize,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  static const TextStyle _smooth = TextStyle(
    fontFamily: 'packages/$winXpFontPackage/$winXpTitleFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 16 / 13,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: .15,
    decoration: TextDecoration.none,
  );

  /// Most text. 11 pixels high.
  final TextStyle body;

  /// The title of a section, bold. 11 pixels high.
  final TextStyle title;

  /// The title of a page, bold. 11 pixels high.
  final TextStyle heading;

  /// What is less important, such as a second line. 11 pixels high.
  final TextStyle caption;

  /// The title of a window, in smooth letters. 13 pixels high.
  final TextStyle windowTitle;

  /// A copy with the given styles replaced.
  WinXpTextTheme copyWith({
    TextStyle? body,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? caption,
    TextStyle? windowTitle,
  }) => WinXpTextTheme(
    body: body ?? this.body,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    caption: caption ?? this.caption,
    windowTitle: windowTitle ?? this.windowTitle,
  );

  /// The styles in the size for [grid] and [textScale], and larger when the app is
  /// [touched], as [WinXpTheme.of] gives them.
  WinXpTextTheme resolve(
    WinXpGrid grid,
    double textScale, {
    bool touched = false,
  }) {
    TextStyle one(TextStyle style, int touch) {
      final size = style.fontSize ?? winXpFontSize.toDouble();
      final drawn = winXpLetterSizeOf(style.fontFamily);
      if (drawn == null) {
        final times =
            (touched ? touch / 13 : 1) *
            textScale *
            (style.fontFamily == _smooth.fontFamily ? grid.unit : 1);
        return style.apply(fontSizeFactor: times, letterSpacingFactor: times);
      }
      if (!touched || drawn != winXpFontSize) {
        final steps = math.max(1, (size * textScale / drawn).round());
        return style.copyWith(fontSize: drawn * steps * grid.unit);
      }
      final (letters, steps) = _nearest(
        size / winXpFontSize * touch * textScale,
      );
      return style.copyWith(
        fontFamily: winXpRegisteredFamily(winXpFamilyOf(letters)),
        fontSize: letters * steps * grid.unit,
        height: winXpLetterSizes[letters]! / letters,
      );
    }

    return WinXpTextTheme(
      body: one(body, 15),
      title: one(title, 15),
      heading: one(heading, 18),
      caption: one(caption, 13),
      windowTitle: one(windowTitle, 17),
    );
  }

  // The letters that come nearest to [size], and how many times they are
  // enlarged.
  static (int, int) _nearest(double size) {
    var best = (winXpFontSize, 1);
    for (final letters in winXpLetterSizes.keys) {
      final steps = math.max(1, (size / letters).round());
      if ((letters * steps - size).abs() < (best.$1 * best.$2 - size).abs()) {
        best = (letters, steps);
      }
    }
    return best;
  }

  /// [a] up to the middle, then [b].
  static WinXpTextTheme lerp(WinXpTextTheme a, WinXpTextTheme b, double t) =>
      t < 0.5 ? a : b;

  List<TextStyle> get _all => [body, title, heading, caption, windowTitle];

  @override
  bool operator ==(Object other) =>
      other is WinXpTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('heading', heading))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption))
      ..add(DiagnosticsProperty<TextStyle>('windowTitle', windowTitle));
  }
}
