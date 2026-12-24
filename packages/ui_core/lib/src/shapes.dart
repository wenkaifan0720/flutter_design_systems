/// Shapes a design system can open: one corner style for every corner of a
/// border ([RawCornerStyle], drawn by [RawCornerBorder]), the design system's
/// corner steps ([RawCornerScale]), the stroke and depth it opens
/// ([RawShapeScheme]), the ranges its docs and an editor's sliders show for
/// each ([RawShapeRanges]), and how far a part's shadows reach past it
/// ([rawShadowExtent]).
///
/// Nothing here holds an app's shape to a design system's ranges: every
/// radius, style, stroke and depth given is drawn as given.
///
/// A design system puts a [RawShapeScheme] on its own theme data beside its
/// colours, lerps it in its theme's lerp (so a theme change animates, corners
/// morphing from one style to another without a snap), and draws its parts
/// with borders from it, deriving inner and outer parts with
/// [RawCornerBorder.inset] and [RawCornerBorder.outset] so they stay fitted
/// as a step moves. What a design system does not open stays a constant of
/// its own.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How a corner is cut. One style shapes all four corners of a
/// [RawCornerBorder], whose radii may differ. Every style fills the corner's
/// square, radius by radius, so a radius is the same extent in each.
///
/// {@category Shapes & painting}
enum RawCornerStyle {
  /// A quarter circle (an ellipse for an elliptical radius), as
  /// [RoundedRectangleBorder]'s.
  round,

  /// A smooth corner whose curvature rises from nothing where it leaves the
  /// straight sides, so no join shows, as iOS's continuous corners: fuller
  /// than [round] at the same radius.
  continuous,

  /// A straight chamfer across the corner, as [BeveledRectangleBorder]'s.
  bevel,

  /// A square cut inward: the corner's square taken out.
  notch,

  /// A stair of equal steps across the corner, each riser and tread on a
  /// whole logical pixel from the corner: 2 steps under a radius of 8, 3 up
  /// to 16, 4 above, never a step under a pixel. The count changes in whole
  /// steps as the radius grows.
  step,

  /// A quarter circle scooped inward, centred on the corner.
  concave,
}

// A cubic from $1 to $4, $2 and $3 its control points.
typedef _Cubic = (Offset, Offset, Offset, Offset);

// Each corner's fullness, start and end as the text runs: top start, top
// end, bottom start, bottom end. 1: half the shorter side; 0: its radius;
// between, lerping from one to the other.
typedef _Fullness = (double, double, double, double);

const _Fullness _noneFull = (0.0, 0.0, 0.0, 0.0);
const _Fullness _allFull = (1.0, 1.0, 1.0, 1.0);

_Fullness _lerpFullness(_Fullness a, _Fullness b, double t) => (
  a.$1 + (b.$1 - a.$1) * t,
  a.$2 + (b.$2 - a.$2) * t,
  a.$3 + (b.$3 - a.$3) * t,
  a.$4 + (b.$4 - a.$4) * t,
);

// A corner's radius [r] once its sides move [d] in (out when negative), so
// the new corner runs parallel to the old: a round corner keeps its centre
// (the radius less the inset); a chamfer at 45° keeps its distance (2 − √2
// of the inset off); a notch's or a stair's legs move with the sides (the
// same radius). A scoop's parallel is a circle d larger round the old
// corner, which no scoop round the new corner follows: the new one meets the
// sides where that circle does, √(r² + 2rd) − d from the corner, a little
// under r either way (past an outset of half the radius, where that circle
// leaves the sides, it goes on growing with the outset).
double _concentric(RawCornerStyle style, double r, double d) => switch (style) {
  RawCornerStyle.round || RawCornerStyle.continuous => r - d,
  RawCornerStyle.bevel => r - (2 - math.sqrt2) * d,
  RawCornerStyle.notch || RawCornerStyle.step => r,
  RawCornerStyle.concave => math.sqrt(math.max(r * r + 2 * r * d, 0)) - d,
};

// Every corner style as this many cubics, for a morph between two styles.
const int _morphPieces = 8;

_Cubic _line(Offset a, Offset b) =>
    (a, Offset.lerp(a, b, 1 / 3)!, Offset.lerp(a, b, 2 / 3)!, b);

// A quarter turn of an arc, [at] its point and [tangent] its derivative at
// an angle, as [pieces] cubics.
List<_Cubic> _arc(
  Offset Function(double angle) at,
  Offset Function(double angle) tangent,
  int pieces,
) {
  final step = math.pi / 2 / pieces;
  final k = 4 / 3 * math.tan(step / 4);
  return [
    for (var i = 0; i < pieces; i++)
      (
        at(i * step),
        at(i * step) + tangent(i * step) * k,
        at((i + 1) * step) - tangent((i + 1) * step) * k,
        at((i + 1) * step),
      ),
  ];
}

// The steps a stair takes across a corner [extent] long.
int _steps(double extent) {
  final n = extent < 8 ? 2 : (extent <= 16 ? 3 : 4);
  return math.min(n, math.max(1, extent.floor()));
}

// One corner from (1, 0) to (0, 1) in its unit square, the corner point at
// the origin: s runs along the side the outline arrives on ([ea] long), t
// along the side it leaves on ([eb] long).
List<_Cubic> _corner(RawCornerStyle style, double ea, double eb) {
  switch (style) {
    case RawCornerStyle.round:
      return _arc(
        (a) => Offset(1 - math.sin(a), 1 - math.cos(a)),
        (a) => Offset(-math.cos(a), math.sin(a)),
        2,
      );
    case RawCornerStyle.concave:
      return _arc(
        (a) => Offset(math.cos(a), math.sin(a)),
        (a) => Offset(-math.sin(a), math.cos(a)),
        2,
      );
    case RawCornerStyle.continuous:
      // Each half's handles lie on its side, so the curvature is 0 where it
      // leaves the side; the halves meet on the diagonal, tangent.
      const m = 0.22;
      return const [
        (Offset(1, 0), Offset(0.72, 0), Offset(2 * m, 0), Offset(m, m)),
        (Offset(m, m), Offset(0, 2 * m), Offset(0, 0.72), Offset(0, 1)),
      ];
    case RawCornerStyle.bevel:
      return [_line(const Offset(1, 0), const Offset(0, 1))];
    case RawCornerStyle.notch:
      return [
        _line(const Offset(1, 0), const Offset(1, 1)),
        _line(const Offset(1, 1), const Offset(0, 1)),
      ];
    case RawCornerStyle.step:
      final n = _steps(math.max(ea, eb));
      // Inner positions on whole pixels from the corner; the ends stay on
      // the sides.
      double snap(double f, double extent) => f <= 0 || f >= 1 || extent < 1
          ? f
          : (extent * f).roundToDouble() / extent;
      final points = <Offset>[const Offset(1, 0)];
      for (var k = 1; k <= n; k++) {
        final t = snap(k / n, eb);
        points
          ..add(Offset(snap(1 - (k - 1) / n, ea), t))
          ..add(Offset(snap(1 - k / n, ea), t));
      }
      return [
        for (var i = 0; i < points.length - 1; i++)
          _line(points[i], points[i + 1]),
      ];
  }
}

(_Cubic, _Cubic) _split(_Cubic c) {
  final (p0, p1, p2, p3) = c;
  final a = (p0 + p1) / 2, b = (p1 + p2) / 2, d = (p2 + p3) / 2;
  final ab = (a + b) / 2, bd = (b + d) / 2;
  final mid = (ab + bd) / 2;
  return ((p0, a, ab, mid), (mid, bd, d, p3));
}

// [cubics] as [_morphPieces] cubics drawing the same curve: the longest
// split in half until there are as many.
List<_Cubic> _resample(List<_Cubic> cubics) {
  final out = [...cubics];
  while (out.length < _morphPieces) {
    var at = 0;
    var longest = -1.0;
    for (var i = 0; i < out.length; i++) {
      final chord = (out[i].$4 - out[i].$1).distance;
      if (chord > longest + 1e-9) {
        longest = chord;
        at = i;
      }
    }
    final (a, b) = _split(out[at]);
    out
      ..removeAt(at)
      ..insertAll(at, [a, b]);
  }
  return out;
}

