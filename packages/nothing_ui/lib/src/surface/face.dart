import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How a [NothingSurface] looks: its background, its outline, its corners and
/// its focus ring.
///
/// {@category Surfaces}
@immutable
class NothingFace with Diagnosticable {
  /// A surface with the background [fill].
  const NothingFace({
    required this.fill,
    this.line,
    this.lineWidth = 1,
    this.underline,
    this.radius = 16,
    this.corners,
    this.opacity = 1,
    this.focus = 0,
    this.focusGap = 2,
    this.lift = 0,
    this.rim,
    this.shadows,
  });

  /// The background colour.
  final Color fill;

  /// The colour of the outline; null for none.
  final Color? line;

  /// The width of the outline.
  final double lineWidth;

  /// The colour of a line at the bottom, 2 thick; null for none.
  final Color? underline;

  /// The radius of the corners, at most half of the shorter side.
  final double radius;

  /// Corners with different radii, in place of [radius].
  final BorderRadius? corners;

  /// The opacity of the whole surface.
  final double opacity;

  /// How much of the focus ring is shown, from 0 to 1.
  final double focus;

  /// The distance from the box to the focus ring; a negative one is inside.
  final double focusGap;

  /// How large its shadow is, for a surface above the page, such as a menu.
  final double lift;

  /// A border in place of the [line].
  final BorderSide? rim;

  /// The shadows, in place of the one from [lift].
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  NothingFace copyWith({
    Color? fill,
    Color? line,
    double? lineWidth,
    Color? underline,
    double? radius,
    BorderRadius? corners,
    double? opacity,
    double? focus,
    double? focusGap,
    double? lift,
    BorderSide? rim,
    List<BoxShadow>? shadows,
  }) => NothingFace(
    fill: fill ?? this.fill,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    underline: underline ?? this.underline,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    opacity: opacity ?? this.opacity,
    focus: focus ?? this.focus,
    focusGap: focusGap ?? this.focusGap,
    lift: lift ?? this.lift,
    rim: rim ?? this.rim,
    shadows: shadows ?? this.shadows,
  );

  /// The box of this surface in [rect].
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

  // As in a browser, each colour counts for as much as it is seen. With
  // Color.lerp the black in an ink that one sees through would show on the way.
  static Color _between(Color a, Color b, double t) {
    if (a.a == b.a) return Color.lerp(a, b, t)!;
    final seen = lerpDouble(a.a, b.a, t)!;
    if (seen <= 0) return b.withValues(alpha: 0);
    return Color.lerp(a, b, b.a * t / seen)!.withValues(alpha: seen);
  }

  /// Between [a] and [b] at [t].
  static NothingFace lerp(NothingFace a, NothingFace b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return NothingFace(
      fill: _between(a.fill, b.fill, t),
      line: Color.lerp(a.line, b.line, t),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      underline: Color.lerp(a.underline, b.underline, t),
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      opacity: lerpDouble(a.opacity, b.opacity, t)!,
      focus: lerpDouble(a.focus, b.focus, t)!,
      focusGap: b.focusGap,
      lift: lerpDouble(a.lift, b.lift, t)!,
      rim: a.rim == null || b.rim == null
          ? b.rim
          : BorderSide.lerp(a.rim!, b.rim!, t),
      shadows: a.shadows == null || b.shadows == null
          ? b.shadows
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingFace &&
      other.fill == fill &&
      other.line == line &&
      other.lineWidth == lineWidth &&
      other.underline == underline &&
      other.radius == radius &&
      other.corners == corners &&
      other.opacity == opacity &&
      other.focus == focus &&
      other.focusGap == focusGap &&
      other.lift == lift &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    line,
    lineWidth,
    underline,
    radius,
    corners,
    opacity,
    focus,
    focusGap,
    lift,
    rim,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('rim', rim, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(ColorProperty('underline', underline, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<BorderRadius>(
          'corners',
          corners,
          defaultValue: null,
        ),
      );
  }
}
