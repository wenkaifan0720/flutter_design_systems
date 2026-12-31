/// Measures how much of a page a design system draws with fragment shaders.
/// They are slow on a phone, so a page must not be covered by many layers of
/// them.
///
/// ```dart
/// testWidgets('a page of cards goes through the program twice at most', (tester) async {
///   await tester.pumpWidget(PlannerApp(home: const PlannerCards()));
///   expect(shaderScreens(tester), lessThan(2));
/// });
/// ```
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/paint_once_more.dart';

/// How often the pixels of the window are drawn with a fragment shader when the
/// page in [tester] is painted once: 1 if one shader covers the window, 2 if a
/// second one covers it too.
///
/// Load the design system's shaders first, or nothing is counted. It counts the
/// bounds of each shape, and only a shader set as `Paint.shader`, not one in an
/// image filter.
///
/// [counts] returns whether a shader is counted, for example to count
/// gradients.
double shaderScreens(
  WidgetTester tester, {
  bool Function(ui.Shader shader)? counts,
}) {
  final view = tester.binding.renderViews.single;
  final canvas = _Counter(
    Offset.zero & view.size,
    counts ?? (shader) => shader is ui.FragmentShader,
  );
  final context = _Context(canvas);
  view.child?.paint(context, Offset.zero);
  context.dispose();
  return canvas.pixels / (view.size.width * view.size.height);
}

class _Context extends OnceMoreContext {
  _Context(super.canvas);

  @override
  TransformLayer? pushTransform(
    bool needsCompositing,
    Offset offset,
    Matrix4 transform,
    PaintingContextCallback painter, {
    TransformLayer? oldLayer,
  }) => super.pushTransform(
    needsCompositing,
    offset,
    // About the box's own corner, as the framework's context does.
    Matrix4.translationValues(offset.dx, offset.dy, 0)
      ..multiply(transform)
      ..translateByDouble(-offset.dx, -offset.dy, 0, 1),
    painter,
  );
}

class _Counter implements Canvas {
  _Counter(Rect window, this.counts) : _states = [(Matrix4.identity(), window)];

  final bool Function(ui.Shader shader) counts;

  // Where it draws, and what of the window shows there: one for each save.
  final List<(Matrix4, Rect)> _states;

  double pixels = 0;

  Matrix4 get _at => _states.last.$1;
  Rect get _shown => _states.last.$2;

  @override
  void save() => _states.add((_at.clone(), _shown));

  @override
  void saveLayer(Rect? bounds, Paint paint) => save();

  @override
  void restore() => _states.removeLast();

  @override
  int getSaveCount() => _states.length;

  @override
  void restoreToCount(int count) {
    while (_states.length > count) {
      restore();
    }
  }

  @override
  void translate(double dx, double dy) => _at.translateByDouble(dx, dy, 0, 1);

  @override
  void scale(double sx, [double? sy]) => _at.scaleByDouble(sx, sy ?? sx, 1, 1);

  @override
  void rotate(double radians) => _at.rotateZ(radians);

  @override
  void transform(Float64List matrix4) =>
      _at.multiply(Matrix4.fromFloat64List(matrix4));

  @override
  Float64List getTransform() => _at.storage;

  void _clip(Rect box) => _states.last = (
    _at,
    _shown.intersect(MatrixUtils.transformRect(_at, box)),
  );

  @override
  void clipRect(
    Rect rect, {
    ui.ClipOp clipOp = ui.ClipOp.intersect,
    bool doAntiAlias = true,
  }) {
    if (clipOp == ui.ClipOp.intersect) _clip(rect);
  }

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) =>
      _clip(rrect.outerRect);

  @override
  void clipRSuperellipse(
    ui.RSuperellipse rsuperellipse, {
    bool doAntiAlias = true,
  }) => _clip(rsuperellipse.outerRect);

  @override
  void clipPath(Path path, {bool doAntiAlias = true}) =>
      _clip(path.getBounds());

  void _draw(Rect box, Paint paint) {
    final shader = paint.shader;
    if (shader == null || !counts(shader)) return;
    final seen = MatrixUtils.transformRect(_at, box).intersect(_shown);
    if (seen.width > 0 && seen.height > 0) pixels += seen.width * seen.height;
  }

  @override
  void drawPaint(Paint paint) {
    final shader = paint.shader;
    if (shader != null && counts(shader) && !_shown.isEmpty) {
      pixels += _shown.width * _shown.height;
    }
  }

  @override
  void drawRect(Rect rect, Paint paint) => _draw(rect, paint);

  @override
  void drawRRect(RRect rrect, Paint paint) => _draw(rrect.outerRect, paint);

  @override
  void drawRSuperellipse(ui.RSuperellipse rsuperellipse, Paint paint) =>
      _draw(rsuperellipse.outerRect, paint);

  @override
  void drawOval(Rect rect, Paint paint) => _draw(rect, paint);

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      _draw(Rect.fromCircle(center: c, radius: radius), paint);

  @override
  void drawPath(Path path, Paint paint) => _draw(path.getBounds(), paint);

  // Everything else draws no box with a shader.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
