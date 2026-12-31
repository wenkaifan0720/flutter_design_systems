/// Shadows that are fast to draw, also in a browser: [paintSoftShadow], [paintInnerShadow], [paintSoftBorder],
/// [RawBoxDecoration] and [RawShapeDecoration].
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Shader, VertexMode, Vertices;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'internal/steady_round.dart';
import 'shapes.dart' show RawCornerBorder;

/// Paints a soft shadow of [box], much faster in a browser than [Canvas.drawRRect] with a [MaskFilter.blur] of [sigma].
///
/// The shadow is moved by [offset] and is larger than the box by [spread]. With [outside], nothing is painted inside
/// the box, such as for glass; [pixelRatio] is then the `MediaQueryData.devicePixelRatio`.
///
/// For another shape than round corners, give a [shape]. A [shader] gives the shadow its colours instead of [color].
/// With a shader, move the canvas to the box and start the box at (0, 0), or the shadow is worked out again each time.
///
/// ```dart
/// paintSoftShadow(
///   canvas,
///   RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
///   color: const Color(0x33000000),
///   sigma: 3,
///   offset: const Offset(0, 2),
/// );
/// ```
///
/// {@category Shapes & painting}
void paintSoftShadow(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double sigma,
  Offset offset = Offset.zero,
  double spread = 0,
  bool outside = false,
  double pixelRatio = 3,
  ShapeBorder? shape,
  TextDirection? textDirection,
  Shader? shader,
}) {
  if (color.a <= 0 || _isGone(box.outerRect, spread)) return;
  if (shape != null) {
    final round = RawCornerBorder.maybeRRect(
      shape,
      box.outerRect,
      textDirection: textDirection,
    );
    if (round == null) {
      _paintShaped(
        canvas,
        shape,
        box.outerRect,
        color: color,
        sigma: sigma,
        offset: offset,
        spread: spread,
        outside: outside,
        textDirection: textDirection,
        shader: shader,
      );
      return;
    }
    box = round;
  }
  // Two corners rounder than the box is high share its side, as in
  // [Canvas.drawRRect].
  box = box.scaleRadii();
  RRect castOf(RRect box) =>
      (spread == 0 ? box : box.inflate(spread)).scaleRadii().shift(offset);
  final cast = castOf(box);
  if (cast.isEmpty) return;
  if (outside && !box.isEmpty) {
    if (sigma <= 0) {
      if (offset.distance <= spread) {
        canvas.drawDRRect(cast, box, _fill(color, shader));
      } else {
        canvas
          ..save()
          ..clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(
                cast.outerRect.expandToInclude(box.outerRect).inflate(1),
              )
              ..addRRect(box),
          )
          ..drawRRect(cast, _fill(color, shader))
          ..restore();
      }
      return;
    }
    final still = _still(box), half = 0.5 / pixelRatio;
    final step = math.max(_step(sigma, color.a), 0.5);
    _Net.of(
      (_Kind.round, still, sigma, offset, spread, step, half),
      () => _rings(still, _Soft(_Box(castOf(still)), sigma), step, half),
    )?.draw(canvas, box.outerRect.topLeft, color, shader);
    return;
  }
  if (sigma <= 0) {
    canvas.drawRRect(cast, _fill(color, shader));
    return;
  }
  final still = _still(box), step = _step(sigma, color.a);
  _Net.of((_Kind.under, still, sigma, offset, spread, step), () {
    final cast = castOf(still);
    return _net(
      _Soft(_Box(cast), sigma),
      cast.outerRect.inflate(3 * sigma),
      step,
      inside: false,
    );
  })?.draw(canvas, box.outerRect.topLeft, color, shader);
}

/// Paints one [BoxShadow] of a theme or a style with [paintSoftShadow].
///
/// [cast] is the box after it has grown by the shadow's [BoxShadow.spreadRadius]:
/// [RawCornerBorder.outsetRRect] keeps square corners square, [RRect.inflate] rounds
/// them. A [shape] is laid out on [cast]'s rectangle for [textDirection].
///
/// A shadow with a [BoxShadow.blurStyle] other than [BlurStyle.normal] is still drawn
/// with a blur.
///
/// ```dart
/// final box = RRect.fromRectAndRadius(
///   Offset.zero & size,
///   const Radius.circular(8),
/// );
/// const shadow = BoxShadow(
///   color: Color(0x33000000),
///   blurRadius: 8,
///   spreadRadius: 1,
///   offset: Offset(0, 2),
/// );
/// paintBoxShadow(
///   canvas,
///   RawCornerBorder.outsetRRect(box, shadow.spreadRadius),
///   shadow,
/// );
/// ```
///
/// {@category Shapes & painting}
void paintBoxShadow(
  Canvas canvas,
  RRect cast,
  BoxShadow shadow, {
  ShapeBorder? shape,
  TextDirection? textDirection,
}) {
  if (shadow.color.a <= 0 || _isGone(cast.outerRect, 0)) return;
  final paint = shadow.toPaint();
  // Without a mask it has no softness, or a test turned shadows off.
  if (shadow.blurStyle == BlurStyle.normal &&
      shadow.blurRadius > 0 &&
      paint.maskFilter != null) {
    paintSoftShadow(
      canvas,
      cast,
      color: shadow.color,
      sigma: shadow.blurSigma,
      offset: shadow.offset,
      shape: shape,
      textDirection: textDirection,
    );
  } else if (shape == null) {
    canvas.drawRRect(cast.shift(shadow.offset), paint);
  } else {
    final box = cast.outerRect.shift(shadow.offset);
    shape.preferPaintInterior
        ? shape.paintInterior(canvas, box, paint, textDirection: textDirection)
        : canvas.drawPath(
            shape.getOuterPath(box, textDirection: textDirection),
            paint,
          );
  }
}

// Whether nothing is left of [box] after it has grown by [spread], as in a row that
// comes in from no height with a shadow smaller than itself.
bool _isGone(Rect box, double spread) =>
    box.width < 0 || box.height < 0 || box.inflate(spread).isEmpty;

/// Whether [paintShape] uses its faster way, which is only for browsers.
@visibleForTesting
bool debugShapesAsNets = kIsWeb;

/// Paints [shape] in [rect], faster in a browser than [Canvas.drawPath].
///
/// Use it for shapes that aren't plain rounded rectangles and that a scrolling page has many of.
///
/// ```dart
/// paintShape(
///   canvas,
///   const ContinuousRectangleBorder(
///     borderRadius: BorderRadius.all(Radius.circular(24)),
///   ),
///   Offset.zero & size,
///   Paint()..color = const Color(0xFFF4EFE6),
/// );
/// ```
///
/// {@category Shapes & painting}
void paintShape(
  Canvas canvas,
  ShapeBorder shape,
  Rect rect,
  Paint paint, {
  TextDirection? textDirection,
}) {
  final round = RawCornerBorder.maybeRRect(
    shape,
    rect,
    textDirection: textDirection,
  );
  if (round != null) return canvas.drawRRect(round, paint);
  final line = paint.style == PaintingStyle.stroke ? paint.strokeWidth : null;
  if (_asNet(canvas, rect, shape, textDirection, (
    band: null,
    line: line,
  ), paint)) {
    return;
  }
  canvas.drawPath(
    shape.getOuterPath(rect, textDirection: textDirection),
    paint,
  );
}

