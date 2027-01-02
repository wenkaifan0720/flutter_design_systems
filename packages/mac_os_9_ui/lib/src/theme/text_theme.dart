import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawKeySignsFamily;

import '../grid/grid.dart';
import 'fonts.dart';

/// This package's text styles, in two typefaces: a strong one for titles, menus,
/// buttons and labels, and a small, light one for lists and notes.
///
/// With a mouse each of them has one size. With a finger they are larger, in
/// several sizes: [MacOs9Theme.of] gives the styles in the size for the screen,
/// for the finger and for the user's text size, always in letters made of whole
/// pixels.
///
/// ```dart
/// MacOs9Text('3 items', style: MacOs9Theme.of(context).textTheme.caption)
/// ```
///
/// {@category Text}
@immutable
class MacOs9TextTheme with Diagnosticable {
  /// Text styles with every value given, for pixels of 1 logical pixel.
  const MacOs9TextTheme({
    required this.body,
    required this.heading,
    required this.display,
    required this.list,
    required this.caption,
  });

  /// This package's own text styles.
  factory MacOs9TextTheme.standard() => const MacOs9TextTheme(
    body: _strong,
    heading: _strong,
    display: _strong,
    list: _light,
    caption: _light,
  );

  static const TextStyle _strong = TextStyle(
    fontFamily: 'packages/$macOs9FontPackage/$macOs9FontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  static const TextStyle _light = TextStyle(
    fontFamily: 'packages/$macOs9FontPackage/$macOs9SmallFontFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: 13 / 10,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  /// Titles, menus, buttons and labels. 12 pixels high, and 14 with a finger.
  final TextStyle body;

  /// The title of a page. 12 pixels high, and 18 with a finger.
  final TextStyle heading;

  /// A number that one sees first, such as a running time. 12 pixels high, and 34
  /// with a finger.
  final TextStyle display;

  /// The rows of lists, and everything to read. 10 pixels high, and 13 with a
  /// finger.
  final TextStyle list;

  /// Notes, second lines and everything that explains. 10 pixels high, and 12
  /// with a finger.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  MacOs9TextTheme copyWith({
    TextStyle? body,
    TextStyle? heading,
    TextStyle? display,
    TextStyle? list,
    TextStyle? caption,
  }) => MacOs9TextTheme(
    body: body ?? this.body,
    heading: heading ?? this.heading,
    display: display ?? this.display,
    list: list ?? this.list,
    caption: caption ?? this.caption,
  );

  /// The styles in the size for [grid] and [textScale], and larger when the app is
  /// [touched], as [MacOs9Theme.of] gives them.
  MacOs9TextTheme resolve(
    MacOs9Grid grid,
    double textScale, {
    bool touched = false,
  }) {
    TextStyle one(TextStyle style, int touch) {
      final letters = macOs9LettersOf(style.fontFamily);
      final size = style.fontSize ?? letters?.$2.toDouble() ?? 12;
      if (letters == null) return style.copyWith(fontSize: size * textScale);
      final (family, drawn) = letters;
      final sizes = macOs9LetterSizes[family]!;
      final enlarged = touched && drawn == sizes.keys.first;
      final (nearest, times) = lettersNear(
        family,
        (enlarged ? size / drawn * touch : size) * textScale,
      );
      return style.copyWith(
        fontFamily: macOs9RegisteredFamily(macOs9FamilyOf(family, nearest)),
        fontSize: nearest * times * grid.unit,
        height: sizes[nearest]! / nearest,
      );
    }

    return MacOs9TextTheme(
      body: one(body, 14),
      heading: one(heading, 18),
      display: one(display, 34),
      list: one(list, 13),
      caption: one(caption, 12),
    );
  }

  /// The letters of [family] that come nearest to [size] in pixels, one of its
  /// [macOs9LetterSizes], and how many times they are enlarged.
  static (int, int) lettersNear(String family, double size) {
    final sizes = macOs9LetterSizes[family]!.keys;
    var best = (sizes.first, 1);
    for (final letters in sizes) {
      final times = math.max(1, (size / letters).round());
      if ((letters * times - size).abs() <= (best.$1 * best.$2 - size).abs()) {
        best = (letters, times);
      }
    }
    return best;
  }

  /// [a] up to the middle, then [b].
  static MacOs9TextTheme lerp(MacOs9TextTheme a, MacOs9TextTheme b, double t) =>
      t < 0.5 ? a : b;

  List<TextStyle> get _all => [body, heading, display, list, caption];

  @override
  bool operator ==(Object other) =>
      other is MacOs9TextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('heading', heading))
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('list', list))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption));
  }
}