// A corner between styles, [weights] each style's share.
List<_Cubic> _mixed(List<double> weights, double ea, double eb) {
  var sum = List<_Cubic>.filled(_morphPieces, (
    Offset.zero,
    Offset.zero,
    Offset.zero,
    Offset.zero,
  ));
  for (final style in RawCornerStyle.values) {
    final w = weights[style.index];
    if (w == 0) continue;
    final c = _resample(_corner(style, ea, eb));
    sum = [
      for (var i = 0; i < _morphPieces; i++)
        (
          sum[i].$1 + c[i].$1 * w,
          sum[i].$2 + c[i].$2 * w,
          sum[i].$3 + c[i].$3 * w,
          sum[i].$4 + c[i].$4 * w,
        ),
    ];
  }
  return sum;
}

List<double> _oneHot(RawCornerStyle style) => [
  for (final s in RawCornerStyle.values) s == style ? 1.0 : 0.0,
];

List<double> _lerpWeights(List<double> a, List<double> b, double t) => [
  for (var i = 0; i < a.length; i++) a[i] + (b[i] - a[i]) * t,
];

// The style with the largest share.
RawCornerStyle _dominant(List<double> weights) {
  var at = 0;
  for (var i = 1; i < weights.length; i++) {
    if (weights[i] > weights[at]) at = i;
  }
  return RawCornerStyle.values[at];
}

// [weights] when it mixes styles, null when one style has it all.
List<double>? _mixOrNull(List<double> weights) {
  final top = _dominant(weights).index;
  for (var i = 0; i < weights.length; i++) {
    if ((weights[i] - (i == top ? 1 : 0)).abs() > 1e-9) return weights;
  }
  return null;
}

/// Each corner's own [RawCornerStyle] on a [RawCornerBorder]: a chamfer at
/// one corner and a notch at another. Start and end follow the text
/// direction, so the corners mirror in a right-to-left app. A corner left
/// null takes the border's [RawCornerBorder.style].
///
/// ```dart
/// const RawCornerStyles(
///   topStart: RawCornerStyle.bevel,
///   bottomEnd: RawCornerStyle.notch,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerStyles with Diagnosticable {
  /// The corners given; each one left null takes the border's style.
  const RawCornerStyles({
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
  });

  /// The top corner where the text starts: the top left in a left-to-right
  /// app.
  final RawCornerStyle? topStart;

  /// The top corner where the text ends.
  final RawCornerStyle? topEnd;

  /// The bottom corner where the text starts.
  final RawCornerStyle? bottomStart;

  /// The bottom corner where the text ends.
  final RawCornerStyle? bottomEnd;

  // Top start, top end, bottom start, bottom end.
  List<RawCornerStyle?> get _all => [topStart, topEnd, bottomStart, bottomEnd];

  /// Whether no corner is given.
  bool get isEmpty => _all.every((s) => s == null);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCornerStyles &&
          other.topStart == topStart &&
          other.topEnd == topEnd &&
          other.bottomStart == bottomStart &&
          other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);

  @override
  String toStringShort() {
    final given = [
      for (final (name, style) in [
        ('topStart', topStart),
        ('topEnd', topEnd),
        ('bottomStart', bottomStart),
        ('bottomEnd', bottomEnd),
      ])
        if (style != null) '$name: ${style.name}',
    ];
    return '${objectRuntimeType(this, 'RawCornerStyles')}(${given.join(', ')})';
  }

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toStringShort();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<RawCornerStyle>('topStart', topStart, defaultValue: null),
      )
      ..add(EnumProperty<RawCornerStyle>('topEnd', topEnd, defaultValue: null))
      ..add(
        EnumProperty<RawCornerStyle>(
          'bottomStart',
          bottomStart,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCornerStyle>(
          'bottomEnd',
          bottomEnd,
          defaultValue: null,
        ),
      );
  }
}