// Draws [shape] on [rect] as a net, or a line along it, or the [band] of it that it
// leaves when it moves by as much. False where the canvas has to go along the outline.
bool _asNet(
  Canvas canvas,
  Rect rect,
  ShapeBorder shape,
  TextDirection? textDirection,
  ({Offset? band, double? line}) what,
  Paint paint,
) {
  if (!debugShapesAsNets ||
      what.line == 0 ||
      !paint.isAntiAlias ||
      paint.maskFilter != null ||
      paint.imageFilter != null) {
    return false;
  }
  final still = Offset.zero & _size(rect);
  final half =
      0.5 /
      (PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 3);
  final net = _Net.of((
    _Kind.whole,
    shape,
    still,
    textDirection,
    what,
    half,
  ), () => _Outline.of(shape, still, textDirection)?.net(what, half));
  net?.drawIn(canvas, rect.topLeft, paint);
  return net != null;
}

void _paintShaped(
  Canvas canvas,
  ShapeBorder shape,
  Rect rect, {
  required Color color,
  required double sigma,
  required Offset offset,
  required double spread,
  required bool outside,
  required TextDirection? textDirection,
  required Shader? shader,
}) {
  final (cast, on) = _grown(shape, rect, spread);
  if (outside) {
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(
            on
                .shift(offset)
                .inflate(3 * sigma + 1)
                .expandToInclude(rect.inflate(1)),
          )
          ..addPath(
            shape.getOuterPath(rect, textDirection: textDirection),
            Offset.zero,
          ),
      );
  }
  if (sigma <= 0) {
    canvas.drawPath(
      cast.getOuterPath(on.shift(offset), textDirection: textDirection),
      _fill(color, shader),
    );
  } else {
    final still = Offset.zero & _size(rect), step = _step(sigma, color.a);
    _Net.of(
      (_Kind.under, shape, still, textDirection, sigma, offset, spread, step),
      () {
        final (cast, on) = _grown(shape, still, spread);
        final form = _Outline.of(cast, on.shift(offset), textDirection);
        return form == null
            ? null
            : _net(
                _Soft(form, sigma),
                form.rect.inflate(3 * sigma),
                step,
                inside: false,
              );
      },
    )?.draw(canvas, rect.topLeft, color, shader);
  }
  if (outside) canvas.restore();
}

Paint _fill(Color color, Shader? shader) => Paint()
  ..color = color
  ..shader = shader;

// What a net is of: the shadow under a box, the one round it alone, the shade inside
// one, a line along its edge, a shape itself or its line.
enum _Kind { under, round, inside, along, whole }

// A net of points, each with its share of the shadow, for a box whose top left corner
// is the canvas's own.
class _Net {
  _Net._(this._places, this._shares, this._cells);

  // The net kept for [key], or the one [make] works out; null where there is nothing
  // to draw. A page that scrolls paints what is on it again in every frame, most often
  // unchanged but for its place: working a net out takes far longer than drawing it.
  static _Net? of(Object key, _Net? Function() make) {
    if (_kept.containsKey(key)) return _kept[key] = _kept.remove(key);
    final net = make();
    _kept[key] = net;
    _held += net?._shares.length ?? 0;
    // The one that was not drawn for the longest time goes first.
    while (_held > _room && _kept.length > 1) {
      final last = _kept.remove(_kept.keys.first);
      _held -= last?._shares.length ?? 0;
      last?._dispose();
    }
    return net;
  }

  static final Map<Object, _Net?> _kept = {};
  static int _held = 0;

  // How many points are kept at most, some 40 bytes each: a few pages' worth.
  static const int _room = 200000;

  final Float32List _places;
  final Uint8List _shares;
  final Uint16List _cells;

  // It in the colours it was drawn in last.
  final Map<int, Vertices> _inColors = {};

  // Draws it in [color], or in [shader]'s colours as strong as it is, for a box at
  // [at]. The points hold their share and the paint the colour's strength: a faint
  // colour's own strength at each point would be one of a few steps, which show on a
  // dark ground, for a point holds no more than 256.
  void draw(Canvas canvas, Offset at, Color color, Shader? shader) =>
      drawIn(canvas, at, _fill(color, shader));

  // The same with all that [paint] says.
  void drawIn(Canvas canvas, Offset at, Paint paint) {
    final shader = paint.shader;
    // Skia takes a colour from the points, unless it comes from a shader, and Impeller
    // takes the paint's.
    final rgb = shader == null ? paint.color.toARGB32() & 0xFFFFFF : 0;
    // A shader lies on the canvas as it is: the points go to their places on it.
    if (shader != null && at != Offset.zero) {
      final places = Float32List(_places.length);
      for (var i = 0; i < places.length; i += 2) {
        places[i] = _places[i] + at.dx;
        places[i + 1] = _places[i + 1] + at.dy;
      }
      final points = _points(places, rgb);
      canvas.drawVertices(points, BlendMode.srcIn, paint);
      points.dispose();
      return;
    }
    var points = _inColors.remove(rgb);
    if (points == null) {
      if (_inColors.length >= 4) {
        _inColors.remove(_inColors.keys.first)!.dispose();
      }
      points = _points(_places, rgb);
    }
    _inColors[rgb] = points;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..drawVertices(points, BlendMode.srcIn, paint)
      ..restore();
  }

  Vertices _points(Float32List places, int rgb) {
    final colors = Int32List(_shares.length);
    for (var i = 0; i < colors.length; i++) {
      colors[i] = (_shares[i] << 24) | rgb;
    }
    return Vertices.raw(
      VertexMode.triangles,
      places,
      colors: colors,
      indices: _cells,
    );
  }

  void _dispose() {
    for (final points in _inColors.values) {
      points.dispose();
    }
    _inColors.clear();
  }
}

// [box] as it lies from its top left corner, or from [corner], to a thousandth of a
// pixel: where it lies on a page leaves less than that in its numbers.
RRect _still(RRect box, [Offset? corner]) {
  Radius round(Radius r) => Radius.elliptical(_whole(r.x), _whole(r.y));
  final at = box.outerRect.topLeft - (corner ?? box.outerRect.topLeft);
  return RRect.fromRectAndCorners(
    Offset(_whole(at.dx), _whole(at.dy)) & _size(box.outerRect),
    topLeft: round(box.tlRadius),
    topRight: round(box.trRadius),
    bottomRight: round(box.brRadius),
    bottomLeft: round(box.blRadius),
  );
}

ShapeBorder _bordered(RRect box) {
  final fits = box.scaleRadii();
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: fits.tlRadius,
      topRight: fits.trRadius,
      bottomLeft: fits.blRadius,
      bottomRight: fits.brRadius,
    ),
  );
}

Size _size(Rect rect) => Size(_whole(rect.width), _whole(rect.height));

double _whole(double value) => (value * 1024).round() / 1024;

