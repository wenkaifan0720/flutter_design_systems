import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Boxes whose corners ease into their sides, drawn so that a browser's graphics chip can fill them.
///
/// On the web Flutter draws with Skia. There the chip fills an outline only if it turns the same way all along. Flutter's own outline of such a
/// box takes a step back where two of its curves meet, far too small to see. So Skia paints it on the processor and sends the picture over: for
/// each card, in every frame, and once more for each glass that sees it. On an iPhone that takes one or two milliseconds a card.
///
/// The outline here is the same to a tenth of a point and turns one way all along. On other platforms Flutter's own is used, as Impeller
/// has a way of its own to fill it.
abstract final class Squircle {
  /// Whether the outline is made here. A test may say so.
  static var own = kIsWeb;

  /// Whether what lies in such a box is cut by round corners of the same radius. Skia cuts to a round box in the shader, and leaves out the cut
  /// for all that lies well inside; to any other outline it paints a picture on the processor for each word and line in the box, in every frame.
  /// What is cut comes past the box's own corner by a sixtieth of the radius at most, less than half a point on a card.
  static var round = kIsWeb;

  /// The outline of [box].
  static ui.Path path(ui.RSuperellipse box) =>
      _bends(box) ? outline(box) : (ui.Path()..addRSuperellipse(box));

  // One turned inside out, as the middle of a line thicker than its box is, has no corners to bend: Flutter's own draws it.
  static bool _bends(ui.RSuperellipse box) => own && !box.isEmpty;

  /// Cuts [canvas] to [box].
  static void cut(ui.Canvas canvas, ui.RSuperellipse box) {
    if (!round) return canvas.clipRSuperellipse(box);
    for (final part in parts(rounded(box))) {
      part.isRect
          ? canvas.clipRect(part.outerRect, doAntiAlias: false)
          : canvas.clipRRect(part);
    }
  }

  // Less than anyone sees, and more than the last digits of a place on the screen.
  static const _least = 1 / 256;

  /// What a canvas or a layer is cut to for [box], whose corners are as wide as high.
  ///
  /// In a browser they are a hair less wide at the left than at the right, and a hair less high at the foot than at the head. Skia reads the
  /// radii anew from where the corners end on the screen. It has one shader for four that are the same to the last digit and another for
  /// others, so a box that moves would need now the one and now the other, and each is compiled when it is first drawn with. This way it is
  /// the same one wherever the box lies.
  static ui.RRect edge(ui.RRect box) {
    if (!round || box.isRect) return box;
    ui.Radius less(ui.Radius r, double x, double y) =>
        math.min(r.x, r.y) <= _least
        ? ui.Radius.zero
        : ui.Radius.elliptical(r.x - x, r.y - y);
    return ui.RRect.fromLTRBAndCorners(
      box.left,
      box.top,
      box.right,
      box.bottom,
      topLeft: less(box.tlRadius, _least, 0),
      topRight: less(box.trRadius, 0, 0),
      bottomLeft: less(box.blRadius, _least, _least),
      bottomRight: less(box.brRadius, 0, _least),
    );
  }

  /// The boxes that have [box] in common, each of which Skia cuts to in the shader (see [edge]). A square one is cut hard, without smooth edges.
  ///
  /// That is [box] itself, but for one that is rounder at one side than at the other, as a sheet on a phone is. For that Skia has no shader. It
  /// is cut in two steps instead, to one box for each side, which goes on past the other side.
  static List<ui.RRect> parts(ui.RRect of) {
    // Corners too large for the box shrink by its own sides. Those of the boxes made here are longer.
    final box = of.scaleRadii();
    // One without a width or a height is as square as one without either.
    ui.Radius own(ui.Radius r) => math.min(r.x, r.y) > 0 ? r : ui.Radius.zero;
    final a = own(box.tlRadius),
        b = own(box.trRadius),
        c = own(box.blRadius),
        d = own(box.brRadius);
    ui.RRect past(
      ui.Radius r,
      double left,
      double top,
      double right,
      double foot,
    ) => edge(
      ui.RRect.fromLTRBR(
        box.left - left,
        box.top - top,
        box.right + right,
        box.bottom + foot,
        r,
      ),
    );
    // Of two boxes with the same sides Skia would make the one again that they come from, so one is a hair larger.
    if (a == b && c == d && a != c) {
      return [
        if (a.x > 0) past(a, 0, 0, 0, 2 * a.y),
        if (c.x > 0) past(c, _least, 2 * c.y, _least, 0),
        if (a.x == 0) past(a, 1, 0, 1, 1),
        if (c.x == 0) past(c, 1, 1, 1, 0),
      ];
    }
    if (a == c && b == d && a != b) {
      return [
        if (a.x > 0) past(a, 0, 0, 2 * a.x, 0),
        if (b.x > 0) past(b, 2 * b.x, _least, 0, _least),
        if (a.x == 0) past(a, 0, 1, 1, 1),
        if (b.x == 0) past(b, 1, 1, 0, 1),
      ];
    }
    return [edge(box)];
  }

