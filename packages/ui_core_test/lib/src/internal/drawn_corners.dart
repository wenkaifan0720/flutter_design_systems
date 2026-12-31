/// Reads the corners that a widget draws. For ui_core_test's own checks; not
/// exported.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'paint_once_more.dart';

/// A shape that was drawn or used as a clip: its bounds, the radius of its
/// roundest corner, and its width if it is a border, or else 0. The radius is
/// at most half the shorter side.
typedef DrawnCorner = ({Rect rect, double radius, double border});

/// The shapes that [box] and its children draw or clip to, in the order in
/// which they are painted. Shapes less than 7 pixels wide or high are left out.
List<DrawnCorner> drawnCorners(RenderObject box) {
  final canvas = _CornerCanvas();
  _CornerContext(canvas).paintChild(box, Offset.zero);
  return canvas.found;
}

class _CornerContext extends OnceMoreContext {
  _CornerContext(super.canvas);

  // A part drawn through a colour filter, out of use say, which the recorder of
  // flutter_test leaves out.
  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return oldLayer ?? ColorFilterLayer();
  }
}

class _CornerCanvas implements Canvas {
  final List<DrawnCorner> found = [];

  void _add(Rect rect, double radius, [double border = 0]) {
    if (!rect.isFinite || rect.shortestSide < 7) return;
    found.add((
      rect: rect,
      radius: math.min(radius, rect.shortestSide / 2),
      border: border,
    ));
  }

  void _addRound(RRect r, [double border = 0]) => _add(
    r.outerRect,
    [r.tlRadiusX, r.trRadiusX, r.blRadiusX, r.brRadiusX].reduce(math.max),
    border,
  );

  // How far in along its diagonal a path begins at each corner of its bounds:
  // a quarter circle of radius r leaves (1 - 1 / √2) r of each side free.
  void _addPath(Path path) {
    final bounds = path.getBounds();
    if (!bounds.isFinite || bounds.shortestSide < 7) return;
    double radius(Offset corner, double x, double y) {
      for (var i = .125; i < bounds.shortestSide / 2; i += .125) {
        if (path.contains(corner + Offset(x, y) * i)) {
          return (i - .125) / (1 - math.sqrt1_2);
        }
      }
      return double.nan;
    }

    final corners = [
      radius(bounds.topLeft, 1, 1),
      radius(bounds.topRight, -1, 1),
      radius(bounds.bottomLeft, 1, -1),
      radius(bounds.bottomRight, -1, -1),
    ];
    // A line, a ring or a sign has nothing at one of its corners.
    if (corners.any((r) => r.isNaN)) return;
    _add(bounds, corners.reduce(math.max));
  }

  @override
  void drawRRect(RRect rrect, Paint paint) => _addRound(rrect);

  @override
  void drawDRRect(RRect outer, RRect inner, Paint paint) =>
      _addRound(outer, inner.left - outer.left);

  @override
  void drawRSuperellipse(ui.RSuperellipse shape, Paint paint) =>
      _add(shape.outerRect, shape.tlRadiusX);

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      _add(Rect.fromCircle(center: c, radius: radius), radius);

  @override
  void drawOval(Rect rect, Paint paint) => _add(rect, rect.shortestSide / 2);

  @override
  void drawRect(Rect rect, Paint paint) => _add(rect, 0);

  @override
  void drawPath(Path path, Paint paint) => _addPath(path);

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) => _addRound(rrect);

  @override
  void clipRSuperellipse(ui.RSuperellipse shape, {bool doAntiAlias = true}) =>
      _add(shape.outerRect, shape.tlRadiusX);

  @override
  void clipPath(Path path, {bool doAntiAlias = true}) => _addPath(path);

  @override
  int getSaveCount() => 1;

  @override
  Float64List getTransform() => Matrix4.identity().storage;

  @override
  Rect getLocalClipBounds() => Rect.largest;

  @override
  Rect getDestinationClipBounds() => Rect.largest;

  @override
  void noSuchMethod(Invocation invocation) {}
}