/// A rectangle's outline whose four corners are cut in one [style], each to
/// its own radius in [borderRadius] (elliptical and directional radii
/// allowed), or round as a stadium ([full]). A corner may take a style of
/// its own ([styles]): a chamfer and a notch on one part. A design system's
/// border for a part whose corners each take their own step comes from
/// [RawCornerScale.borderOf], where a single corner may be full.
///
/// Lerps from and to Flutter's [RoundedRectangleBorder] (as
/// [RawCornerStyle.round]), [RoundedSuperellipseBorder] (as
/// [RawCornerStyle.continuous]), [BeveledRectangleBorder] (as
/// [RawCornerStyle.bevel]) and [StadiumBorder] (round and [full]), and
/// between any two styles, morphing the outline: a `ShapeBorderTween` from a
/// bevel to a round corner moves the corner continuously, where Flutter's
/// own borders of two kinds switch halfway.
///
/// A round corner at rest draws and clips as an [RRect], Flutter's fast
/// path; the other styles, and a corner between styles, draw a path made
/// once per size.
///
/// ```dart
/// const DecoratedBox(
///   decoration: ShapeDecoration(
///     color: Color(0xFFE8E8EE),
///     shape: RawCornerBorder(
///       style: RawCornerStyle.bevel,
///       borderRadius: BorderRadius.all(Radius.circular(12)),
///     ),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerBorder extends OutlinedBorder {
  /// Corners cut in [style] (or each in its own of [styles]) to
  /// [borderRadius]; with [full], to half the shorter side (a stadium), at
  /// most [maxRadius] when given.
  const RawCornerBorder({
    super.side,
    this.style = RawCornerStyle.round,
    this.styles,
    this.borderRadius = BorderRadius.zero,
    bool full = false,
    this.maxRadius,
  }) : _fullness = full ? _allFull : _noneFull,
       _mix = null,
       _cornerMix = null,
       _inset = null,
       _floor = 0,
       assert(maxRadius == null || maxRadius >= 0);

  const RawCornerBorder._raw({
    required super.side,
    required this.style,
    this.styles,
    required this.borderRadius,
    required this._fullness,
    required this.maxRadius,
    required this._mix,
    this._cornerMix,
    required this._inset,
    required this._floor,
  });

  /// How every corner is cut that [styles] leaves to it: while lerping
  /// between two styles, the style with the larger share.
  final RawCornerStyle style;

  /// Each corner's own style, where one is given; null: [style] on all four.
  /// While lerping between two borders whose corners differ, each corner's
  /// style with the larger share.
  final RawCornerStyles? styles;

  /// Each corner's radius: how far along each side the corner reaches.
  final BorderRadiusGeometry borderRadius;

  /// The most a [full] corner's radius reaches (a capsule kept from
  /// ballooning under enlarged text); null, half the shorter side always.
  final double? maxRadius;

  // Each corner's: 1, half the shorter side (all four: a stadium); 0, its
  // [borderRadius]; between, lerping from one to the other.
  final _Fullness _fullness;

  // Each style's share while lerping between styles; null: [style] alone.
  final List<double>? _mix;

  // Each corner's shares (top start, top end, bottom start, bottom end)
  // while lerping between borders whose corners differ; null: each corner's
  // own style, or [_mix].
  final List<List<double>>? _cornerMix;

  // The concentric inset from the border this one was made from (inset).
  final EdgeInsetsGeometry? _inset;

  // The least an inset corner shrinks to.
  final double _floor;

  /// Whether every corner is half the shorter side (a stadium, at most
  /// [maxRadius]).
  bool get full =>
      _fullness.$1 >= 1 &&
      _fullness.$2 >= 1 &&
      _fullness.$3 >= 1 &&
      _fullness.$4 >= 1;

  List<double> get _weights => _mix ?? _oneHot(style);

  // Whether a corner differs from the others in style.
  bool get _perCorner => _cornerMix != null || !(styles?.isEmpty ?? true);

  // Corner [c]'s shares: top start, top end, bottom start, bottom end.
  List<double> _weightsAt(int c) {
    if (_cornerMix case final mix?) return mix[c];
    if (styles?._all[c] case final own?) return _oneHot(own);
    return _weights;
  }

  bool get _roundOnly =>
      _mix == null &&
      _cornerMix == null &&
      style == RawCornerStyle.round &&
      (styles?._all.every((s) => s == null || s == RawCornerStyle.round) ??
          true);

  /// The border of a surface [by] inside this one, its corners concentric with
  /// these: given the rect deflated by [by], its outline runs parallel to this
  /// one's. A round corner's radius is this one's less the inset on each side
  /// (elliptical where the insets differ); a chamfer's keeps its distance; a
  /// notch's and a stair's keep their size; a scoop meets the sides where its
  /// parallel does, a little smaller. A corner of 0 stays 0; any other never
  /// shrinks below [floor] (a design system with no sharp corner gives its
  /// least). A [full] border stays full inside.
  ///
  /// ```dart
  /// const RawCornerBorder(full: true).inset(const EdgeInsets.all(3))
  /// ```
  RawCornerBorder inset(EdgeInsetsGeometry by, {double floor = 0}) {
    assert(floor >= 0);
    return RawCornerBorder._raw(
      side: side,
      style: style,
      styles: styles,
      borderRadius: borderRadius,
      fullness: _fullness,
      maxRadius: maxRadius,
      mix: _mix,
      cornerMix: _cornerMix,
      inset: (_inset ?? EdgeInsets.zero).add(by),
      floor: math.max(_floor, floor),
    );
  }

  /// The ring [by] outside this one, its corners concentric with these:
  /// given the rect inflated by [by] (a focus ring's gap and half its
  /// stroke, for a ring drawn on its centre line). See [inset].
  RawCornerBorder outset(EdgeInsetsGeometry by) => inset(by * -1);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  RawCornerBorder scale(double t) => RawCornerBorder._raw(
    side: side.scale(t),
    style: style,
    styles: styles,
    borderRadius: borderRadius * t,
    fullness: _fullness,
    maxRadius: maxRadius == null ? null : maxRadius! * t,
    mix: _mix,
    cornerMix: _cornerMix,
    inset: _inset == null ? null : _inset * t,
    floor: _floor * t,
  );

  @override
  RawCornerBorder copyWith({
    BorderSide? side,
    RawCornerStyle? style,
    RawCornerStyles? styles,
    BorderRadiusGeometry? borderRadius,
    bool? full,
    double? maxRadius,
  }) => RawCornerBorder._raw(
    side: side ?? this.side,
    style: style ?? this.style,
    styles: styles ?? this.styles,
    borderRadius: borderRadius ?? this.borderRadius,
    fullness: full == null ? _fullness : (full ? _allFull : _noneFull),
    maxRadius: maxRadius ?? this.maxRadius,
    mix: style == null ? _mix : null,
    cornerMix: style == null && styles == null ? _cornerMix : null,
    inset: _inset,
    floor: _floor,
  );

  /// [s] as a corner border, when it is one or one of Flutter's this one
  /// stands in for ([RoundedRectangleBorder], [RoundedSuperellipseBorder],
  /// [BeveledRectangleBorder], [StadiumBorder]); null for any other border.
  /// How a design system insets an app's border concentrically ([inset]) for
  /// an inner pane or a focus ring, and draws any other border as given.
  ///
  /// ```dart
  /// RawCornerBorder.maybeFrom(
  ///   const RoundedRectangleBorder(
  ///     borderRadius: BorderRadius.all(Radius.circular(12)),
  ///   ),
  /// )?.inset(const EdgeInsets.all(3))
  /// ```
  static RawCornerBorder? maybeFrom(ShapeBorder? s) => switch (s) {
    RawCornerBorder() => s,
    RoundedRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
      side: side,
      borderRadius: borderRadius,
    ),
    RoundedSuperellipseBorder(:final side, :final borderRadius) =>
      RawCornerBorder(
        side: side,
        style: RawCornerStyle.continuous,
        borderRadius: borderRadius,
      ),
    BeveledRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
      side: side,
      style: RawCornerStyle.bevel,
      borderRadius: borderRadius,
    ),
    StadiumBorder(:final side) => RawCornerBorder(side: side, full: true),
    _ => null,
  };

  static RawCornerBorder _lerp(RawCornerBorder a, RawCornerBorder b, double t) {
    if (identical(a, b)) return a;
    final weights = _lerpWeights(a._weights, b._weights, t);
    if (a._perCorner || b._perCorner) {
      if (t == 0) return a;
      if (t == 1) return b;
      // Each corner lerps from its style to its style.
      final corners = [
        for (var c = 0; c < 4; c++)
          _lerpWeights(a._weightsAt(c), b._weightsAt(c), t),
      ];
      final settled = corners.every((w) => _mixOrNull(w) == null);
      return RawCornerBorder._raw(
        side: BorderSide.lerp(a.side, b.side, t),
        style: _dominant(weights),
        styles: RawCornerStyles(
          topStart: _dominant(corners[0]),
          topEnd: _dominant(corners[1]),
          bottomStart: _dominant(corners[2]),
          bottomEnd: _dominant(corners[3]),
        ),
        borderRadius: BorderRadiusGeometry.lerp(
          a.borderRadius,
          b.borderRadius,
          t,
        )!,
        fullness: _lerpFullness(a._fullness, b._fullness, t),
        maxRadius: a.maxRadius != null && b.maxRadius != null
            ? lerpDouble(a.maxRadius, b.maxRadius, t)
            : (t < 0.5 ? a.maxRadius : b.maxRadius),
        mix: _mixOrNull(weights),
        cornerMix: settled ? null : corners,
        inset: EdgeInsetsGeometry.lerp(a._inset, b._inset, t),
        floor: lerpDouble(a._floor, b._floor, t)!,
      );
    }
    return RawCornerBorder._raw(
      side: BorderSide.lerp(a.side, b.side, t),
      style: _dominant(weights),
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      )!,
      fullness: _lerpFullness(a._fullness, b._fullness, t),
      maxRadius: a.maxRadius != null && b.maxRadius != null
          ? lerpDouble(a.maxRadius, b.maxRadius, t)
          : (t < 0.5 ? a.maxRadius : b.maxRadius),
      mix: _mixOrNull(weights),
      inset: EdgeInsetsGeometry.lerp(a._inset, b._inset, t),
      floor: lerpDouble(a._floor, b._floor, t)!,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    final from = maybeFrom(a);
    if (from != null) return _lerp(from, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    final to = maybeFrom(b);
    if (to != null) return _lerp(this, to, t);
    return super.lerpTo(b, t);
  }

  // The rect drawn and its four corners' radii (top left, top right, bottom
  // right, bottom left) for [rect], [extra] further in on every side (a
  // stroke's centre line; out when negative), concentric.
  // Also each corner's shares in the same order when the corners differ
  // in style (null: [_weights] on all four).
  (Rect, List<Radius>, List<List<double>>?) _resolve(
    Rect rect,
    TextDirection? textDirection,
    double extra,
  ) {
    final r = borderRadius.resolve(textDirection);
    final pending = _inset?.resolve(textDirection) ?? EdgeInsets.zero;
    final box = rect.deflate(extra);
    // Between styles, each style's concentric radius by its share.
    double moved(List<double> weights, double radius, double inset) {
      var out = 0.0;
      for (final style in RawCornerStyle.values) {
        final w = weights[style.index];
        if (w != 0) out += w * _concentric(style, radius, inset);
      }
      return out;
    }

    double along(List<double> weights, double radius, double inset) {
      if (radius <= 0) return 0;
      final to = moved(weights, radius, inset);
      return math.max(math.max(to, math.min(radius, _floor)), 0);
    }

    final half = math.max(box.shortestSide / 2, 0.0);
    double fullAlong(List<double> weights, double inset) => maxRadius == null
        ? half
        : math.min(half, math.max(moved(weights, maxRadius!, inset), 0.0));
    Radius corner(
      Radius base,
      double dx,
      double dy,
      double fullness,
      List<double> weights,
    ) {
      final own = Radius.elliptical(
        along(weights, base.x, dx),
        along(weights, base.y, dy),
      );
      fullness = fullness.clamp(0.0, 1.0);
      if (fullness == 0) return own;
      return Radius.lerp(
        own,
        Radius.elliptical(fullAlong(weights, dx), fullAlong(weights, dy)),
        fullness,
      )!;
    }

    // Each corner's fullness, top left first round to bottom left.
    final (ts, te, bs, be) = _fullness;
    assert(
      textDirection != null || (ts == te && te == bs && bs == be),
      'A RawCornerBorder whose corners are not all equally full needs a '
      'text direction: start and end are read from it.',
    );
    final rtl = textDirection == TextDirection.rtl;
    final f = rtl ? [te, ts, bs, be] : [ts, te, be, bs];
    // Each corner's shares, top left first round to bottom left.
    List<List<double>>? styled;
    if (_perCorner) {
      final own = [for (var c = 0; c < 4; c++) _weightsAt(c)];
      assert(
        textDirection != null ||
            (listEquals(own[0], own[1]) && listEquals(own[2], own[3])),
        'A RawCornerBorder whose start and end corners differ in style needs '
        'a text direction: start and end are read from it.',
      );
      styled = rtl
          ? [own[1], own[0], own[2], own[3]]
          : [own[0], own[1], own[3], own[2]];
    }
    final w = styled ?? List.filled(4, _weights);
    final left = pending.left + extra, right = pending.right + extra;
    final top = pending.top + extra, bottom = pending.bottom + extra;
    final radii = [
      corner(r.topLeft, left, top, f[0], w[0]),
      corner(r.topRight, right, top, f[1], w[1]),
      corner(r.bottomRight, right, bottom, f[2], w[2]),
      corner(r.bottomLeft, left, bottom, f[3], w[3]),
    ];
    // Corners that would overlap shrink together, as an RRect's do.
    final rrect = RRect.fromRectAndCorners(
      box,
      topLeft: radii[0].clamp(minimum: Radius.zero),
      topRight: radii[1].clamp(minimum: Radius.zero),
      bottomRight: radii[2].clamp(minimum: Radius.zero),
      bottomLeft: radii[3].clamp(minimum: Radius.zero),
    ).scaleRadii();
    return (
      box,
      [rrect.tlRadius, rrect.trRadius, rrect.brRadius, rrect.blRadius],
      styled,
    );
  }

  RRect _rrect(Rect rect, TextDirection? textDirection, double extra) {
    final (box, radii, _) = _resolve(rect, textDirection, extra);
    return RRect.fromRectAndCorners(
      box,
      topLeft: radii[0],
      topRight: radii[1],
      bottomRight: radii[2],
      bottomLeft: radii[3],
    );
  }

  static const List<Offset> _arrive = [
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
    Offset(1, 0),
  ];
  static const List<Offset> _leave = [
    Offset(1, 0),
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
  ];

  Path _build(Rect box, List<Radius> radii, List<List<double>>? styled) {
    final corners = [
      box.topLeft,
      box.topRight,
      box.bottomRight,
      box.bottomLeft,
    ];
    final path = Path();
    for (var i = 0; i < 4; i++) {
      // The top right and bottom left corners arrive along a horizontal side.
      final ea = i.isOdd ? radii[i].x : radii[i].y;
      final eb = i.isOdd ? radii[i].y : radii[i].x;
      Offset at(Offset p) =>
          corners[i] + _arrive[i] * (p.dx * ea) + _leave[i] * (p.dy * eb);
      final start = at(const Offset(1, 0));
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      // The one style the corner is cut in; null, on its way between two.
      final shares = styled?[i] ?? _mix;
      final own = shares == null
          ? style
          : styled != null && _mixOrNull(shares) == null
          ? _dominant(shares)
          : null;
      final cubics = own == null
          ? _mixed(shares!, ea, eb)
          : _corner(own, ea, eb);
      // A straight cut is written as lines. As curves it is the same outline, but the web's engine then draws a picture
      // of it first for every clip and every fill, again in each frame of a scroll.
      final straight =
          own == RawCornerStyle.bevel ||
          own == RawCornerStyle.notch ||
          own == RawCornerStyle.step;
      for (final (_, p1, p2, p3) in cubics) {
        final c = at(p3);
        if (straight) {
          path.lineTo(c.dx, c.dy);
          continue;
        }
        final a = at(p1), b = at(p2);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
      }
    }
    return path..close();
  }

  static final Expando<Map<(Size, TextDirection?, double), Path>> _paths =
      Expando('RawCornerBorder paths');

  // The outline for [rect], [extra] in; made once per size, direction and
  // inset, at the origin, and moved to [rect].
  Path _path(Rect rect, TextDirection? textDirection, double extra) {
    if (_roundOnly) {
      return Path()..addRRect(_rrect(rect, textDirection, extra));
    }
    final cache = _paths[this] ??= {};
    final key = (rect.size, textDirection, extra);
    var path = cache[key];
    if (path == null) {
      if (cache.length >= 8) cache.clear();
      final (box, radii, styled) = _resolve(
        Offset.zero & rect.size,
        textDirection,
        extra,
      );
      path = cache[key] = _build(box, radii, styled);
    }
    return path.shift(rect.topLeft);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection, 0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection, side.strokeInset);

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    if (_roundOnly) {
      canvas.drawRRect(_rrect(rect, textDirection, 0), paint);
    } else {
      canvas.drawPath(_path(rect, textDirection, 0), paint);
    }
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    if (side.width == 0) {
      // A hairline on the edge.
      if (_roundOnly) {
        canvas.drawRRect(_rrect(rect, textDirection, 0), side.toPaint());
      } else {
        canvas.drawPath(_path(rect, textDirection, 0), side.toPaint());
      }
      return;
    }
    if (_roundOnly) {
      canvas.drawDRRect(
        _rrect(rect, textDirection, -side.strokeOutset),
        _rrect(rect, textDirection, side.strokeInset),
        Paint()..color = side.color,
      );
      return;
    }
    // The stroke on its centre line, concentric with the outline.
    canvas.drawPath(
      _path(rect, textDirection, -side.strokeOffset / 2),
      side.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RawCornerBorder &&
        other.side == side &&
        other.style == style &&
        other.styles == styles &&
        other.borderRadius == borderRadius &&
        other._fullness == _fullness &&
        other.maxRadius == maxRadius &&
        listEquals(other._mix, _mix) &&
        _sameCornerMix(other._cornerMix, _cornerMix) &&
        other._inset == _inset &&
        other._floor == _floor;
  }

  @override
  int get hashCode => Object.hash(
    side,
    style,
    styles,
    borderRadius,
    _fullness,
    maxRadius,
    _mix == null ? null : Object.hashAll(_mix),
    _cornerMix == null ? null : Object.hashAll(_cornerMix.expand((w) => w)),
    _inset,
    _floor,
  );

  static bool _sameCornerMix(List<List<double>>? a, List<List<double>>? b) {
    if (a == null || b == null) return a == b;
    for (var c = 0; c < 4; c++) {
      if (!listEquals(a[c], b[c])) return false;
    }
    return true;
  }

  @override
  String toString() {
    final (ts, te, bs, be) = _fullness;
    final fullAt = [
      if (ts >= 1) 'topStart',
      if (te >= 1) 'topEnd',
      if (bs >= 1) 'bottomStart',
      if (be >= 1) 'bottomEnd',
    ];
    final corners = full
        ? 'full'
        : fullAt.isEmpty
        ? '$borderRadius'
        : '$borderRadius, full at ${fullAt.join(', ')}';
    final own = styles == null || styles!.isEmpty
        ? ''
        : ' ${styles!.toStringShort()},';
    return '${objectRuntimeType(this, 'RawCornerBorder')}(${style.name},$own '
        '$corners, $side)';
  }
}