  /// [box] with round corners.
  static ui.RRect rounded(ui.RSuperellipse box) => ui.RRect.fromLTRBAndCorners(
    box.left,
    box.top,
    box.right,
    box.bottom,
    topLeft: box.tlRadius,
    topRight: box.trRadius,
    bottomRight: box.brRadius,
    bottomLeft: box.blRadius,
  ).scaleRadii();

  /// Draws [box] on [canvas].
  ///
  /// In a browser its shadow is that of a box with round corners. For the blur of one Skia has a shader, or keeps the picture of it; that of
  /// another outline takes it passes each time the box is painted anew. In a blur no one tells the corners apart.
  static void draw(ui.Canvas canvas, ui.RSuperellipse box, ui.Paint paint) =>
      !_bends(box)
      ? canvas.drawRSuperellipse(box, paint)
      : paint.maskFilter == null
      ? canvas.drawPath(outline(box), paint)
      : canvas.drawRRect(rounded(box), paint);

  /// [given], drawn as one of these if it is Flutter's own [RoundedSuperellipseBorder]: for a shape that an app gives.
  static ShapeBorder border(ShapeBorder given) =>
      given is RoundedSuperellipseBorder &&
          given.runtimeType == RoundedSuperellipseBorder
      ? GlassRoundedSuperellipseBorder(
          side: given.side,
          borderRadius: given.borderRadius,
        )
      : given;

  // A corner under this is one curve, in points: nothing anyone sees tells it from the others.
  static const _small = .5;