// [shape] on [rect], its outline [by] further out.
(ShapeBorder, Rect) _grown(ShapeBorder shape, Rect rect, double by) => by == 0
    ? (shape, rect)
    : (
        RawCornerBorder.maybeFrom(shape)?.outset(EdgeInsets.all(by)) ?? shape,
        rect.inflate(by),
      );

/// Paints a soft shadow inside [box], such as for something pressed in, without the cost of a blur.
///
/// The shadow falls from the edges, moved by [offset], and is wider by [spread]. It also covers the corners outside the
/// shape: set [clip] to true, or clip the canvas yourself.
///
/// [shape], [textDirection] and [shader] are as in [paintSoftShadow].
///
/// ```dart
/// final well = RRect.fromRectAndRadius(
///   Offset.zero & size,
///   const Radius.circular(8),
/// );
/// canvas
///   ..save()
///   ..clipRRect(well);
/// paintInnerShadow(
///   canvas,
///   well,
///   color: const Color(0x66000000),
///   sigma: 2,
///   offset: const Offset(0, 1),
/// );
/// canvas.restore();
/// ```
///
/// {@category Shapes & painting}
void paintInnerShadow(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double sigma,
  Offset offset = Offset.zero,
  double spread = 0,
  ShapeBorder? shape,
  TextDirection? textDirection,
  Shader? shader,
  bool clip = false,
}) {
  if (color.a <= 0 || box.isEmpty) return;
  final area = box.outerRect;
  if (clip) {
    final round = shape == null
        ? box
        : RawCornerBorder.maybeRRect(shape, area, textDirection: textDirection);
    if (sigma <= 0 && spread == 0) {
      final outline = shape ?? _bordered(box);
      if (_asNet(canvas, area, outline, textDirection, (
        band: offset,
        line: null,
      ), _fill(color, shader))) {
        return;
      }
    }
    canvas.save();
    if (round != null) {
      canvas.clipRRect(steadyRound(round));
    } else {
      canvas.clipPath(shape!.getOuterPath(area, textDirection: textDirection));
    }
    paintInnerShadow(
      canvas,
      box,
      color: color,
      sigma: sigma,
      offset: offset,
      spread: spread,
      shape: shape,
      textDirection: textDirection,
      shader: shader,
    );
    canvas.restore();
    return;
  }
  // What the light falls through; a shape may lie well inside the box.
  var hole = box.scaleRadii();
  if (shape != null) {
    final round = RawCornerBorder.maybeRRect(
      shape,
      area,
      textDirection: textDirection,
    );
    if (round == null) {
      final (hole, on) = _grown(shape, area, -spread);
      if (on.width <= 0 || on.height <= 0) {
        canvas.drawRect(area, _fill(color, shader));
      } else if (sigma <= 0) {
        canvas.drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(area)
            ..addPath(
              hole.getOuterPath(on.shift(offset), textDirection: textDirection),
              Offset.zero,
            ),
          _fill(color, shader),
        );
      } else {
        final still = Offset.zero & _size(area), step = _step(sigma, color.a);
        final net = _Net.of(
          (
            _Kind.inside,
            shape,
            still,
            textDirection,
            sigma,
            offset,
            spread,
            step,
          ),
          () {
            final (hole, on) = _grown(shape, still, -spread);
            final form = _Outline.of(hole, on.shift(offset), textDirection);
            return form == null
                ? null
                : _net(_Soft(form, sigma), still, step, inside: true);
          },
        );
        if (net == null) {
          canvas.drawRect(area, _fill(color, shader));
        } else {
          net.draw(canvas, area.topLeft, color, shader);
        }
      }
      return;
    }
    hole = round;
  }
  final lit = (spread == 0 ? hole : hole.deflate(spread)).shift(offset);
  if (lit.width <= 0 || lit.height <= 0) {
    canvas.drawRect(area, _fill(color, shader));
    return;
  }
  if (sigma <= 0) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(area)
        ..addRRect(lit),
      _fill(color, shader),
    );
    return;
  }
  final still = Offset.zero & _size(area), step = _step(sigma, color.a);
  final through = _still(lit, area.topLeft);
  _Net.of(
    (_Kind.inside, still, through, sigma, step),
    () => _net(_Soft(_Box(through), sigma), still, step, inside: true),
  )?.draw(canvas, area.topLeft, color, shader);
}

/// Paints a soft line of [width] along the edge of [box], such as for a glow, without the cost of a blur.
///
/// Half of the line is inside the box and half outside. [shape], [textDirection] and [shader] are as in
/// [paintSoftShadow].
///
/// ```dart
/// paintSoftBorder(
///   canvas,
///   RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
///   color: const Color(0x6637B6FF),
///   width: 2,
///   sigma: 3,
/// );
/// ```
///
/// {@category Shapes & painting}
void paintSoftBorder(
  Canvas canvas,
  RRect box, {
  required Color color,
  required double width,
  required double sigma,
  ShapeBorder? shape,
  TextDirection? textDirection,
  Shader? shader,
}) {
  if (color.a <= 0 || width <= 0 || box.isEmpty) return;
  if (shape != null) {
    final area = box.outerRect;
    final round = RawCornerBorder.maybeRRect(
      shape,
      area,
      textDirection: textDirection,
    );
    if (round == null) {
      if (sigma <= 0) {
        canvas.drawPath(
          shape.getOuterPath(area, textDirection: textDirection),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..color = color
            ..shader = shader,
        );
        return;
      }
      final still = Offset.zero & _size(area), step = _step(sigma, color.a);
      _Net.of(
        (_Kind.along, shape, still, textDirection, sigma, width, step),
        () {
          final (out, outOn) = _grown(shape, still, width / 2);
          final (hole, holeOn) = _grown(shape, still, -width / 2);
          final outer = _Outline.of(out, outOn, textDirection);
          if (outer == null) return null;
          final inner = holeOn.width <= 0 || holeOn.height <= 0
              ? null
              : _Outline.of(hole, holeOn, textDirection);
          return _net(
            _Soft(outer, sigma),
            outer.rect.inflate(3 * sigma),
            step,
            inside: false,
            without: inner == null ? null : _Soft(inner, sigma),
            more: width,
          );
        },
      )?.draw(canvas, area.topLeft, color, shader);
      return;
    }
    box = round;
  }
  if (sigma <= 0) {
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color
        ..shader = shader,
    );
    return;
  }
  box = box.scaleRadii();
  final still = _still(box), step = _step(sigma, color.a);
  _Net.of((_Kind.along, still, sigma, width, step), () {
    final outer = still.inflate(width / 2), inner = still.deflate(width / 2);
    return _net(
      _Soft(_Box(outer), sigma),
      outer.outerRect.inflate(3 * sigma),
      step,
      inside: false,
      without: inner.width <= 0 || inner.height <= 0
          ? null
          : _Soft(_Box(inner), sigma),
      more: width,
    );
  })?.draw(canvas, box.outerRect.topLeft, color, shader);
}

