import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How an [AntSurface] looks: its fill, border, corners, shadow and focus ring.
///
/// {@category Surfaces}
@immutable
class AntFace with Diagnosticable {
  /// A box with [fill].
  const AntFace({
    this.fill = const Color(0x00000000),
    this.line,
    this.lineWidth = 1,
    this.isRimmed = false,
    this.dashed = false,
    this.radius = 6,
    this.corners,
    this.shadows = const [],
    this.glow,
    this.veil,
    this.focus = false,
    this.focusGap = 1,
  });

  /// The colour. It can be transparent.
  final Color fill;

  /// The colour of the border; null for none.
  final Color? line;

  /// The width of the border.
  final double lineWidth;

  /// Whether the border is drawn over the content instead of under it.
  final bool isRimmed;

  /// Whether the border is dashed.
  final bool dashed;

  /// The radius of all corners; [double.infinity] makes round ends.
  final double radius;

  /// The radius of each corner, instead of [radius], such as for a button in a
  /// group.
  final BorderRadius? corners;

  /// The shadows.
  final List<BoxShadow> shadows;

  /// The colour of the band around a focused field, 2 wide; null for none.
  final Color? glow;

  /// The colour over the box and its border while it is pressed; null for none.
  final Color? veil;

  /// Whether the focus ring is shown.
  final bool focus;

  /// The space between the box and the focus ring; below 0, the ring is inside
  /// the box.
  final double focusGap;

  /// A copy with the values you give.
  AntFace copyWith({
    Color? fill,
    Color? line,
    double? lineWidth,
    bool? isRimmed,
    bool? dashed,
    double? radius,
    BorderRadius? corners,
    List<BoxShadow>? shadows,
    Color? glow,
    Color? veil,
    bool? focus,
    double? focusGap,
  }) => AntFace(
    fill: fill ?? this.fill,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    isRimmed: isRimmed ?? this.isRimmed,
    dashed: dashed ?? this.dashed,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    shadows: shadows ?? this.shadows,
    glow: glow ?? this.glow,
    veil: veil ?? this.veil,
    focus: focus ?? this.focus,
    focusGap: focusGap ?? this.focusGap,
  );

  /// The rounded box of this face in [rect].
  RRect boxIn(Rect rect) {
    final most = rect.shortestSide / 2;
    final own = corners;
    if (own == null) {
      return RRect.fromRectAndRadius(
        rect,
        Radius.circular(radius < most ? radius : most),
      );
    }
    return own.toRRect(rect).scaleRadii();
  }

  static Color? _colour(Color? a, Color? b, double t) => a == null && b == null
      ? null
      : _mix(
          // One that comes or goes is its own colour from the start.
          a ?? b!.withValues(alpha: 0),
          b ?? a!.withValues(alpha: 0),
          t,
        );

  // As a browser does it, each counts for as much as it is seen. With
  // Color.lerp the black in a grey one sees through shows on the way.
  static Color _mix(Color a, Color b, double t) {
    if (a.a == b.a) return Color.lerp(a, b, t)!;
    final now = lerpDouble(a.a, b.a, t)!;
    if (now <= 0) return b.withValues(alpha: 0);
    return Color.lerp(a, b, b.a * t / now)!.withValues(alpha: now.clamp(0, 1));
  }

  /// Between [a] and [b]. The focus ring appears at once.
  static AntFace lerp(AntFace a, AntFace b, double t) {
    if (t <= 0 && a.focus == b.focus) return a;
    if (t >= 1) return b;
    return AntFace(
      fill: _mix(a.fill, b.fill, t),
      line: _colour(a.line, b.line, t),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      isRimmed: b.isRimmed,
      dashed: b.dashed,
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t)!,
      glow: _colour(a.glow, b.glow, t),
      veil: b.veil,
      focus: b.focus,
      focusGap: b.focusGap,
    );
  }

  List<Object?> get _all => [
    fill,
    line,
    lineWidth,
    isRimmed,
    dashed,
    radius,
    corners,
    glow,
    veil,
    focus,
    focusGap,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntFace &&
          listEquals(other._all, _all) &&
          listEquals(other.shadows, shadows);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(_all), Object.hashAll(shadows));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(FlagProperty('focus', value: focus, ifTrue: 'focus'));
  }
}