  /// The outline of [of] as it is made here, written to [to] if there is one: clockwise from the middle of the top. Two corners on a side share it
  /// by their radii.
  @visibleForTesting
  static ui.Path outline(ui.RSuperellipse of, [ui.Path? to]) {
    final box = of.scaleRadii(), path = to ?? ui.Path();
    double shared(double a, double b, double first, double last) =>
        first + last == 0
        ? (a + b) / 2
        : (a * last + b * first) / (first + last);
    final top = shared(box.left, box.right, box.tlRadiusX, box.trRadiusX),
        right = shared(box.top, box.bottom, box.trRadiusY, box.brRadiusY),
        bottom = shared(box.left, box.right, box.blRadiusX, box.brRadiusX),
        left = shared(box.top, box.bottom, box.tlRadiusY, box.blRadiusY);
    var begun = false;
    void line(double x, double y) {
      begun ? path.lineTo(x, y) : path.moveTo(x, y);
      begun = true;
    }

    // The corner at [x], [y] of the part of the box that begins at [cx], [cy], from the flat side to the upright one or [back].
    void corner(
      double cx,
      double cy,
      double x,
      double y,
      double rx,
      double ry, {
      bool back = false,
    }) {
      if (rx <= 0 || ry <= 0 || x == cx || y == cy) return line(x, y);
      // The points of several curves in so small a corner would lie so close that the last digits of their places turn the outline back. This
      // one bends to the box's own corner, and its middle is that of the round corner.
      if (math.min(rx, ry) < _small) {
        const reach = 4 * (1 - math.sqrt1_2);
        final wide = math.min(reach * rx, (x - cx).abs()) * (x - cx).sign,
            high = math.min(reach * ry, (y - cy).abs()) * (y - cy).sign;
        back ? line(x, y - high) : line(x - wide, y);
        return back
            ? path.quadraticBezierTo(x, y, x - wide, y)
            : path.quadraticBezierTo(x, y, x, y - high);
      }
      // An oval corner is a round one, stretched.
      final r = math.min(rx, ry),
          wide = (x - cx).abs() * r / rx,
          high = (y - cy).abs() * r / ry,
          sx = (x - cx) / wide,
          sy = (y - cy) / high;
      final flat = _eighth(wide, r), upright = _eighth(high, r);
      double fx(double u, double v) => cx + sx * u;
      double fy(double u, double v) => cy + sy * (v - wide + high);
      double ux(double u, double v) => cx + sx * (v - high + wide);
      double uy(double u, double v) => cy + sy * u;
      void out(
        Float64List p,
        double Function(double, double) px,
        double Function(double, double) py,
      ) {
        line(px(p[0], p[1]), py(p[0], p[1]));
        for (var i = 2; i < p.length; i += 4) {
          path.quadraticBezierTo(
            px(p[i], p[i + 1]),
            py(p[i], p[i + 1]),
            px(p[i + 2], p[i + 3]),
            py(p[i + 2], p[i + 3]),
          );
        }
      }

      void home(
        Float64List p,
        double Function(double, double) px,
        double Function(double, double) py,
      ) {
        for (var i = p.length - 4; i >= 2; i -= 4) {
          path.quadraticBezierTo(
            px(p[i], p[i + 1]),
            py(p[i], p[i + 1]),
            px(p[i - 2], p[i - 1]),
            py(p[i - 2], p[i - 1]),
          );
        }
      }

      if (back) {
        out(upright, ux, uy);
        home(flat, fx, fy);
      } else {
        out(flat, fx, fy);
        home(upright, ux, uy);
      }
    }

    corner(top, right, box.right, box.top, box.trRadiusX, box.trRadiusY);
    corner(
      bottom,
      right,
      box.right,
      box.bottom,
      box.brRadiusX,
      box.brRadiusY,
      back: true,
    );
    corner(bottom, left, box.left, box.bottom, box.blRadiusX, box.blRadiusY);
    corner(
      top,
      left,
      box.left,
      box.top,
      box.tlRadiusX,
      box.tlRadiusY,
      back: true,
    );
    return path..close();
  }

  // The last ones made: a page has few sizes of them, and most come back in the next frame.
  static final _made = <(double, double), Float64List>{};
  static const _most = 64;

  static Float64List _eighth(double a, double r) {
    final key = (a, r), had = _made.remove(key);
    if (had == null && _made.length >= _most) _made.remove(_made.keys.first);
    return _made[key] = had ?? _bent(a, r);
  }

  // Ours, in points: how deep under the side the first point lies, and how far a curve's middle is drawn in to keep the outline turning one way.
  static const _depth = .1, _hair = .02;