/// A [BoxDecoration] whose shadows are faster to draw in a browser. It looks the same.
///
/// Use it for every box with a soft shadow in an app that also runs in a browser. The
/// first shadow of a visit that is drawn with a blur can stop the page for a second,
/// and a small or completely round box is blurred again in every frame.
///
/// ```dart
/// const DecoratedBox(
///   decoration: RawBoxDecoration(
///     color: Color(0xFFFFB454),
///     borderRadius: BorderRadius.all(Radius.circular(2)),
///     boxShadow: [BoxShadow(color: Color(0x8CFFB454), blurRadius: 6)],
///   ),
///   child: SizedBox(width: 4, height: 120),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawBoxDecoration extends BoxDecoration {
  /// The same as [BoxDecoration.new].
  const RawBoxDecoration({
    super.color,
    super.image,
    super.border,
    super.borderRadius,
    super.boxShadow,
    super.gradient,
    super.backgroundBlendMode,
    super.shape,
  });

  static RawBoxDecoration _of(BoxDecoration box) => RawBoxDecoration(
    color: box.color,
    image: box.image,
    border: box.border,
    borderRadius: box.borderRadius,
    boxShadow: box.boxShadow,
    gradient: box.gradient,
    backgroundBlendMode: box.backgroundBlendMode,
    shape: box.shape,
  );

  @override
  RawBoxDecoration copyWith({
    Color? color,
    DecorationImage? image,
    BoxBorder? border,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? boxShadow,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
  }) => _of(
    super.copyWith(
      color: color,
      image: image,
      border: border,
      borderRadius: borderRadius,
      boxShadow: boxShadow,
      gradient: gradient,
      backgroundBlendMode: backgroundBlendMode,
      shape: shape,
    ),
  );

  @override
  RawBoxDecoration scale(double factor) => _of(super.scale(factor));

  @override
  RawBoxDecoration? lerpFrom(Decoration? a, double t) =>
      switch (super.lerpFrom(a, t)) {
        final box? => _of(box),
        null => null,
      };

  @override
  RawBoxDecoration? lerpTo(Decoration? b, double t) =>
      switch (super.lerpTo(b, t)) {
        final box? => _of(box),
        null => null,
      };

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _BoxPainter(this, onChanged);
}

/// A [ShapeDecoration] whose shadows are faster to draw in a browser. It looks the same.
///
/// ```dart
/// const DecoratedBox(
///   decoration: RawShapeDecoration(
///     color: Color(0xFF1B2230),
///     shape: BeveledRectangleBorder(
///       borderRadius: BorderRadius.all(Radius.circular(10)),
///     ),
///     shadows: [BoxShadow(color: Color(0x8CFFB454), blurRadius: 18)],
///   ),
///   child: SizedBox(width: 240, height: 120),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawShapeDecoration extends ShapeDecoration {
  /// The same as [ShapeDecoration.new].
  const RawShapeDecoration({
    super.color,
    super.image,
    super.gradient,
    super.shadows,
    required super.shape,
  });

  static RawShapeDecoration? _of(ShapeDecoration? of) => of == null
      ? null
      : RawShapeDecoration(
          color: of.color,
          image: of.image,
          gradient: of.gradient,
          shadows: of.shadows,
          shape: of.shape,
        );

  // As Flutter's own fades from or to it.
  ShapeDecoration get _plain => ShapeDecoration(
    color: color,
    image: image,
    gradient: gradient,
    shadows: shadows,
    shape: shape,
  );

  @override
  ShapeDecoration? lerpFrom(Decoration? a, double t) => switch (a) {
    ShapeDecoration() || BoxDecoration() || null => _of(_plain.lerpFrom(a, t)),
    _ => super.lerpFrom(a, t),
  };

  @override
  ShapeDecoration? lerpTo(Decoration? b, double t) => switch (b) {
    ShapeDecoration() || BoxDecoration() || null => _of(_plain.lerpTo(b, t)),
    _ => super.lerpTo(b, t),
  };

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _ShapePainter(this, onChanged);
}

class _ShapePainter extends BoxPainter {
  _ShapePainter(this.decoration, super.onChanged)
    : _shape = ShapeDecoration(
        color: decoration.color,
        image: decoration.image,
        gradient: decoration.gradient,
        shape: decoration.shape,
      ).createBoxPainter(onChanged);

  final RawShapeDecoration decoration;
  final BoxPainter _shape;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    for (final shadow in decoration.shadows ?? const <BoxShadow>[]) {
      if (_isGone(rect, shadow.spreadRadius)) continue;
      paintBoxShadow(
        canvas,
        RRect.fromRectXY(rect.inflate(shadow.spreadRadius), 0, 0),
        shadow,
        shape: decoration.shape,
        textDirection: configuration.textDirection,
      );
    }
    _shape.paint(canvas, offset, configuration);
  }

  @override
  void dispose() {
    _shape.dispose();
    super.dispose();
  }
}

// An even border round equal corners, drawn as one line. Flutter's is one round box less
// another: a browser compiles a program for that, and one more where the inner corners
// come out uneven by a rounding error.
class _Lined extends Border {
  _Lined._(Border even) : super.fromBorderSide(even.top);

  static BoxBorder? of(BoxBorder? border) =>
      debugShapesAsNets &&
          border is Border &&
          border.isUniform &&
          border.top.style == BorderStyle.solid &&
          border.top.width > 0
      ? _Lined._(border)
      : border;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    if (shape == BoxShape.rectangle && borderRadius != null) {
      final line = borderRadius
          .toRRect(rect)
          .inflate((top.strokeOutset - top.strokeInset) / 2)
          .scaleRadii();
      final r = line.tlRadius;
      if (r.x == r.y &&
          r.x >= top.width / 2 + 0.5 &&
          line.trRadius == r &&
          line.blRadius == r &&
          line.brRadius == r) {
        canvas.drawRRect(
          line,
          Paint()
            ..color = top.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = top.width,
        );
        return;
      }
    }
    super.paint(
      canvas,
      rect,
      textDirection: textDirection,
      shape: shape,
      borderRadius: borderRadius,
    );
  }
}

class _BoxPainter extends BoxPainter {
  _BoxPainter(this.decoration, super.onChanged)
    : _box = BoxDecoration(
        color: decoration.color,
        image: decoration.image,
        border: _Lined.of(decoration.border),
        borderRadius: decoration.borderRadius,
        gradient: decoration.gradient,
        backgroundBlendMode: decoration.backgroundBlendMode,
        shape: decoration.shape,
      ).createBoxPainter(onChanged);

  final RawBoxDecoration decoration;
  final BoxPainter _box;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    for (final shadow in decoration.boxShadow ?? const <BoxShadow>[]) {
      if (_isGone(rect, shadow.spreadRadius)) continue;
      final bounds = rect.inflate(shadow.spreadRadius);
      final box = decoration.shape == BoxShape.circle
          ? RRect.fromRectAndRadius(
              Rect.fromCircle(
                center: bounds.center,
                radius: bounds.shortestSide / 2,
              ),
              Radius.circular(bounds.shortestSide / 2),
            )
          : (decoration.borderRadius ?? BorderRadius.zero)
                .resolve(configuration.textDirection)
                .toRRect(bounds)
                .scaleRadii();
      paintBoxShadow(canvas, box, shadow);
    }
    _box.paint(canvas, offset, configuration);
  }

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }
}