/// [border]'s outline drawn in dashes: its side's colour and width along
/// the line the side would draw, [dashes] long and apart (a dash, a gap, a
/// dash...; an odd count repeats), starting [phase] into the pattern. It
/// fills, clips and lays out as [border] does. Each closed outline starts
/// the pattern afresh; a dash longer than the outline draws it whole.
///
/// Lerps from and to another dashed border, and from and to a plain
/// [OutlinedBorder], whose gaps open from nothing.
///
/// ```dart
/// const DecoratedBox(
///   decoration: ShapeDecoration(
///     shape: RawDashedBorder(
///       border: RoundedRectangleBorder(
///         side: BorderSide(color: Color(0xFF5B6270)),
///         borderRadius: BorderRadius.all(Radius.circular(8)),
///       ),
///       dashes: [6, 3],
///     ),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawDashedBorder extends OutlinedBorder {
  /// [border] drawn in [dashes].
  const RawDashedBorder({
    required this.border,
    this.dashes = const [4, 4],
    this.phase = 0,
  });

  /// The outline dashed, whose side gives the dashes' colour and width.
  final OutlinedBorder border;

  /// Each dash's and gap's length, in turn: `[6, 3]` is a dash of 6 and a gap
  /// of 3. None negative, and not all 0.
  final List<double> dashes;

  /// How far into [dashes] the outline starts.
  final double phase;

  /// [border]'s side.
  @override
  BorderSide get side => border.side;

  @override
  EdgeInsetsGeometry get dimensions => border.dimensions;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      border.getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      border.getInnerPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => border.preferPaintInterior;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => border.paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final side = this.side;
    if (side.style == BorderStyle.none) return;
    assert(
      dashes.isNotEmpty &&
          dashes.every((d) => d >= 0) &&
          dashes.any((d) => d > 0),
      'RawDashedBorder.dashes needs a length above 0 and none below.',
    );
    // The stroke's centre line: concentric with the outline where the
    // border is one of the corner borders, else the outline moved out or in.
    final corner = border is RoundedSuperellipseBorder
        ? null
        : RawCornerBorder.maybeFrom(border);
    final line = side.width == 0
        ? border.getOuterPath(rect, textDirection: textDirection)
        : corner != null
        ? corner._path(rect, textDirection, -side.strokeOffset / 2)
        : border.getOuterPath(
            rect.inflate(side.strokeOffset / 2),
            textDirection: textDirection,
          );
    canvas.drawPath(_dashed(line, dashes, phase), side.toPaint());
  }

  @override
  RawDashedBorder copyWith({
    BorderSide? side,
    OutlinedBorder? border,
    List<double>? dashes,
    double? phase,
  }) => RawDashedBorder(
    border: (border ?? this.border).copyWith(side: side),
    dashes: dashes ?? this.dashes,
    phase: phase ?? this.phase,
  );

  @override
  ShapeBorder scale(double t) {
    final scaled = border.scale(t);
    if (scaled is! OutlinedBorder) return scaled;
    return RawDashedBorder(
      border: scaled,
      dashes: [for (final d in dashes) d * t],
      phase: phase * t,
    );
  }

  static RawDashedBorder _lerp(RawDashedBorder a, RawDashedBorder b, double t) {
    final from = _even(a.dashes), to = _even(b.dashes);
    return RawDashedBorder(
      border: OutlinedBorder.lerp(a.border, b.border, t)!,
      dashes: from.length == to.length
          ? [
              for (var i = 0; i < from.length; i++)
                from[i] + (to[i] - from[i]) * t,
            ]
          : (t < .5 ? a.dashes : b.dashes),
      phase: a.phase + (b.phase - a.phase) * t,
    );
  }

  // [border] as these dashes with no gaps.
  RawDashedBorder _solid(OutlinedBorder border) => RawDashedBorder(
    border: border,
    dashes: [for (final (i, d) in _even(dashes).indexed) i.isEven ? d : 0],
    phase: phase,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => switch (a) {
    final RawDashedBorder a => _lerp(a, this, t),
    final OutlinedBorder a => _lerp(_solid(a), this, t),
    _ => super.lerpFrom(a, t),
  };

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => switch (b) {
    final RawDashedBorder b => _lerp(this, b, t),
    final OutlinedBorder b => _lerp(this, _solid(b), t),
    _ => super.lerpTo(b, t),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawDashedBorder &&
          other.border == border &&
          listEquals(other.dashes, dashes) &&
          other.phase == phase;

  @override
  int get hashCode => Object.hash(border, Object.hashAll(dashes), phase);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'RawDashedBorder')}($border, $dashes'
      '${phase == 0 ? '' : ', phase: $phase'})';
}