  /// An eighth of the outline of a square of half side [a] with corners of [r], from its middle: where it leaves the side, then for each curve
  /// the point it bends to and the one it ends at, up to the middle of the corner.
  ///
  /// The shape is Flutter's (`round_superellipse_param.cc`): |x|ⁿ + |y|ⁿ = aⁿ up to a point J, a circle from there. Each curve here bends to the
  /// place where the directions at its two ends meet, less a hair, so that it turns a little at each end too and never the other way.
  static Float64List _bent(double a, double r) {
    final (n, xj) = _power(2 * a / r);
    final gap = (1 - math.sqrt1_2) * r,
        jx = xj * a,
        jy = _pow(1 - _pow(xj, n), 1 / n) * a;
    final steep = _pow(jx / jy, n - 1),
        off = (jx - steep * jy) / (1 - steep),
        radius = (a - off - gap) * math.sqrt2,
        m = a - gap;
    // The circle's middle, from J and the corner's middle, both of which lie on it.
    final dx = m - jx,
        dy = m - jy,
        chord = math.sqrt(dx * dx + dy * dy),
        up = math.sqrt(radius * radius - chord * chord / 4),
        cx = (jx + m) / 2 + dy / chord * up,
        cy = (jy + m) / 2 - dx / chord * up;
    final phiJ = math.atan(steep);

    final d = math.min(_depth, (a - jy) / 3), y1 = 1 - d / a;
    final x1 = _pow(1 - _pow(y1, n), 1 / n),
        slope = _pow(x1 / y1, n - 1),
        phi1 = math.atan(slope),
        meets = x1 * a - d / slope,
        from = math.max(0.0, meets - 1.2 * (x1 * a - meets));
    final eased = math.max(1, (2 * _pow(r / 26, .25)).ceil()),
        turn = math.pi / 4 - phiJ,
        round = math.max(1, (turn / .45 * _pow(radius / 26, .25)).ceil());

    final out = Float64List(2 + 4 * (1 + eased + round));
    out[0] = from;
    out[1] = a;
    var at = 2, px = from, py = a, k = 0.0;
    void to(double x, double y, double phi) {
      final l = -math.tan(phi),
          bx = (k * px - l * x + y - py) / (k - l),
          by = k * (bx - px) + py,
          mx = (px + x) / 2 - bx,
          my = (py + y) / 2 - by,
          e = math.min(
            .25,
            _hair / math.max(math.sqrt(mx * mx + my * my), 1e-9),
          );
      out[at++] = bx + mx * e;
      out[at++] = by + my * e;
      out[at++] = px = x;
      out[at++] = py = y;
      k = l;
    }

    to(x1 * a, y1 * a, phi1);
    for (var i = 1; i < eased; i++) {
      final phi = phi1 * _pow(phiJ / phi1, i / eased),
          q = _pow(math.tan(phi), 1 / (n - 1)),
          y = a / _pow(1 + _pow(q, n), 1 / n);
      to(q * y, y, phi);
    }
    to(jx, jy, phiJ);
    for (var i = 1; i < round; i++) {
      final phi = phiJ + turn * i / round;
      to(cx + radius * math.sin(phi), cy + radius * math.cos(phi), phi);
    }
    to(m, m, math.pi / 4);
    return out;
  }

  static double _pow(double x, double p) => math.pow(x, p).toDouble();

  // The power n and how far along the side J is, by the side's length in radii: Flutter's table.
  static (double, double) _power(double ratio) {
    const table = [
      (2.0, 1.13276676),
      (2.18349805, 1.20311921),
      (2.33888662, 1.28698796),
      (2.48660575, 1.36351941),
      (2.62226596, 1.44717976),
      (2.7514899, 1.53385819),
      (3.36298265, 1.98288283),
      (4.08649929, 2.23811846),
      (4.85481134, 2.47563463),
      (5.62945551, 2.72948597),
      (6.43023796, 2.98020421),
    ];
    if (ratio > 5) {
      final past = ratio - 5;
      return (
        1.559599389 * past + table.last.$1,
        1 - 1 / (.522807185 * past + table.last.$2),
      );
    }
    final q = math.max(2.0, ratio),
        step = q < 2.5 ? (q - 2) * 10 : (q - 2.5) * 2 + 5,
        i = math.min(step.floor(), table.length - 2),
        t = step - i;
    double between(double a, double b) => a + (b - a) * t;
    return (
      between(table[i].$1, table[i + 1].$1),
      1 - 1 / between(table[i].$2, table[i + 1].$2),
    );
  }
}

/// A [RoundedSuperellipseBorder] that costs an iPhone's browser little.
///
/// It takes the same and looks the same. A browser paints Flutter's own on the processor, in every frame and once more for each glass that sees it.
/// The graphics chip fills and draws this one, and its shadows. In an app for a phone or a desktop it is Flutter's own. It turns into another one
/// and into a [CircleBorder] as Flutter's does, and is as cheap on the way. One thing is different, on every platform: half-way to a circle its
/// [getInnerPath] is the inner edge of its line, and Flutter's lies twice as far in.
///
/// ```dart
/// DecoratedBox(
///   decoration: const ShapeDecoration(
///     color: Color(0xFFFFFFFF),
///     shape: GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(26))),
///   ),
///   child: child,
/// )
/// ```
///
/// Cut what lies in the box, a picture too, with a [GlassClipRSuperellipse] of the same [borderRadius]. A browser goes back to the processor for
/// whatever is cut along the path of a border, this one's too: by a [ClipPath], by the `clipBehavior` of a [Container], and the
/// [ShapeDecoration.image].
class GlassRoundedSuperellipseBorder extends RoundedSuperellipseBorder {
  /// Creates the border.
  const GlassRoundedSuperellipseBorder({super.side, super.borderRadius});