_Net? _net(
  _Soft soft,
  Rect area,
  double step, {
  required bool inside,
  _Soft? without,
  double more = 0,
}) {
  final form = soft.form, box = form.rect;
  final xs = _knots(
    area.left,
    area.right,
    box.left,
    box.right,
    form.near.dx,
    form.far.dx,
    3 * soft.sigma,
    more,
    step,
  );
  final ys = _knots(
    area.top,
    area.bottom,
    box.top,
    box.bottom,
    form.near.dy,
    form.far.dy,
    3 * soft.sigma,
    more,
    step,
  );
  final columns = xs.length, rows = ys.length;
  final cover = soft.at(xs, ys);
  if (without != null) {
    final less = without.at(xs, ys);
    for (var i = 0; i < cover.length; i++) {
      cover[i] = math.max(0, cover[i] - less[i]);
    }
  }
  final shade = Uint8List(columns * rows);
  for (var i = 0; i < shade.length; i++) {
    final share = inside ? 1 - cover[i] : cover[i];
    shade[i] = (share * 255).round();
  }
  final net = <int>[];
  final places = <double>[];
  final shares = <int>[];
  // The points the net needs, each once.
  final known = Int32List(columns * rows)..fillRange(0, columns * rows, -1);
  int point(int row, int column) {
    final i = row * columns + column;
    if (known[i] >= 0) return known[i];
    places
      ..add(xs[column])
      ..add(ys[row]);
    shares.add(shade[i]);
    return known[i] = shares.length - 1;
  }

  final middle = box.center;
  for (var row = 0; row < rows - 1; row++) {
    final low = ys[row] + ys[row + 1] > 2 * middle.dy;
    // Whether the shade is one and the same all over a cell.
    bool even(int column) {
      final i = row * columns + column, one = shade[i];
      return shade[i + 1] == one &&
          shade[i + columns] == one &&
          shade[i + columns + 1] == one;
    }

    for (var column = 0; column < columns - 1; column++) {
      var next = column + 1;
      if (even(column)) {
        // Such cells are drawn as one, and not at all where there is no shade.
        while (next < columns - 1 && even(next)) {
          next++;
        }
        if (shade[row * columns + column] == 0) {
          column = next - 1;
          continue;
        }
      }
      final a = point(row, column), b = point(row, next);
      final c = point(row + 1, column), d = point(row + 1, next);
      // A cell in a corner is halved along it, not across it. Elsewhere it is all
      // one, and halved the way that Skia draws on a processor without fault: a
      // side that runs down to the left ends up to a 64th of a pixel off there,
      // and beyond the next cell's a pixel would be painted twice.
      final at = row * columns;
      final bend =
          shade[at + column] +
          shade[at + columns + next] -
          shade[at + next] -
          shade[at + columns + column];
      if (bend.abs() > 2 && (xs[column] + xs[next] > 2 * middle.dx) == low) {
        net.addAll([a, b, c, b, d, c]);
      } else {
        net.addAll([a, b, d, a, d, c]);
      }
      column = next - 1;
    }
  }
  if (net.isEmpty) return null;
  return _Net._(
    Float32List.fromList(places),
    Uint8List.fromList(shares),
    Uint16List.fromList(net),
  );
}

// The shadow round [box] alone: rings of points, each further out than the last.
// The first two are [half] on either side of the box's edge, which so is as smooth
// as the box's own.
_Net? _rings(RRect box, _Soft soft, double step, double half) {
  final cast = soft.form.rect;
  // Towards a corner a shadow goes as far as it is moved, not only as far as it
  // is moved across or down.
  final far =
      3 * soft.sigma +
      (cast.center - box.center).distance +
      math.max(cast.width - box.width, cast.height - box.height) / 2;
  if (far <= 0) return null;
  final count = math.min(_most, (far / step).ceil());
  final rings = [
    -half,
    half,
    for (var i = 1; i <= count; i++)
      if (far * i / count > half) far * i / count,
  ];
  final edge = _edge(box, soft, step);
  // The net counts its points in 16 bits.
  if (edge.length * rings.length > 0xFFFF) {
    return _rings(box, soft, 2 * step, half);
  }
  final places = Float32List(edge.length * rings.length * 2);
  final shares = Uint8List(edge.length * rings.length);
  final net = <int>[];
  var i = 0;
  for (final (ring, out) in rings.indexed) {
    for (final (column, (at, away)) in edge.indexed) {
      final point = at + away * out;
      places[2 * i] = point.dx;
      places[2 * i + 1] = point.dy;
      final share = ring == 0 ? 0.0 : soft.atPoint(point);
      shares[i] = (share * 255).round();
      if (ring > 0) {
        final a = i - edge.length;
        final next = column + 1 == edge.length ? 1 - edge.length : 1;
        final b = a + next, c = i, d = i + next;
        net.addAll([a, b, c, b, d, c]);
      }
      i++;
    }
  }
  return _Net._(places, shares, Uint16List.fromList(net));
}

// Points along the edge of [box], clockwise from the end of its top left corner,
// each with the way out from there: close together in a corner and beside it, where
// the shadow of [soft] falls off along the edge, too.
List<(Offset, Offset)> _edge(RRect box, _Soft soft, double step) {
  final all = <(Offset, Offset)>[];
  final moved = (soft.form.rect.center - box.center).distance;
  void side(Offset from, Offset to, Offset away) {
    final length = (to - from).distance;
    if (length <= 0) return;
    final close = 4 * soft.sigma + moved;
    final at = <double>[
      for (var d = step; d < close && d < length / 2; d += step) d,
    ];
    for (final d in [...at, for (final d in at.reversed) length - d]) {
      all.add((Offset.lerp(from, to, d / length)!, away));
    }
  }

  void corner(Offset middle, Radius radius, double start) {
    final r = math.max(radius.x, radius.y);
    // A corner is round to a twentieth of a pixel, and as far out as the shadow
    // reaches its points are no further apart than elsewhere. On the way round
    // it they cross the edge of a shadow that is moved.
    final count = math.max(
      r <= 0 ? 0 : (math.pi / 4 / math.sqrt(0.1 / math.max(r, 0.1))).ceil(),
      (math.pi / 2 * ((r + 1.5 * soft.sigma) / 2 + moved) / step).ceil(),
    );
    for (var i = 0; i <= count; i++) {
      final angle = start + math.pi / 2 * i / count;
      final x = math.cos(angle), y = math.sin(angle);
      // Straight out from an oval is not away from its middle.
      final away = Offset(x * radius.y, y * radius.x);
      all.add((
        middle + Offset(x * radius.x, y * radius.y),
        away.distance == 0 ? Offset(x, y) : away / away.distance,
      ));
    }
  }

  final r = box.scaleRadii();
  final (tl, tr, br, bl) = (r.tlRadius, r.trRadius, r.brRadius, r.blRadius);
  side(
    r.outerRect.topLeft + Offset(tl.x, 0),
    r.outerRect.topRight - Offset(tr.x, 0),
    const Offset(0, -1),
  );
  corner(r.outerRect.topRight + Offset(-tr.x, tr.y), tr, -math.pi / 2);
  side(
    r.outerRect.topRight + Offset(0, tr.y),
    r.outerRect.bottomRight - Offset(0, br.y),
    const Offset(1, 0),
  );
  corner(r.outerRect.bottomRight - Offset(br.x, br.y), br, 0);
  side(
    r.outerRect.bottomRight - Offset(br.x, 0),
    r.outerRect.bottomLeft + Offset(bl.x, 0),
    const Offset(0, 1),
  );
  corner(r.outerRect.bottomLeft + Offset(bl.x, -bl.y), bl, math.pi / 2);
  side(
    r.outerRect.bottomLeft - Offset(0, bl.y),
    r.outerRect.topLeft + Offset(0, tl.y),
    const Offset(-1, 0),
  );
  corner(r.outerRect.topLeft + Offset(tl.x, tl.y), tl, math.pi);
  return all;
}

