import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawKeySignsFamily;

import 'fonts.dart';

/// This package's text styles, all in MacOsX Sans.
///
/// With a finger they are larger: [MacOsXTheme.of] gives them in the size for
/// it.
///
/// ```dart
/// Text('3 items', style: MacOsXTheme.of(context).textTheme.caption)
/// ```
///
/// {@category Text}
@immutable
class MacOsXTextTheme with Diagnosticable {
  /// Text styles with every value given.
  const MacOsXTextTheme({
    required this.title,
    required this.body,
    required this.heading,
    required this.menu,
    required this.caption,
  });

  /// This package's own text styles, for a mouse or, when [touched], for a finger.
  factory MacOsXTextTheme.standard({bool touched = false}) => touched
      ? MacOsXTextTheme(
          title: _style(17, 21, FontWeight.w700),
          body: _style(15, 19),
          heading: _style(15, 19, FontWeight.w700),
          menu: _style(16, 20),
          caption: _style(13, 16),
        )
      : MacOsXTextTheme(
          title: _style(15, 18, FontWeight.w700),
          body: _style(13, 16),
          heading: _style(13, 16, FontWeight.w700),
          menu: _style(14, 17).copyWith(letterSpacing: -.1),
          caption: _style(11, 13),
        );

  static TextStyle _style(
    double size,
    double line, [
    FontWeight weight = FontWeight.w400,
  ]) => TextStyle(
    // Not with `package`, which would look for the fallback in this one, too.
    fontFamily: macOsXFontPackage == null
        ? macOsXFontFamily
        : 'packages/$macOsXFontPackage/$macOsXFontFamily',
    fontFamilyFallback: const [rawKeySignsFamily],
    fontSize: size,
    fontWeight: weight,
    height: line / size,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    decoration: TextDecoration.none,
  );

  /// The title of a page or of a part of it. Bold, 15 high, and 17 with a finger.
  final TextStyle title;

  /// Buttons, labels and lists. 13 high, and 15 with a finger.
  final TextStyle body;

  /// The title of a group. Bold, 13 high, and 15 with a finger.
  final TextStyle heading;

  /// Menus. 14 high, and 16 with a finger.
  final TextStyle menu;

  /// Notes and everything that explains. 11 high, and 13 with a finger.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  MacOsXTextTheme copyWith({
    TextStyle? title,
    TextStyle? body,
    TextStyle? heading,
    TextStyle? menu,
    TextStyle? caption,
  }) => MacOsXTextTheme(
    title: title ?? this.title,
    body: body ?? this.body,
    heading: heading ?? this.heading,
    menu: menu ?? this.menu,
    caption: caption ?? this.caption,
  );

  List<TextStyle> get _all => [title, body, heading, menu, caption];

  @override
  bool operator ==(Object other) =>
      other is MacOsXTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('heading', heading))
      ..add(DiagnosticsProperty<TextStyle>('menu', menu))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption));
  }
}