  RSuperellipse _box(Rect rect, TextDirection? way) =>
      borderRadius.resolve(way).toRSuperellipse(rect);

  @override
  GlassRoundedSuperellipseBorder scale(double t) =>
      GlassRoundedSuperellipseBorder(
        side: side.scale(t),
        borderRadius: borderRadius * t,
      );

  @override
  GlassRoundedSuperellipseBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => GlassRoundedSuperellipseBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is CircleBorder
      ? _ToCircle.between(this, a, 1 - t)
      : switch (super.lerpFrom(a, t)) {
          final between? => Squircle.border(between),
          null => null,
        };

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is CircleBorder
      ? _ToCircle.between(this, b, t)
      : switch (super.lerpTo(b, t)) {
          final between? => Squircle.border(between),
          null => null,
        };

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      borderRadius == BorderRadius.zero
      ? super.getInnerPath(rect, textDirection: textDirection)
      : Squircle.path(_box(rect, textDirection).deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      borderRadius == BorderRadius.zero
      ? super.getOuterPath(rect, textDirection: textDirection)
      : Squircle.path(_box(rect, textDirection));

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => borderRadius == BorderRadius.zero
      ? canvas.drawRect(rect, paint)
      : Squircle.draw(canvas, _box(rect, textDirection), paint);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (borderRadius == BorderRadius.zero || side.style == BorderStyle.none) {
      return super.paint(canvas, rect, textDirection: textDirection);
    }
    Squircle.draw(
      canvas,
      _box(
        rect,
        textDirection,
      ).inflate((side.strokeOutset - side.strokeInset) / 2),
      side.toPaint(),
    );
  }
}

/// A [GlassRoundedSuperellipseBorder] that is part of the way to a [CircleBorder]: its box draws in to the circle's, or to the oval's, and its
/// corners grow until they meet, as Flutter's do.
class _ToCircle extends OutlinedBorder {
  const _ToCircle({
    super.side,
    required this.borderRadius,
    required this.share,
    required this.eccentricity,
  });

  /// [t] of the way from [from] to [circle].
  _ToCircle.between(
    RoundedSuperellipseBorder from,
    CircleBorder circle,
    double t,
  ) : this(
        side: BorderSide.lerp(from.side, circle.side, t),
        borderRadius: from.borderRadius,
        share: t,
        eccentricity: circle.eccentricity,
      );

  final BorderRadiusGeometry borderRadius;

  /// How far it is on the way, and how much of an oval the circle is.
  final double share, eccentricity;

  Rect _box(Rect rect) {
    final d =
        share * (1 - eccentricity) * (rect.longestSide - rect.shortestSide) / 2;
    return rect.width > rect.height
        ? Rect.fromLTRB(rect.left + d, rect.top, rect.right - d, rect.bottom)
        : Rect.fromLTRB(rect.left, rect.top + d, rect.right, rect.bottom - d);
  }

  // The same in that box, with the corners it has by now.
  GlassRoundedSuperellipseBorder _now(Rect rect, TextDirection? way) {
    final short = rect.shortestSide / 2,
        long = eccentricity == 0
            ? short
            : (1 + eccentricity) / 2 * rect.longestSide / 2;
    return GlassRoundedSuperellipseBorder(
      side: side,
      borderRadius: BorderRadius.lerp(
        borderRadius.resolve(way),
        BorderRadius.all(
          rect.width < rect.height
              ? Radius.elliptical(short, long)
              : Radius.elliptical(long, short),
        ),
        share,
      )!,
    );
  }

  @override
  _ToCircle copyWith({BorderSide? side}) => _ToCircle(
    side: side ?? this.side,
    borderRadius: borderRadius,
    share: share,
    eccentricity: eccentricity,
  );

  @override
  _ToCircle scale(double t) => _ToCircle(
    side: side.scale(t),
    borderRadius: borderRadius * t,
    // Flutter's own is as far on its way as it is scaled, wherever it was.
    share: t,
    eccentricity: eccentricity,
  );