// [dashes] with an even count: an odd one repeats, as SVG's dash arrays do.
List<double> _even(List<double> dashes) =>
    dashes.length.isOdd ? [...dashes, ...dashes] : dashes;

// [source] cut into [dashes], [phase] into the pattern at each contour's
// start.
Path _dashed(Path source, List<double> dashes, double phase) {
  final pattern = _even(dashes);
  final total = pattern.fold(0.0, (a, b) => a + b);
  if (pattern.isEmpty || total <= 0) return source;
  final out = Path();
  for (final metric in source.computeMetrics()) {
    var into = phase % total;
    var i = 0;
    while (into >= pattern[i]) {
      into -= pattern[i];
      i = (i + 1) % pattern.length;
    }
    var left = pattern[i] - into;
    var at = 0.0;
    while (at < metric.length) {
      final run = math.min(left, metric.length - at);
      if (i.isEven && run > 0) {
        out.addPath(metric.extractPath(at, at + run), Offset.zero);
      }
      at += run;
      i = (i + 1) % pattern.length;
      left = pattern[i];
    }
  }
  return out;
}

/// A step of a [RawCornerScale]: Material 3's corner tokens.
///
/// {@category Shapes & painting}
enum RawCorner {
  /// Square: a radius of 0.
  none,

  /// The least rounding (4 in Material 3).
  extraSmall,

  /// 8 in Material 3.
  small,

  /// 12 in Material 3.
  medium,

  /// 16 in Material 3.
  large,

  /// The most rounding short of full (28 in Material 3).
  extraLarge,

  /// Half the shorter side: a stadium, or a circle when square.
  full,
}

