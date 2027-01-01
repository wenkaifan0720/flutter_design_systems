// Fluent 2 for phones: its fonts and text styles, read from Fluent UI Apple
// (FluentTheme+iOS.swift, GlobalTokens+iOS.swift at b2be72ba) and Fluent UI
// Android (FluentAliasTokens.kt, FluentGlobalTokens.kt at 4ecb8bd4). Not
// exported.
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../theme.dart';

/// Whether a phone's design on [platform] has iOS's sizes and font.
bool fluent2IsApple(TargetPlatform platform) =>
    platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

/// [Fluent2Typeface.mobile] of iOS or of Android.
Fluent2Typeface fluent2MobileTypeface({required bool apple}) =>
    apple ? const _IosTypeface() : const _AndroidTypeface();

/// The phone's own font. The two are one setting: a theme changes from one to
/// the other with the platform, so they are equal.
sealed class _MobileTypeface extends Fluent2Typeface {
  const _MobileTypeface({required super.family}) : super(package: null);

  /// The family at [size], and the space after each letter.
  (String, double) _at(double size);

  @override
  TextStyle style(double size, double line, int weight, Color? color) {
    final (family, space) = _at(size);
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: const [Fluent2ThemeData.face],
      fontSize: size,
      height: line / size,
      fontWeight: FontWeight(weight),
      letterSpacing: space,
      leadingDistribution: TextLeadingDistribution.even,
      color: color,
    );
  }

  @override
  bool operator ==(Object other) => other is _MobileTypeface;

  @override
  int get hashCode => (_MobileTypeface).hashCode;
}

final class _IosTypeface extends _MobileTypeface {
  const _IosTypeface() : super(family: 'CupertinoSystemText');

  // The space Apple adds to each letter at a size (the tracking table in the
  // Human Interface Guidelines); Flutter leaves it out.
  static const Map<int, double> _tracking = {
    13: -.08,
    15: -.23,
    17: -.43,
    20: -.45,
    22: -.26,
    28: .38,
    34: .40,
  };

  @override
  (String, double) _at(double size) => (
    size < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay',
    _tracking[size.round()] ?? 0,
  );
}

final class _AndroidTypeface extends _MobileTypeface {
  const _AndroidTypeface() : super(family: 'Roboto');

  @override
  (String, double) _at(double size) => (family, 0);
}

/// The text styles of a phone in [typeface]. Fluent's web has more steps than
/// its phones: a step without one of its own takes the nearest. iOS's line
/// heights are the system's, which Fluent leaves as they are.
Fluent2TypeRamp fluent2MobileRamp(
  Fluent2Typeface typeface, {
  required bool apple,
}) {
  TextStyle step(double size, double line, int weight) =>
      typeface.style(size, line, weight, null);
  return apple
      ? Fluent2TypeRamp(
          caption2: step(12, 16, 400),
          caption2Strong: step(12, 16, 600),
          caption1: step(13, 18, 400),
          caption1Strong: step(13, 18, 600),
          caption1Stronger: step(13, 18, 700),
          body1: step(17, 22, 400),
          body1Strong: step(17, 22, 600),
          body1Stronger: step(17, 22, 700),
          body2: step(17, 22, 400),
          subtitle2: step(17, 22, 600),
          subtitle2Stronger: step(17, 22, 700),
          subtitle1: step(20, 25, 600),
          title3: step(22, 28, 600),
          title2: step(28, 34, 700),
          title1: step(34, 41, 700),
          largeTitle: step(34, 41, 700),
          display: step(60, 72, 700),
        )
      : Fluent2TypeRamp(
          caption2: step(12, 16, 400),
          caption2Strong: step(12, 16, 500),
          caption1: step(13, 16, 400),
          caption1Strong: step(13, 16, 500),
          caption1Stronger: step(13, 16, 700),
          body1: step(16, 24, 400),
          body1Strong: step(16, 24, 600),
          body1Stronger: step(16, 24, 700),
          body2: step(16, 24, 400),
          subtitle2: step(16, 24, 600),
          subtitle2Stronger: step(16, 24, 700),
          subtitle1: step(20, 24, 500),
          title3: step(24, 32, 700),
          title2: step(24, 32, 700),
          title1: step(34, 44, 400),
          largeTitle: step(34, 44, 400),
          display: step(60, 72, 400),
        );
}