  // Turned back or on before it has arrived.
  ShapeBorder? _with(ShapeBorder? other, double t) => switch (other) {
    CircleBorder() => _ToCircle(
      side: BorderSide.lerp(side, other.side, t),
      borderRadius: borderRadius,
      share: share + (1 - share) * t,
      eccentricity: other.eccentricity,
    ),
    RoundedSuperellipseBorder() || _ToCircle() => _ToCircle(
      side: BorderSide.lerp(side, (other as OutlinedBorder).side, t),
      borderRadius: BorderRadiusGeometry.lerp(
        borderRadius,
        other is _ToCircle
            ? other.borderRadius
            : (other as RoundedSuperellipseBorder).borderRadius,
        t,
      )!,
      share: share + ((other is _ToCircle ? other.share : 0) - share) * t,
      eccentricity: eccentricity,
    ),
    _ => null,
  };

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      _with(a, 1 - t) ?? super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      _with(b, t) ?? super.lerpTo(b, t);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _now(rect, textDirection).getInnerPath(_box(rect));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _now(rect, textDirection).getOuterPath(_box(rect));

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => _now(rect, textDirection).paintInterior(canvas, _box(rect), paint);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _now(rect, textDirection).paint(canvas, _box(rect));

  @override
  bool operator ==(Object other) =>
      other is _ToCircle &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.share == share &&
      other.eccentricity == eccentricity;

  @override
  int get hashCode => Object.hash(side, borderRadius, share, eccentricity);

  @override
  String toString() =>
      'GlassRoundedSuperellipseBorder($side, $borderRadius, ${(share * 100).toStringAsFixed(1)}% of the way to a CircleBorder)';
}

/// A [ClipRSuperellipse] that costs an iPhone's browser little.
///
/// A browser paints whatever is cut along Flutter's own on the processor, in every frame. Here it cuts to plain round corners of the same radius,
/// which the graphics chip does by itself. What is cut comes past the corner by a sixtieth of the radius at most, less than half a point on a
/// card. A side without a round corner is cut at a whole pixel there, unless [clipBehavior] asks for a layer. In an app for a phone or a desktop
/// it is Flutter's own.
///
/// ```dart
/// GlassClipRSuperellipse(
///   borderRadius: const BorderRadius.all(Radius.circular(26)),
///   child: Image.asset('assets/ridge.jpg'),
/// )
/// ```
///
/// A [GlassConcentricClip] finds the radius by itself, from the card or the sheet it lies in.
class GlassClipRSuperellipse extends StatelessWidget {
  /// Cuts to corners of [borderRadius], or to what [clipper] says.
  const GlassClipRSuperellipse({
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.clipper,
    this.clipBehavior = Clip.antiAlias,
    this.child,
  });

  /// The corners. They don't count where there is a [clipper].
  final BorderRadiusGeometry borderRadius;

  /// Says where to cut, in place of [borderRadius].
  final CustomClipper<RSuperellipse>? clipper;

  /// How it cuts.
  final Clip clipBehavior;

  /// What it cuts.
  final Widget? child;

  @override
  Widget build(BuildContext context) => Squircle.round
      ? RoundClip(
          borderRadius: borderRadius,
          clipper: switch (clipper) {
            final clipper? => _Rounded(clipper),
            null => null,
          },
          clipBehavior: clipBehavior,
          child: child,
        )
      : ClipRSuperellipse(
          borderRadius: borderRadius,
          clipper: clipper,
          clipBehavior: clipBehavior,
          child: child,
        );
}

// What [of] says, with round corners.
class _Rounded extends CustomClipper<RRect> {
  _Rounded(this.of) : super(reclip: of);

  final CustomClipper<RSuperellipse> of;

  @override
  RRect getClip(Size size) => Squircle.rounded(of.getClip(size));

  @override
  Rect getApproximateClipRect(Size size) => of.getApproximateClipRect(size);

  @override
  bool shouldReclip(_Rounded old) =>
      old.of.runtimeType != of.runtimeType || of.shouldReclip(old.of);

  // The widget makes one at every build, and that of the same clipper is no other.
  @override
  bool operator ==(Object other) => other is _Rounded && other.of == of;