/// Which step ([RawCorner]) each corner of a part takes: an app's per-part
/// override of the part's own corners, as a part's style carries it. Start
/// and end follow the text direction, so the corners mirror in a
/// right-to-left app. A corner left null keeps the part's own ([over]).
///
/// A design system draws every corner given, in its own corner scale
/// ([RawCornerScale.borderOf]), so an overridden corner follows the theme as
/// the part's own corners do. A design system that keeps its corners
/// symmetric says so in its docs and presets ([RawCorners.vertical],
/// [RawCorners.horizontal]); it never ignores a corner an app gives.
///
/// ```dart
/// const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none)
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCorners with Diagnosticable {
  /// The corners given; each one left null keeps the part's own.
  const RawCorners({
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
  });

  /// [step] on every corner.
  const RawCorners.all(RawCorner step)
    : topStart = step,
      topEnd = step,
      bottomStart = step,
      bottomEnd = step;

  /// The corners given, every other one square ([RawCorner.none]), as
  /// [BorderRadius.only] makes the others 0.
  ///
  /// ```dart
  /// const RawCorners.only(topStart: RawCorner.large)
  /// ```
  const RawCorners.only({
    RawCorner this.topStart = RawCorner.none,
    RawCorner this.topEnd = RawCorner.none,
    RawCorner this.bottomStart = RawCorner.none,
    RawCorner this.bottomEnd = RawCorner.none,
  });

  /// [top] on both top corners, [bottom] on both bottom ones: a sheet's
  /// rounded top and square foot, mirrored top to bottom. A side left null
  /// keeps the part's own.
  ///
  /// ```dart
  /// const RawCorners.vertical(
  ///   top: RawCorner.extraLarge,
  ///   bottom: RawCorner.none,
  /// )
  /// ```
  const RawCorners.vertical({RawCorner? top, RawCorner? bottom})
    : topStart = top,
      topEnd = top,
      bottomStart = bottom,
      bottomEnd = bottom;

  /// [start] on both corners where the text starts, [end] on both where it
  /// ends: the outer ends of a segmented row, mirrored in a right-to-left
  /// app. A side left null keeps the part's own.
  ///
  /// ```dart
  /// const RawCorners.horizontal(start: RawCorner.full, end: RawCorner.none)
  /// ```
  const RawCorners.horizontal({RawCorner? start, RawCorner? end})
    : topStart = start,
      bottomStart = start,
      topEnd = end,
      bottomEnd = end;

  /// The top corner where the text starts: the top left in a left-to-right
  /// app.
  final RawCorner? topStart;

  /// The top corner where the text ends.
  final RawCorner? topEnd;

  /// The bottom corner where the text starts.
  final RawCorner? bottomStart;

  /// The bottom corner where the text ends.
  final RawCorner? bottomEnd;

  List<RawCorner?> get _all => [topStart, topEnd, bottomStart, bottomEnd];

  /// Whether no corner is given.
  bool get isEmpty =>
      topStart == null &&
      topEnd == null &&
      bottomStart == null &&
      bottomEnd == null;

  /// Whether every corner given takes the same step (none given: true).
  bool get isUniform => _all.nonNulls.toSet().length <= 1;

  /// This over [base]: each corner this gives, else [base]'s.
  RawCorners over(RawCorners base) => RawCorners(
    topStart: topStart ?? base.topStart,
    topEnd: topEnd ?? base.topEnd,
    bottomStart: bottomStart ?? base.bottomStart,
    bottomEnd: bottomEnd ?? base.bottomEnd,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCorners &&
          other.topStart == topStart &&
          other.topEnd == topEnd &&
          other.bottomStart == bottomStart &&
          other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);

  @override
  String toStringShort() {
    final given = [
      for (final (name, step) in [
        ('topStart', topStart),
        ('topEnd', topEnd),
        ('bottomStart', bottomStart),
        ('bottomEnd', bottomEnd),
      ])
        if (step != null) '$name: ${step.name}',
    ];
    return '${objectRuntimeType(this, 'RawCorners')}(${given.join(', ')})';
  }

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toStringShort();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawCorner>('topStart', topStart, defaultValue: null))
      ..add(EnumProperty<RawCorner>('topEnd', topEnd, defaultValue: null))
      ..add(
        EnumProperty<RawCorner>('bottomStart', bottomStart, defaultValue: null),
      )
      ..add(
        EnumProperty<RawCorner>('bottomEnd', bottomEnd, defaultValue: null),
      );
  }
}

/// A design system's corner steps, Material 3's tokens ([RawCorner]) in one
/// corner [style], each a radius the design system sets; Material 3's
/// numbers by default. A design system derives its other radii from these
/// steps (an inner pane with [RawCornerBorder.inset]), so they follow when an
/// app moves a step.
///
/// ```dart
/// const RawCornerScale(small: 6, medium: 10, large: 20).border(
///   RawCorner.medium,
///   side: const BorderSide(color: Color(0xFF8A8F99)),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerScale with Diagnosticable {
  /// Steps in [style].
  const RawCornerScale({
    this.style = RawCornerStyle.round,
    this.extraSmall = 4,
    this.small = 8,
    this.medium = 12,
    this.large = 16,
    this.extraLarge = 28,
    this.fullMaxRadius,
  }) : _mix = null,
       assert(extraSmall >= 0 && extraSmall < double.infinity),
       assert(small >= 0 && small < double.infinity),
       assert(medium >= 0 && medium < double.infinity),
       assert(large >= 0 && large < double.infinity),
       assert(extraLarge >= 0 && extraLarge < double.infinity),
       assert(fullMaxRadius == null || fullMaxRadius >= 0);

  const RawCornerScale._raw({
    required this.style,
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
    required this.fullMaxRadius,
    required this._mix,
  });

  /// How every corner is cut: while lerping between two styles, the style
  /// with the larger share (the borders morph between them).
  final RawCornerStyle style;

  /// [RawCorner.extraSmall]'s radius.
  final double extraSmall;

  /// [RawCorner.small]'s radius.
  final double small;

  /// [RawCorner.medium]'s radius.
  final double medium;

  /// [RawCorner.large]'s radius.
  final double large;

  /// [RawCorner.extraLarge]'s radius.
  final double extraLarge;

  /// The most a [RawCorner.full] corner reaches ([RawCornerBorder.maxRadius]);
  /// null, half the shorter side always.
  final double? fullMaxRadius;

  final List<double>? _mix;

  /// [step]'s radius: 0 for [RawCorner.none], infinity for [RawCorner.full]
  /// (half the shorter side, resolved against the size).
  double radius(RawCorner step) => switch (step) {
    RawCorner.none => 0,
    RawCorner.extraSmall => extraSmall,
    RawCorner.small => small,
    RawCorner.medium => medium,
    RawCorner.large => large,
    RawCorner.extraLarge => extraLarge,
    RawCorner.full => double.infinity,
  };

  /// A border at [step], its corners in this scale's style, [side] its
  /// stroke.
  RawCornerBorder border(RawCorner step, {BorderSide side = BorderSide.none}) {
    final full = step == RawCorner.full;
    return RawCornerBorder._raw(
      side: side,
      style: style,
      borderRadius: full || step == RawCorner.none
          ? BorderRadius.zero
          : BorderRadius.all(Radius.circular(radius(step))),
      fullness: full ? _allFull : _noneFull,
      maxRadius: full ? fullMaxRadius : null,
      mix: _mix,
      inset: null,
      floor: 0,
    );
  }

  /// A border whose corners each take their own step of [corners] (a corner
  /// left null is square), in this scale's style, [side] its stroke. Start
  /// and end follow the text direction, so the corners mirror in a
  /// right-to-left app. A [RawCorner.full] corner reaches half the shorter
  /// side (at most [fullMaxRadius]), and corners that would overlap shrink
  /// together. Where every corner takes one step, the same border as
  /// [border].
  ///
  /// ```dart
  /// const RawCornerScale(style: RawCornerStyle.bevel).borderOf(
  ///   const RawCorners.all(RawCorner.medium).over(
  ///     const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  ///   ),
  /// )
  /// ```
  RawCornerBorder borderOf(
    RawCorners corners, {
    BorderSide side = BorderSide.none,
  }) {
    final ts = corners.topStart ?? RawCorner.none;
    final te = corners.topEnd ?? RawCorner.none;
    final bs = corners.bottomStart ?? RawCorner.none;
    final be = corners.bottomEnd ?? RawCorner.none;
    if (ts == te && te == bs && bs == be) return border(ts, side: side);
    Radius at(RawCorner step) =>
        step == RawCorner.none || step == RawCorner.full
        ? Radius.zero
        : Radius.circular(radius(step));
    double fullAt(RawCorner step) => step == RawCorner.full ? 1 : 0;
    final anyFull = [ts, te, bs, be].contains(RawCorner.full);
    return RawCornerBorder._raw(
      side: side,
      style: style,
      borderRadius: BorderRadiusDirectional.only(
        topStart: at(ts),
        topEnd: at(te),
        bottomStart: at(bs),
        bottomEnd: at(be),
      ),
      fullness: (fullAt(ts), fullAt(te), fullAt(bs), fullAt(be)),
      maxRadius: anyFull ? fullMaxRadius : null,
      mix: _mix,
      inset: null,
      floor: 0,
    );
  }

  /// Every step times [factor], [fullMaxRadius] too: an app's "rounder" or
  /// "squarer" in one value, drawn as given.
  RawCornerScale scaled(double factor) {
    assert(factor >= 0 && factor < double.infinity);
    return RawCornerScale._raw(
      style: style,
      extraSmall: extraSmall * factor,
      small: small * factor,
      medium: medium * factor,
      large: large * factor,
      extraLarge: extraLarge * factor,
      fullMaxRadius: fullMaxRadius == null ? null : fullMaxRadius! * factor,
      mix: _mix,
    );
  }

  /// A copy with the given values.
  RawCornerScale copyWith({
    RawCornerStyle? style,
    double? extraSmall,
    double? small,
    double? medium,
    double? large,
    double? extraLarge,
    double? fullMaxRadius,
  }) => RawCornerScale._raw(
    style: style ?? this.style,
    extraSmall: extraSmall ?? this.extraSmall,
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    extraLarge: extraLarge ?? this.extraLarge,
    fullMaxRadius: fullMaxRadius ?? this.fullMaxRadius,
    mix: style == null ? _mix : null,
  );

  /// Between [a] and [b]: every step lerped, and the corners between their
  /// styles, so a border from the result morphs from one style to the other.
  static RawCornerScale lerp(RawCornerScale a, RawCornerScale b, double t) {
    if (identical(a, b)) return a;
    final weights = _lerpWeights(
      a._mix ?? _oneHot(a.style),
      b._mix ?? _oneHot(b.style),
      t,
    );
    return RawCornerScale._raw(
      style: _dominant(weights),
      extraSmall: lerpDouble(a.extraSmall, b.extraSmall, t)!,
      small: lerpDouble(a.small, b.small, t)!,
      medium: lerpDouble(a.medium, b.medium, t)!,
      large: lerpDouble(a.large, b.large, t)!,
      extraLarge: lerpDouble(a.extraLarge, b.extraLarge, t)!,
      fullMaxRadius: a.fullMaxRadius != null && b.fullMaxRadius != null
          ? lerpDouble(a.fullMaxRadius, b.fullMaxRadius, t)
          : (t < 0.5 ? a.fullMaxRadius : b.fullMaxRadius),
      mix: _mixOrNull(weights),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCornerScale &&
          other.style == style &&
          other.extraSmall == extraSmall &&
          other.small == small &&
          other.medium == medium &&
          other.large == large &&
          other.extraLarge == extraLarge &&
          other.fullMaxRadius == fullMaxRadius &&
          listEquals(other._mix, _mix);

  @override
  int get hashCode => Object.hash(
    style,
    extraSmall,
    small,
    medium,
    large,
    extraLarge,
    fullMaxRadius,
    _mix == null ? null : Object.hashAll(_mix),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawCornerStyle>('style', style))
      ..add(DoubleProperty('extraSmall', extraSmall))
      ..add(DoubleProperty('small', small))
      ..add(DoubleProperty('medium', medium))
      ..add(DoubleProperty('large', large))
      ..add(DoubleProperty('extraLarge', extraLarge))
      ..add(DoubleProperty('fullMaxRadius', fullMaxRadius, defaultValue: null));
  }
}

