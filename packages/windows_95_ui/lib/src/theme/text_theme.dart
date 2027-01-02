import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawKeySignsFamily;

import '../grid/grid.dart';
import 'fonts.dart';

/// The text styles of this design system.
///
/// With a mouse all text has one size, with bold letters for titles. With a
/// finger it is larger, in three sizes: [Win95Theme.of] gives the styles in the
/// size for the screen, for the finger and for the user's text size, always in
/// letters made of whole pixels.
///
/// ```dart
/// Win95Text('Due today', style: Win95Theme.of(context).textTheme.title)
/// ```
///
/// {@category Text}
@immutable
class Win95TextTheme with Diagnosticable {
  /// Text styles with every value given, for a mouse and for pixels of 1 logical
  /// pixel.
  const Win95TextTheme({
    required this.body,
    required this.title,
    required this.heading,
    required this.caption,
  });

  /// The design system's own text styles.
  factory Win95TextTheme.standard() => const Win95TextTheme(
    body: _plain,
    title: _bold,
    heading: _bold,
    caption: _plain,
  );

  static const TextStyle _plain = TextStyle(
    fontFamily: 'packages/$win95FontPackage/$win95FontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: win95Line / win95FontSize,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  static const TextStyle _bold = TextStyle(
    fontFamily: 'packages/$win95FontPackage/$win95FontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: win95Line / win95FontSize,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  /// Most text. 11 pixels high, and 15 with a finger.
  final TextStyle body;

  /// The title of a window or of a section, bold. 11 pixels high, and 15 with a
  /// finger.
  final TextStyle title;

  /// The title of a page, bold. 11 pixels high, and 18 with a finger.
  final TextStyle heading;

  /// What is less important, such as a second line. 11 pixels high, and 13 with a
  /// finger.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  Win95TextTheme copyWith({
    TextStyle? body,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? caption,
  }) => Win95TextTheme(
    body: body ?? this.body,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    caption: caption ?? this.caption,
  );

  /// The styles in the size for [grid] and [textScale], and larger when the app is
  /// [touched], as [Win95Theme.of] gives them.
  Win95TextTheme resolve(
    Win95Grid grid,
    double textScale, {
    bool touched = false,
  }) {
    TextStyle one(TextStyle style, int touch) {
      final size = style.fontSize ?? win95FontSize.toDouble();
      final drawn = win95LetterSizeOf(style.fontFamily);
      if (drawn == null) return style.copyWith(fontSize: size * textScale);
      if (!touched || drawn != win95FontSize) {
        final steps = math.max(1, (size * textScale / drawn).round());
        return style.copyWith(fontSize: drawn * steps * grid.unit);
      }
      final (letters, steps) = _nearest(
        size / win95FontSize * touch * textScale,
      );
      return style.copyWith(
        fontFamily: win95RegisteredFamily(win95FamilyOf(letters)),
        fontSize: letters * steps * grid.unit,
        height: win95LetterSizes[letters]! / letters,
      );
    }

    return Win95TextTheme(
      body: one(body, 15),
      title: one(title, 15),
      heading: one(heading, 18),
      caption: one(caption, 13),
    );
  }

  // The letters that come nearest to [size], and how many times they are
  // enlarged.
  static (int, int) _nearest(double size) {
    var best = (win95FontSize, 1);
    for (final letters in win95LetterSizes.keys) {
      final steps = math.max(1, (size / letters).round());
      if ((letters * steps - size).abs() < (best.$1 * best.$2 - size).abs()) {
        best = (letters, steps);
      }
    }
    return best;
  }

  /// [a] up to the middle, then [b].
  static Win95TextTheme lerp(Win95TextTheme a, Win95TextTheme b, double t) =>
      t < 0.5 ? a : b;

  List<TextStyle> get _all => [body, title, heading, caption];

  @override
  bool operator ==(Object other) =>
      other is Win95TextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('heading', heading))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption));
  }
}