  @override
  int get hashCode => of.hashCode;
}

/// A [ClipRRect] that a browser draws in the steps of [Squircle.parts].
class RoundClip extends ClipRRect {
  /// Cuts to corners of [borderRadius], or to what [clipper] says.
  const RoundClip({
    super.key,
    super.borderRadius,
    super.clipper,
    super.clipBehavior,
    super.child,
  });

  @override
  RenderClipRRect createRenderObject(BuildContext context) => Squircle.round
      ? _RenderRoundClip(
          borderRadius: borderRadius,
          clipper: clipper,
          clipBehavior: clipBehavior,
          textDirection: Directionality.maybeOf(context),
        )
      : super.createRenderObject(context);
}

class _RenderRoundClip extends RenderClipRRect {
  _RenderRoundClip({
    super.borderRadius,
    super.clipper,
    super.clipBehavior,
    super.textDirection,
  });

  final _cut = RoundCut();

  // What the clipper says. Flutter's own asks it for that as seldom, but keeps the answer to itself: until the size is another, the clipper
  // tells that its box is, or another clipper says so.
  RRect? _box;
  RRect? get _asked => _box ??= clipper?.getClip(size);
  void _askAnew() => _box = null;

  @override
  set clipper(CustomClipper<RRect>? to) {
    final had = clipper;
    if (to == had) return;
    if (to == null ||
        had == null ||
        to.runtimeType != had.runtimeType ||
        to.shouldReclip(had)) {
      _askAnew();
    }
    if (attached) {
      had?.removeListener(_askAnew);
      to?.addListener(_askAnew);
    }
    super.clipper = to;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    clipper?.addListener(_askAnew);
  }

  @override
  void detach() {
    clipper?.removeListener(_askAnew);
    super.detach();
  }

  @override
  void performLayout() {
    final had = hasSize ? size : null;
    super.performLayout();
    if (size != had) _askAnew();
  }

  @override
  void dispose() {
    _cut.clear();
    super.dispose();
  }

  // A ClipRSuperellipse with a clipper takes a touch in the whole box round what that leaves, a ClipRRect only within its corners.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (clipper is! _Rounded) return super.hitTest(result, position: position);
    if (!size.contains(position) ||
        !_asked!.outerRect.contains(position) ||
        !hitTestChildren(result, position: position)) {
      return false;
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || clipBehavior == Clip.none) {
      _cut.clear();
      return super.paint(context, offset);
    }
    _cut.paint(
      context,
      offset,
      _asked ?? borderRadius.resolve(textDirection).toRRect(Offset.zero & size),
      (context, offset) => context.paintChild(child!, offset),
      composited: needsCompositing,
      clipBehavior: clipBehavior,
    );
  }

  // What it would show it knows only from its own cut.
  @override
  void debugPaintSize(PaintingContext context, Offset offset) {}
}

/// Cuts what a render object paints to a round box, in the steps of [Squircle.parts].
class RoundCut {
  final _layers = [
    LayerHandle<ContainerLayer>(),
    LayerHandle<ContainerLayer>(),
  ];

  /// Has [painter] paint within [box].
  void paint(
    PaintingContext context,
    Offset offset,
    RRect box,
    PaintingContextCallback painter, {
    required bool composited,
    Clip clipBehavior = Clip.antiAlias,
  }) {
    final parts = Squircle.parts(box);
    if (parts.length == 1) _layers.last.layer = null;
    void step(int i, PaintingContext context, Offset offset) {
      if (i == parts.length) return painter(context, offset);
      final part = parts[i], had = _layers[i].layer;
      // A layer that is asked for holds what is painted, so the last step makes it. A square one is cut hard all the same.
      final layered = clipBehavior == Clip.antiAliasWithSaveLayer,
          how = layered && i < parts.length - 1 ? Clip.antiAlias : clipBehavior;
      void inner(PaintingContext context, Offset offset) =>
          step(i + 1, context, offset);
      _layers[i].layer = part.isRect
          ? context.pushClipRect(
              composited,
              offset,
              part.outerRect,
              inner,
              clipBehavior: how == Clip.antiAlias ? Clip.hardEdge : how,
              oldLayer: had is ClipRectLayer ? had : null,
            )
          : context.pushClipRRect(
              composited,
              offset,
              part.outerRect,
              part,
              inner,
              clipBehavior: how,
              oldLayer: had is ClipRRectLayer ? had : null,
            );
    }

    step(0, context, offset);
  }