/// The shape constants a design system opens, the shape counterpart of a
/// colour scheme: its [corners], the [stroke] its lines derive from, and the
/// [depth] of its relief, offset or shadow. A design system puts one on its
/// theme data and lerps it in its theme's lerp. Null is "not opened": the
/// design system draws its own constant, never a 0.
///
/// ```dart
/// RawShapeScheme.lerp(
///   const RawShapeScheme(stroke: 2),
///   const RawShapeScheme(
///     corners: RawCornerScale(style: RawCornerStyle.bevel),
///     stroke: 3,
///   ),
///   0.5,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawShapeScheme with Diagnosticable {
  /// A scheme of [corners], [stroke] and [depth].
  const RawShapeScheme({
    this.corners = const RawCornerScale(),
    this.stroke,
    this.depth,
  }) : assert(stroke == null || (stroke >= 0 && stroke < double.infinity)),
       assert(depth == null || (depth >= 0 && depth < double.infinity));

  const RawShapeScheme._raw(this.corners, this.stroke, this.depth);

  /// The design system's corner steps, one radius for each [RawCorner].
  final RawCornerScale corners;

  /// The weight, in logical pixels, the design system's lines derive from (a
  /// hairline stays a hairline); null when the design system opens none.
  final double? stroke;

  /// The design system's relief, offset or shadow as a multiple of its
  /// design (1); null when the design system opens none. Colour and opacity
  /// stay the design system's.
  final double? depth;

  /// A copy with the given values.
  RawShapeScheme copyWith({
    RawCornerScale? corners,
    double? stroke,
    double? depth,
  }) => RawShapeScheme(
    corners: corners ?? this.corners,
    stroke: stroke ?? this.stroke,
    depth: depth ?? this.depth,
  );

  /// Between [a] and [b]. A value opened on one side only switches halfway.
  static RawShapeScheme lerp(RawShapeScheme a, RawShapeScheme b, double t) {
    if (identical(a, b)) return a;
    double? open(double? x, double? y) =>
        x != null && y != null ? lerpDouble(x, y, t) : (t < 0.5 ? x : y);
    return RawShapeScheme._raw(
      RawCornerScale.lerp(a.corners, b.corners, t),
      open(a.stroke, b.stroke),
      open(a.depth, b.depth),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawShapeScheme &&
          other.corners == corners &&
          other.stroke == stroke &&
          other.depth == depth;

  @override
  int get hashCode => Object.hash(corners, stroke, depth);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawCornerScale>('corners', corners))
      ..add(DoubleProperty('stroke', stroke, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null));
  }
}

/// A range of one of a design system's shape constants: [min] to [max], one
/// value when [isFixed]. A design system's docs and an editor's slider read it
/// ([RawShapeRanges]); nothing holds an app's value to it.
///
/// ```dart
/// const RawBand(10, 20).clamp(40)
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawBand {
  /// From [min] to [max].
  const RawBand(this.min, this.max) : assert(min >= 0), assert(min <= max);

  /// [value] alone: a constant the design system keeps.
  const RawBand.fixed(double value) : this(value, value);

  /// Any length.
  static const RawBand any = RawBand(0, double.infinity);

  /// The range's lower end.
  final double min;

  /// The range's upper end (`double.infinity` in [any]).
  final double max;

  /// Whether the band holds one value.
  bool get isFixed => min == max;

  /// Whether [value] is in the band.
  bool contains(double value) => value >= min && value <= max;

  /// [value] moved to the nearer end when outside: a slider's own bounds.
  double clamp(double value) => value.clamp(min, max).toDouble();

  @override
  bool operator ==(Object other) =>
      other is RawBand && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => isFixed
      ? 'RawBand.fixed(${_number(min)})'
      : 'RawBand(${_number(min)}, ${_number(max)})';
}

String _number(double v) =>
    v.isFinite && v == v.roundToDouble() ? '${v.round()}' : '$v';

// Corner styles that stand in for each other, nearest first.
const List<List<RawCornerStyle>> _kin = [
  [RawCornerStyle.round, RawCornerStyle.continuous],
  [RawCornerStyle.bevel, RawCornerStyle.notch, RawCornerStyle.step],
  [RawCornerStyle.concave],
];

