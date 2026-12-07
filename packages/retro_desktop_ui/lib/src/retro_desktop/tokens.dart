import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How much space the parts give their contents, as a share of the look's own. A part's padding and gaps scale with it,
/// each to a whole logical pixel; its touch target keeps its minimum.
///
/// The three steps are [standard], [comfortable] and [compact]; an app passes any share of its own
/// (`RetroDesktopDensity(0.9)`, `RetroDesktopDensity(1.5)`): each padding and gap still lands on a whole pixel.
///
/// The theme's default is [adaptivePlatformDensity]: [compact] where a pointer is the usual input (macOS, Windows,
/// Linux), [standard] on touch.
@immutable
class RetroDesktopDensity with Diagnosticable {
  /// A density that gives the parts [share] of the look's own space: 1 is [standard].
  const RetroDesktopDensity(this.share);

  /// The look's own spacing.
  static const RetroDesktopDensity standard = RetroDesktopDensity(1);

  /// A fifth more space: for reading, or for hands less sure of a pointer.
  static const RetroDesktopDensity comfortable = RetroDesktopDensity(1.2);

  /// A fifth less space: a desktop's denser rows and toolbars.
  static const RetroDesktopDensity compact = RetroDesktopDensity(.8);

  /// The share of the look's own space: 1 is [standard].
  final double share;

  double get _factor => share;

  /// The density a platform expects: [compact] on macOS, Windows and Linux,
  /// [standard] on Android, iOS and Fuchsia.
  static RetroDesktopDensity get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// The multiplier applied to horizontal spacing.
  double get horizontal => _factor;

  /// The multiplier applied to vertical spacing.
  double get vertical => _factor;

  /// [value] with its sides scaled by this density, each to a whole logical
  /// pixel: a surface keeps a whole height, and what stands under it the pixel
  /// grid (a fifth of 7 left a button 37.2 high, every row below it a fifth
  /// of a pixel off the grid and its text half a device pixel off its surface's
  /// middle).
  EdgeInsets apply(EdgeInsetsGeometry value, TextDirection direction) {
    final resolved = value.resolve(direction);
    return EdgeInsets.fromLTRB(
      (resolved.left * horizontal).roundToDouble(),
      (resolved.top * vertical).roundToDouble(),
      (resolved.right * horizontal).roundToDouble(),
      (resolved.bottom * vertical).roundToDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopDensity && other.share == share;

  @override
  int get hashCode => share.hashCode;

  @override
  String toStringShort() => 'RetroDesktopDensity($share)';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('share', share));
  }
}

/// The look's spacing, on its own 2 px grid. Platinum measured its parts in
/// whole pixels, and its metrics are mostly even but not on a 4 or 8 point
/// scale (6 from a window's frame to what it holds, 10 and 14 in its
/// dialogs). An inset measured from a part's outer edge counts the part's
/// 1 px bevel or rule as well: a step and [px] (9 is [s8] and a pixel).
/// Parts scale these by their density.
///
/// ```dart
/// Padding(padding: EdgeInsets.all(RetroDesktopSpacing.s6), child: child)
/// ```
abstract final class RetroDesktopSpacing {
  /// One whole pixel, a bevel's or a rule's width.
  static const double px = 1;

  /// 2 px, the grid's step.
  static const double s2 = 2;

  /// 4 px.
  static const double s4 = 4;

  /// 6 px.
  static const double s6 = 6;

  /// 8 px.
  static const double s8 = 8;

  /// 10 px.
  static const double s10 = 10;

  /// 12 px.
  static const double s12 = 12;

  /// 14 px.
  static const double s14 = 14;

  /// 16 px.
  static const double s16 = 16;

  /// 18 px.
  static const double s18 = 18;

  /// 20 px.
  static const double s20 = 20;

  /// 24 px.
  static const double s24 = 24;

  /// 32 px.
  static const double s32 = 32;

  /// 40 px.
  static const double s40 = 40;
}

/// The look's line widths, read by every part that draws in its hand: a 1 px frame and rule, as the period drew them,
/// and a 2 px heavy line (a default button's ring). An app sets its own on the theme
/// (`RetroDesktopThemeData(strokes:)`); a width that is not a whole pixel draws anti-aliased, off the period's grid.
///
/// ```dart
/// const RetroDesktopStrokes(regular: 2, heavy: 3)
/// ```
@immutable
class RetroDesktopStrokes with Diagnosticable {
  /// Line widths in logical pixels.
  const RetroDesktopStrokes({
    this.hairline = 1,
    this.regular = 1,
    this.heavy = 2,
  });

  /// The look's widths.
  static const RetroDesktopStrokes standard = RetroDesktopStrokes();

  /// The width of fine rules in logical pixels.
  final double hairline;

  /// The width of ordinary outlines in logical pixels.
  final double regular;

  /// The width of emphasized outlines in logical pixels.
  final double heavy;

  /// A copy with the given widths replaced.
  RetroDesktopStrokes copyWith({
    double? hairline,
    double? regular,
    double? heavy,
  }) => RetroDesktopStrokes(
    hairline: hairline ?? this.hairline,
    regular: regular ?? this.regular,
    heavy: heavy ?? this.heavy,
  );

  /// Between [a] and [b].
  static RetroDesktopStrokes lerp(
    RetroDesktopStrokes a,
    RetroDesktopStrokes b,
    double t,
  ) => RetroDesktopStrokes(
    hairline: lerpDouble(a.hairline, b.hairline, t)!,
    regular: lerpDouble(a.regular, b.regular, t)!,
    heavy: lerpDouble(a.heavy, b.heavy, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopStrokes &&
      other.hairline == hairline &&
      other.regular == regular &&
      other.heavy == heavy;
  @override
  int get hashCode => Object.hash(hairline, regular, heavy);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('hairline', hairline, defaultValue: 1))
      ..add(DoubleProperty('regular', regular, defaultValue: 1))
      ..add(DoubleProperty('heavy', heavy, defaultValue: 2));
  }
}