// How far apart the net's lines are where the shade changes. Between them it runs
// straight, so the closer they are the truer it is. In a narrow faint shadow no
// eye finds the corners of a line, in a wide one it does.
double _step(double sigma, double strength) =>
    sigma * (sigma < 2 ? (0.45 / math.sqrt(strength)).clamp(0.45, 1.0) : 0.45);

// The most lines across one soft edge and its corner.
const int _most = 64;

// Where the lines of the net lie from [start] to [end], for a box from [near] to
// [far] with corners of [first] and [last] and an edge soft as far as [reach]:
// close together round the edges and the corners, and [more] on from there, none
// where the shade runs straight.
Float32List _knots(
  double start,
  double end,
  double near,
  double far,
  double first,
  double last,
  double reach,
  double more,
  double step,
) {
  final all = <double>[start];
  void close(double from, double to, [int most = _most]) {
    from = math.max(from, all.last);
    to = math.min(to, end);
    if (to <= from) return;
    if (from > all.last) all.add(from);
    final count = math.min(most, ((to - from) / step).ceil());
    for (var i = 1; i <= count; i++) {
      all.add(from + (to - from) * i / count);
    }
  }

  final in1 = near + first + reach + more, in2 = far - last - reach - more;
  if (in1 >= in2) {
    close(near - reach, far + reach, 2 * _most);
  } else {
    close(near - reach, in1);
    close(in2, far + reach);
  }
  if (all.last < end) all.add(end);
  // None on the middle of a pixel, where a page on whole pixels has one of a screen
  // with one, two or three of them to a logical one: see where cells are halved.
  for (var i = 1; i < all.length - 1; i++) {
    final twelfths = all[i] * 12, whole = twelfths.roundToDouble();
    if ((twelfths - whole).abs() < .25) all[i] = (whole + .25) / 12;
  }
  return Float32List.fromList(all);
}

// What casts a shadow, as far as it counts: which part of each row it fills.
abstract class _Form {
  // The box round it.
  Rect get rect;

  // How far in from the box's left and top its corners reach, and from the right
  // and the foot.
  Offset get near;
  Offset get far;

  // Where to part it into strips, so that a strip's sides are straight up and down
  // as far as a blur of [sigma] shows.
  List<double> parts(double sigma);

  // Adds from where to where it lies in the row at [y], one stretch after another.
  void row(double y, List<double> stretches);
}

class _Box implements _Form {
  // Corners that would overlap are drawn smaller.
  _Box(RRect box) : box = box.scaleRadii();

  final RRect box;

  @override
  Rect get rect => box.outerRect;

  @override
  Offset get near => Offset(
    math.max(box.tlRadiusX, box.blRadiusX),
    math.max(box.tlRadiusY, box.trRadiusY),
  );

  @override
  Offset get far => Offset(
    math.max(box.trRadiusX, box.brRadiusX),
    math.max(box.blRadiusY, box.brRadiusY),
  );

  @override
  List<double> parts(double sigma) {
    final all = [box.top, box.bottom];
    // Thin at the side the corners lie at, where they take the most off a row.
    void corners(double edge, double height, int way) {
      if (height <= 0) return;
      final count = (height / (0.4 * sigma)).ceil().clamp(6, 48);
      for (var i = 1; i <= count; i++) {
        all.add(edge + way * height * (1 - math.cos(math.pi / 2 * i / count)));
      }
    }

    corners(box.top, near.dy, 1);
    corners(box.bottom, far.dy, -1);
    return all..sort();
  }

  @override
  void row(double y, List<double> stretches) {
    double inset(Radius corner, double into) {
      if (corner.x <= 0 || corner.y <= 0 || into >= corner.y) return 0;
      final up = 1 - into / corner.y;
      return corner.x * (1 - math.sqrt(math.max(0, 1 - up * up)));
    }

    stretches
      ..add(
        box.left +
            math.max(
              inset(box.tlRadius, y - box.top),
              inset(box.blRadius, box.bottom - y),
            ),
      )
      ..add(
        box.right -
            math.max(
              inset(box.trRadius, y - box.top),
              inset(box.brRadius, box.bottom - y),
            ),
      );
  }
}

// A net of rails that run side by side, point by point.
class _Strip {
  _Strip(this._rails);

  final int _rails;
  final List<double> _places = [];
  final List<int> _shares = [];

  void add(List<(Offset, double)> points) {
    for (final (at, share) in points) {
      _places
        ..add(at.dx)
        ..add(at.dy);
      _shares.add((share * 255).round());
    }
  }

  // The net between the rails, or, [filled], of all that the first one runs round too.
  _Net? net({bool filled = false}) {
    if (_shares.length > 0xFFFF) return null;
    final cells = <int>[];
    for (var a = 0; a < _shares.length - _rails; a += _rails) {
      final b = a + _rails;
      for (var rail = 0; rail < _rails - 1; rail++) {
        if (_shares[a + rail] + _shares[a + rail + 1] == 0 &&
            _shares[b + rail] + _shares[b + rail + 1] == 0) {
          continue;
        }
        cells.addAll([
          ...[a + rail, a + rail + 1, b + rail],
          ...[a + rail + 1, b + rail + 1, b + rail],
        ]);
      }
      if (filled && a > 0) cells.addAll([0, a, b]);
    }
    return _Net._(
      Float32List.fromList(_places),
      Uint8List.fromList(_shares),
      Uint16List.fromList(cells),
    );
  }
}

// Any other outline, as the points it runs through, a hundredth of a pixel off or two
// at the most.
class _Outline implements _Form {
  _Outline._(
    this._sides,
    this._evenOdd,
    this._at,
    this.rect,
    this._in,
    this._out,
  );