  /// Lets go of its layers.
  void clear() {
    for (final layer in _layers) {
      layer.layer = null;
    }
  }
}

/// Cuts what a render object paints along an outline that is no round box, in a browser. Skia has no shader for that (see [Squircle.round]): all
/// of it is painted on a layer of its own, and the graphics chip takes out of that what is cut.
class LayerCut {
  // A filter that changes nothing: it only asks for the layer. A browser's Skia then has nothing to do for it. Flutter's own engine, in which
  // tests run, leaves out a filter of this kind, and with it the layer, but no matrix.
  static const _nothing = kIsWeb
      ? ColorFilter.mode(Color(0x00000000), BlendMode.dst)
      : ColorFilter.matrix(<double>[
          1, 0, 0, 0, 0, //
          0, 1, 0, 0, 0, //
          0, 0, 1, 0, 0, //
          0, 0, 0, 1, 0, //
        ]);

  final _layer = LayerHandle<ColorFilterLayer>();

  /// Has [draw] draw on [canvas] all but what lies in [hole], and nothing beyond [bounds]: a shadow, say, that shows round its box alone.
  static void outside(
    Canvas canvas,
    Rect bounds,
    Path hole,
    VoidCallback draw,
  ) {
    if (Squircle.round) {
      canvas
        ..saveLayer(bounds, Paint())
        ..save();
      draw();
      canvas
        ..restore()
        ..drawPath(hole, Paint()..blendMode = BlendMode.dstOut)
        ..restore();
      return;
    }
    // Both outlines in one path: round some outlines Path.combine leaves the hole filled.
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(bounds)
          ..addPath(hole, Offset.zero),
      );
    draw();
    canvas.restore();
  }

  /// Has [painter] paint all but what lies in [hole].
  void around(
    PaintingContext context,
    Offset offset,
    Path hole,
    PaintingContextCallback painter,
  ) => _apart(
    context,
    offset,
    painter,
    (canvas) => canvas.drawPath(
      hole.shift(offset),
      Paint()..blendMode = BlendMode.dstOut,
    ),
  );

  /// Has [painter], all of which lies in [bounds], paint what lies in one of [parts].
  void within(
    PaintingContext context,
    Offset offset,
    Rect bounds,
    List<Path> parts,
    PaintingContextCallback painter,
  ) => _apart(context, offset, painter, (canvas) {
    canvas.saveLayer(
      bounds.shift(offset),
      Paint()..blendMode = BlendMode.dstIn,
    );
    for (final part in parts) {
      canvas.drawPath(part.shift(offset), Paint());
    }
    canvas.restore();
  });

  void _apart(
    PaintingContext context,
    Offset offset,
    PaintingContextCallback painter,
    void Function(Canvas canvas) cut,
  ) => context.pushLayer(
    _layer.layer ??= ColorFilterLayer(colorFilter: _nothing),
    (context, offset) {
      painter(context, offset);
      cut(context.canvas);
    },
    offset,
  );

  /// Lets go of its layer.
  void clear() => _layer.layer = null;
}

/// Paints its child on a layer of its own, out of which a [Hole] can be taken. What a browser cuts a hole into goes here (see [LayerCut]).
class Holed extends SingleChildRenderObjectWidget {
  /// Gives [child] the layer.
  const Holed({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHoled();
}

class _RenderHoled extends RenderProxyBox {
  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    final own =
        layer as ColorFilterLayer? ??
        ColorFilterLayer(colorFilter: LayerCut._nothing);
    layer = own;
    context.pushLayer(own, super.paint, offset);
  }
}

/// Takes a [circle] out of all that is painted before it in the same [Holed].
class Hole extends CustomPainter {
  /// Takes out [circle].
  const Hole(this.circle);

  /// Where it is.
  final Rect circle;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawOval(circle, Paint()..blendMode = BlendMode.dstOut);

  @override
  bool shouldRepaint(Hole old) => old.circle != circle;
}