/// The ranges a design system keeps its [RawShapeScheme] in: the corner
/// [styles] its own presets use (the first its default), a band per corner
/// step, and bands for the stroke and depth it opens. One const per design
/// system, the code twin of the table in its theme's docs, for those docs, an
/// editor's sliders ([RawBand.min], [RawBand.max]) and a design system's
/// tests of its own presets ([describe]).
///
/// Nothing applies them: a design system draws every scheme it is given as
/// given, a radius past a band's end, a style outside [styles] and a stroke
/// or depth the design system has no band for included. [fit] moves a scheme
/// into the ranges for an editor's "reset to the design system's ranges"; a
/// design system never calls it on an app's value.
///
/// ```dart
/// const RawShapeRanges(
///   medium: RawBand(10, 20),
///   stroke: RawBand(1, 3),
/// ).describe(
///   const RawShapeScheme(corners: RawCornerScale(medium: 40), stroke: 2),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawShapeRanges with Diagnosticable {
  /// Ranges for a design system's [RawShapeScheme]; a band left out allows
  /// any value.
  const RawShapeRanges({
    this.styles = const {RawCornerStyle.round},
    this.extraSmall = RawBand.any,
    this.small = RawBand.any,
    this.medium = RawBand.any,
    this.large = RawBand.any,
    this.extraLarge = RawBand.any,
    this.fullMaxRadius,
    this.stroke,
    this.depth,
  });

  /// The corner styles the design system uses, its default first.
  final Set<RawCornerStyle> styles;

  /// [RawCornerScale.extraSmall]'s range.
  final RawBand extraSmall;

  /// [RawCornerScale.small]'s range.
  final RawBand small;

  /// [RawCornerScale.medium]'s range.
  final RawBand medium;

  /// [RawCornerScale.large]'s range.
  final RawBand large;

  /// [RawCornerScale.extraLarge]'s range.
  final RawBand extraLarge;

  /// [RawCornerScale.fullMaxRadius]'s range, when the scheme gives one; null:
  /// no range.
  final RawBand? fullMaxRadius;

  /// [RawShapeScheme.stroke]'s range; null: the design system has no stroke
  /// of its own to open (one given is still drawn).
  final RawBand? stroke;

  /// [RawShapeScheme.depth]'s range; null: the design system has no depth of
  /// its own to open (one given is still drawn).
  final RawBand? depth;

  /// Whether every value of [scheme] lies in these ranges: [describe] finds
  /// nothing.
  bool contains(RawShapeScheme scheme) => _outside(scheme).isEmpty;

  /// What of [scheme] lies outside these ranges, one line each ("medium 40,
  /// past the range's most, 20"), for a design system's tests of its presets
  /// and an editor's hint. Empty when [contains]. The text is not API: a
  /// minor version may reword it; test [contains] or the count instead.
  List<String> describe(RawShapeScheme scheme) => _outside(scheme);

  /// [scheme] moved into these ranges: each value to its range's nearer end,
  /// the style to the nearest of [styles] (its kin first: round and
  /// continuous; bevel, notch and step), a stroke or depth with no range kept
  /// as given. For an editor's reset; a design system draws an app's scheme
  /// as given and never fits it.
  RawShapeScheme fit(RawShapeScheme scheme) {
    final c = scheme.corners;
    return RawShapeScheme(
      corners: RawCornerScale(
        style: _nearestStyle(c.style),
        extraSmall: extraSmall.clamp(math.max(c.extraSmall, 0)),
        small: small.clamp(math.max(c.small, 0)),
        medium: medium.clamp(math.max(c.medium, 0)),
        large: large.clamp(math.max(c.large, 0)),
        extraLarge: extraLarge.clamp(math.max(c.extraLarge, 0)),
        fullMaxRadius: c.fullMaxRadius == null || fullMaxRadius == null
            ? c.fullMaxRadius
            : fullMaxRadius!.clamp(c.fullMaxRadius!),
      ),
      stroke: stroke == null || scheme.stroke == null
          ? scheme.stroke
          : stroke!.clamp(math.max(scheme.stroke!, 0)),
      depth: depth == null || scheme.depth == null
          ? scheme.depth
          : depth!.clamp(math.max(scheme.depth!, 0)),
    );
  }

  // The allowed style nearest [style]: itself when allowed, else the first
  // allowed of its kin, else the default.
  RawCornerStyle _nearestStyle(RawCornerStyle style) {
    assert(styles.isNotEmpty, 'a look uses at least one corner style');
    if (styles.contains(style)) return style;
    for (final kin in _kin) {
      if (!kin.contains(style)) continue;
      for (final s in kin) {
        if (styles.contains(s)) return s;
      }
    }
    return styles.first;
  }

  List<String> _outside(RawShapeScheme scheme) {
    final c = scheme.corners;
    final out = <String>[];
    void band(String name, double value, RawBand range) {
      if (range.contains(value)) return;
      final end = value > range.max ? 'most' : 'least';
      out.add(
        '$name ${_number(value)}, past the range\'s $end, '
        '${_number(value > range.max ? range.max : range.min)}',
      );
    }

    if (!styles.contains(c.style)) {
      out.add(
        'style ${c.style.name}, not one of '
        '${styles.map((s) => s.name).join(', ')}',
      );
    }
    band('extraSmall', c.extraSmall, extraSmall);
    band('small', c.small, small);
    band('medium', c.medium, medium);
    band('large', c.large, large);
    band('extraLarge', c.extraLarge, extraLarge);
    if (c.fullMaxRadius != null && fullMaxRadius != null) {
      band('fullMaxRadius', c.fullMaxRadius!, fullMaxRadius!);
    }
    for (final (name, value, range) in [
      ('stroke', scheme.stroke, stroke),
      ('depth', scheme.depth, depth),
    ]) {
      if (value == null) continue;
      if (range == null) {
        out.add('$name ${_number(value)}, a look with no $name range');
      } else {
        band(name, value, range);
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawShapeRanges &&
          setEquals(other.styles, styles) &&
          other.extraSmall == extraSmall &&
          other.small == small &&
          other.medium == medium &&
          other.large == large &&
          other.extraLarge == extraLarge &&
          other.fullMaxRadius == fullMaxRadius &&
          other.stroke == stroke &&
          other.depth == depth;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(styles),
    extraSmall,
    small,
    medium,
    large,
    extraLarge,
    fullMaxRadius,
    stroke,
    depth,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawCornerStyle>('styles', styles))
      ..add(DiagnosticsProperty<RawBand>('extraSmall', extraSmall))
      ..add(DiagnosticsProperty<RawBand>('small', small))
      ..add(DiagnosticsProperty<RawBand>('medium', medium))
      ..add(DiagnosticsProperty<RawBand>('large', large))
      ..add(DiagnosticsProperty<RawBand>('extraLarge', extraLarge))
      ..add(
        DiagnosticsProperty<RawBand>(
          'fullMaxRadius',
          fullMaxRadius,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<RawBand>('stroke', stroke, defaultValue: null))
      ..add(DiagnosticsProperty<RawBand>('depth', depth, defaultValue: null));
  }
}

/// How far [shadows] reach past the box they are drawn round, side by side:
/// each shadow's spread and twice its blur radius, moved by its offset (the
/// reach `DesignShadowClipCheck` reads), the most of every shadow on each
/// side, never under 0. An inner shadow ([BlurStyle.inner]) reaches nothing
/// outside. A design system sizes the room it keeps round a part, and its
/// clips, from the shadows it draws (an app's own included), never from
/// constants.
///
/// ```dart
/// rawShadowExtent(const [
///   BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 8),
/// ])
/// ```
///
/// {@category Shapes & painting}
EdgeInsets rawShadowExtent(List<BoxShadow> shadows) {
  var left = 0.0, top = 0.0, right = 0.0, bottom = 0.0;
  for (final s in shadows) {
    if (s.blurStyle == BlurStyle.inner) continue;
    final reach = s.spreadRadius + s.blurRadius * 2;
    left = math.max(left, reach - s.offset.dx);
    right = math.max(right, reach + s.offset.dx);
    top = math.max(top, reach - s.offset.dy);
    bottom = math.max(bottom, reach + s.offset.dy);
  }
  return EdgeInsets.fromLTRB(left, top, right, bottom);
}