  // [shape] on [on]; null where it holds nothing.
  static _Outline? of(ShapeBorder shape, Rect on, TextDirection? direction) {
    final key = (shape, on.size, direction);
    final _Outline? found;
    if (_known.containsKey(key)) {
      found = _known.remove(key);
    } else {
      found = _read(
        shape.getOuterPath(Offset.zero & on.size, textDirection: direction),
      );
      if (_known.length >= 256) _known.remove(_known.keys.first);
    }
    _known[key] = found;
    if (found == null) return null;
    return _Outline._(
      found._sides,
      found._evenOdd,
      on.topLeft,
      found.rect.shift(on.topLeft),
      found._in,
      found._out,
    );
  }

  static final Map<(ShapeBorder, Size, TextDirection?), _Outline?> _known = {};

  // Each side's ends, one after the other: x, y, x, y.
  final Float64List _sides;
  final bool _evenOdd;
  final Offset _at;

  @override
  final Rect rect;

  final Offset _in, _out;

  @override
  Offset get near => _in;

  @override
  Offset get far => _out;

  // Where its sides start, one after the other; none for more than one outline. A
  // corner that a side of a hundredth of a pixel cuts off is one corner.
  late final List<Offset> _starts = () {
    final starts = <Offset>[];
    for (var i = 0; i < _sides.length; i += 4) {
      final from = Offset(_sides[i], _sides[i + 1]);
      final to = Offset(_sides[i + 2], _sides[i + 3]);
      final next = (i + 4) % _sides.length;
      if ((to - Offset(_sides[next], _sides[next + 1])).distance > 1e-6) {
        return const <Offset>[];
      }
      if ((to - from).distance > 0.03) starts.add(from);
    }
    return starts;
  }();

  int get _count => _starts.length;

  // Where a side starts, counted round and round.
  Offset _start(int i) => _starts[i % _count];

  // Straight out of a side, as far as one, where the outline goes [way] round.
  Offset _away(int i, double way) {
    final side = _start(i + 1) - _start(i);
    return Offset(side.dy, -side.dx) * (way / side.distance);
  }

  // Which way round it goes: 1 or -1, and null for more than one outline, for one
  // with a dent, and for one so sharp that a corner's edge would stand out far.
  double? get _way {
    double? way;
    for (var i = 0; i < _count; i++) {
      final a = _away(i, 1), b = _away(i + 1, 1);
      final turn = a.dx * b.dy - a.dy * b.dx;
      if (turn.abs() < 1e-3) continue;
      if (turn.sign != (way ??= turn.sign)) return null;
      if (a.dx * b.dx + a.dy * b.dy < -0.9) return null;
    }
    return way;
  }

  // The net of all it holds, of a line along it, or of the band of it that it leaves
  // when it moves, its edge a pixel of twice [half] soft. Null for one without a [_way].
  _Net? net(({Offset? band, double? line}) what, double half) {
    final way = _way;
    if (way == null) return null;
    if (what.band case final by?) return _band(by, way, half);
    final line = what.line;
    final rings = line == null
        ? [(-half, 1.0), (half, 0.0)]
        : [
            (-line / 2 - half, 0.0),
            (-(line / 2 - half).abs(), math.min(1.0, line / 2 / half)),
            ((line / 2 - half).abs(), math.min(1.0, line / 2 / half)),
            (line / 2 + half, 0.0),
          ];
    final strip = _Strip(rings.length);
    for (var i = 0; i <= _count; i++) {
      final a = _away(i + _count - 1, way), b = _away(i, way);
      // As far as both sides beside the point move out by one.
      final away = (a + b) / (1 + a.dx * b.dx + a.dy * b.dy);
      strip.add([
        for (final (by, share) in rings) (_at + _start(i) + away * by, share),
      ]);
    }
    return strip.net(filled: line == null);
  }

  // From each point of a convex outline inwards as far as to where the outline lies
  // once it is moved [by] a little.
  _Net? _band(Offset by, double way, double half) {
    if (by.distance * 4 > rect.shortestSide) return null;
    double dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
    final outs = [for (var i = 0; i < _count; i++) _away(i, way)];
    double deep(Offset from, Offset out) {
      var deep = 0.0;
      for (final (i, side) in outs.indexed) {
        final nearer = dot(side, out);
        if (nearer > 0) {
          deep = math.max(deep, dot(side, from - _start(i) - by) / nearer);
        }
      }
      return deep;
    }

    final strip = _Strip(4);
    void rails(Offset at, Offset out, double wide, Offset across) {
      final within = out * ((wide / 2 - half).abs() - wide / 2);
      final share = math.min(1.0, wide / 2 / half);
      strip.add([
        (_at + at + out * half, 0),
        (_at + at + within, share),
        (_at + at + across - within, share),
        (_at + at + across - out * half, 0),
      ]);
    }

    void level(Offset at, Offset out) {
      final wide = deep(at, out);
      rails(at, out, wide, out * -wide);
    }

    // Whether it goes round where side [i] starts, and has no corner there.
    bool round(int i) =>
        dot(outs[(i + _count - 1) % _count], outs[i % _count]) > 0.98;

    for (var i = 0; i <= _count; i++) {
      final at = _start(i);
      final a = outs[(i + _count - 1) % _count], b = outs[i % _count];
      if (round(i)) {
        level(at, (a + b) / (a + b).distance);
      } else {
        // At a corner the bands of both sides meet in the line from it to where it
        // goes.
        final one = math.max(0.0, -dot(by, a));
        final other = math.max(0.0, -dot(by, b));
        // One that ends there at once would end in steps.
        if (by.dx != 0 && by.dy != 0 && (one < 1e-3) != (other < 1e-3)) {
          return null;
        }
        rails(at, a, one, by);
        rails(at, b, other, by);
      }
      // Along a straight side that starts or ends round the band comes to its width,
      // or runs out, as far from there as the outline moves.
      final side = _start(i + 1) - at, long = side.distance, near = by.distance;
      if (i == _count || long < 2.5 * near) continue;
      for (final far in [
        if (round(i)) ...[near / 4, near / 2, near],
        if (round(i + 1)) ...[long - near, long - near / 2, long - near / 4],
      ]) {
        level(at + side * (far / long), b);
      }
    }
    return strip.net();
  }

  static _Outline? _read(Path path) {
    // The engine measures a curve to half a pixel, so it is given a large one.
    const large = 64.0;
    final sides = <double>[];
    final corners = <Offset>[];
    for (final line
        in path
            .transform(
              Float64List(16)
                ..[0] = large
                ..[5] = large
                ..[10] = 1
                ..[15] = 1,
            )
            .computeMetrics()) {
      final points = <Offset>[];
      // What was left out since the last but one.
      final between = <Offset>[];
      Offset at(double along) =>
          (line.getTangentForOffset(along)?.position ?? Offset.zero) / large;
      void go(double from, Offset a, double to, Offset b) {
        final length = (to - from) / large, straight = (b - a).distance;
        if (length < 0.1 ||
            straight > length / 2 &&
                3 * straight * (length - straight) < 8 * 0.01 * 0.01) {
          // One straight side is one side.
          between.add(points.last);
          if (points.length > 1 &&
              between.every((p) => _inLine(points[points.length - 2], p, b))) {
            points.last = b;
          } else {
            points.add(b);
            between.clear();
          }
          return;
        }
        final middle = (from + to) / 2, c = at(middle);
        go(from, a, middle, c);
        go(middle, c, to, b);
      }

      final first = at(0);
      points.add(first);
      go(0, first, line.length, at(line.length));
      if ((points.last - first).distance < 0.01) points.removeLast();
      // Where the outline was begun may lie on a straight side.
      while (points.length > 2 &&
          _inLine(points.last, points.first, points[1])) {
        points.removeAt(0);
      }
      while (points.length > 2 &&
          _inLine(points[points.length - 2], points.last, points.first)) {
        points.removeLast();
      }
      if (points.length < 3) continue;
      corners.addAll(points);
      for (var i = 0; i < points.length; i++) {
        final a = points[i], b = points[(i + 1) % points.length];
        sides
          ..add(a.dx)
          ..add(a.dy)
          ..add(b.dx)
          ..add(b.dy);
      }
    }
    if (sides.isEmpty) return null;
    var (left, top) = (corners.first.dx, corners.first.dy);
    var (right, foot) = (left, top);
    for (final p in corners) {
      left = math.min(left, p.dx);
      right = math.max(right, p.dx);
      top = math.min(top, p.dy);
      foot = math.max(foot, p.dy);
    }
    if (right - left <= 0 || foot - top <= 0) return null;
    final rect = Rect.fromLTRB(left, top, right, foot), middle = rect.center;
    // As far in as a side is anything but straight along the box's own.
    var (inX, inY, outX, outY) = (0.0, 0.0, 0.0, 0.0);
    for (var i = 0; i < sides.length; i += 4) {
      final side = Rect.fromPoints(
        Offset(sides[i], sides[i + 1]),
        Offset(sides[i + 2], sides[i + 3]),
      );
      if (side.width > 0.01) {
        if (side.top < middle.dy) {
          inY = math.max(inY, math.min(side.bottom, middle.dy) - top);
        }
        if (side.bottom > middle.dy) {
          outY = math.max(outY, foot - math.max(side.top, middle.dy));
        }
      }
      if (side.height > 0.01) {
        if (side.left < middle.dx) {
          inX = math.max(inX, math.min(side.right, middle.dx) - left);
        }
        if (side.right > middle.dx) {
          outX = math.max(outX, right - math.max(side.left, middle.dx));
        }
      }
    }
    return _Outline._(
      Float64List.fromList(sides),
      path.fillType == PathFillType.evenOdd,
      Offset.zero,
      rect,
      Offset(inX, inY),
      Offset(outX, outY),
    );
  }

  static bool _inLine(Offset a, Offset b, Offset c) {
    final all = c - a, part = b - a, length = all.distance;
    return length > 0 &&
        (all.dx * part.dy - all.dy * part.dx).abs() / length < 0.004 &&
        all.dx * part.dx + all.dy * part.dy >= 0 &&
        part.distance <= length;
  }

  @override
  List<double> parts(double sigma) {
    final all = <double>[];
    for (var i = 0; i < _sides.length; i += 4) {
      final from = _sides[i + 1] + _at.dy, to = _sides[i + 3] + _at.dy;
      final across = (_sides[i + 2] - _sides[i]).abs(),
          down = (to - from).abs();
      final count = across < 0.01 || down < 0.01
          ? 1
          : (math.max(across, down) / (0.4 * sigma)).ceil();
      for (var part = 0; part < count; part++) {
        all.add(from + (to - from) * part / count);
      }
    }
    return all..sort();
  }

  @override
  void row(double y, List<double> stretches) {
    y -= _at.dy;
    final crossed = <(double, int)>[];
    for (var i = 0; i < _sides.length; i += 4) {
      final from = _sides[i + 1], to = _sides[i + 3];
      if ((from <= y) == (to <= y)) continue;
      final x =
          _sides[i] + (_sides[i + 2] - _sides[i]) * (y - from) / (to - from);
      crossed.add((x + _at.dx, to > from ? 1 : -1));
    }
    crossed.sort((a, b) => a.$1.compareTo(b.$1));
    var turns = 0;
    for (final (x, way) in crossed) {
      final was = turns;
      turns += _evenOdd ? (turns == 0 ? 1 : -1) : way;
      if ((was == 0) != (turns == 0)) stretches.add(x);
    }
  }
}

// How much of a [form]'s shadow, softened by [sigma], lies at a point: 1 is all.
// Its rows are taken as strips, each soft at its four sides, and added up.
class _Soft {
  _Soft(this.form, this.sigma) {
    final rows = form.parts(sigma);
    final stretches = <double>[];
    var top = rows.first;
    for (final foot in rows.skip(1)) {
      if (foot - top < 0.005) continue;
      stretches.clear();
      form.row((top + foot) / 2, stretches);
      for (var i = 0; i + 1 < stretches.length; i += 2) {
        _runs
          ..add(top)
          ..add(foot)
          ..add(stretches[i])
          ..add(stretches[i + 1]);
      }
      top = foot;
    }
  }

  final _Form form;
  final double sigma;

  // From where to where each strip reaches: top, foot, left, right.
  final List<double> _runs = [];

  // The share at [point].
  double atPoint(Offset point) {
    var sum = 0.0;
    for (var run = 0; run < _runs.length; run += 4) {
      final down =
          _under((_runs[run + 1] - point.dy) / sigma) -
          _under((_runs[run] - point.dy) / sigma);
      if (down < 1e-5) continue;
      sum +=
          down *
          (_under((_runs[run + 3] - point.dx) / sigma) -
              _under((_runs[run + 2] - point.dx) / sigma));
    }
    return sum.clamp(0.0, 1.0);
  }

  // The share at each point where [xs] and [ys] cross, row by row.
  Float32List at(Float32List xs, Float32List ys) {
    final all = Float32List(xs.length * ys.length);
    final across = Float32List(xs.length);
    for (var run = 0; run < _runs.length; run += 4) {
      for (var i = 0; i < xs.length; i++) {
        across[i] =
            _under((_runs[run + 3] - xs[i]) / sigma) -
            _under((_runs[run + 2] - xs[i]) / sigma);
      }
      for (var row = 0, at = 0; row < ys.length; row++) {
        final down =
            _under((_runs[run + 1] - ys[row]) / sigma) -
            _under((_runs[run] - ys[row]) / sigma);
        if (down < 1e-5) {
          at += xs.length;
          continue;
        }
        for (var i = 0; i < xs.length; i++, at++) {
          all[at] += down * across[i];
        }
      }
    }
    for (var i = 0; i < all.length; i++) {
      all[i] = all[i].clamp(0.0, 1.0);
    }
    return all;
  }
}

// The share of a normal curve below [z] (Abramowitz and Stegun, 26.2.17).
double _under(double z) {
  final a = z.abs();
  if (a > 4) return z > 0 ? 1 : 0;
  final t = 1 / (1 + 0.2316419 * a);
  final tail =
      0.3989422804 *
      math.exp(-0.5 * a * a) *
      t *
      (0.31938153 +
          t *
              (-0.356563782 +
                  t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))));
  return z > 0 ? 1 - tail : tail;
}
