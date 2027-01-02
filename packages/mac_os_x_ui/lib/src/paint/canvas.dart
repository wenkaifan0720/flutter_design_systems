import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'gel.dart';
import 'window_light.dart';

/// Draws a part of this package on whole device pixels.
///
/// Lengths are in logical pixels from the top at the start side: where the text
/// runs from right to left, all of it is the other way round.
///
/// {@category Painting}
class MacOsXCanvas {
  /// Draws on [canvas], whose origin is the corner of an area of [size].
  MacOsXCanvas(
    this.canvas,
    this.size, {
    required this.devicePixelRatio,
    this.textDirection = TextDirection.ltr,
    this.isLit = true,
    this.isDark = false,
  });

  /// The canvas it draws on.
  final Canvas canvas;

  /// The size of the area.
  final Size size;

  /// How many device pixels a logical one has.
  final double devicePixelRatio;

  /// The text direction.
  final TextDirection textDirection;

  /// Whether gels have their colour. In a window behind another one they are
  /// grey.
  final bool isLit;

  /// Whether it is for dark mode. Gels turn dark by themselves.
  final bool isDark;

  final Paint _flat = Paint()..isAntiAlias = false;

  /// [value] on a whole device pixel.
  double snap(double value) =>
      (value * devicePixelRatio).round() / devicePixelRatio;

  Rect _snapped(double x, double y, double w, double h) =>
      Rect.fromLTRB(snap(x), snap(y), snap(x + w), snap(y + h));

  /// [color] as a gel has it here: grey in a window behind another one, and dark
  /// in dark mode.
  Color lit(Color color) {
    var value = color.toARGB32();
    if (!isLit) value = MacOsXGel.grey(value);
    if (isDark) value = MacOsXGel.darkOf(value);
    return Color(value).withValues(alpha: color.a);
  }

  /// [light], or [dark] in dark mode.
  Color either(Color light, Color dark) => isDark ? dark : light;

  /// Fills [w] by [h] at [x], [y] with [color].
  void rect(double x, double y, double w, double h, Color color) {
    if (w <= 0 || h <= 0 || color.a == 0) return;
    canvas.drawRect(_snapped(x, y, w, h), _flat..color = color);
  }

  /// Fills rows of [height] each at [x], [y], one below the other, in [colors].
  void rows(
    double x,
    double y,
    double w,
    List<Color> colors, {
    double height = 1,
  }) {
    for (final (i, color) in colors.indexed) {
      rect(x, y + i * height, w, height, color);
    }
  }

  /// Draws a gel over [w] by [h] at [x], [y].
  void gel(double x, double y, double w, double h, MacOsXGelLook look) =>
      MacOsXMesh.paint(canvas, _snapped(x, y, w, h), switch (isLit
      ? look
      : look.unlit) {
        final look when isDark => look.dark,
        final look => look,
      }, devicePixelRatio: devicePixelRatio);

  /// Draws rows of colour over [w] by [h] at [x], [y], moved on by [shift]. Their
  /// waves are [scale] times as long as [look] says.
  void shade(
    double x,
    double y,
    double w,
    double h,
    MacOsXRows look, {
    double shift = 0,
    double scale = 1,
  }) => MacOsXMesh.paintRows(
    canvas,
    _snapped(x, y, w, h),
    switch (isLit ? look : look.unlit) {
      final look when isDark => look.dark,
      final look => look,
    },
    shift: shift,
    scale: scale,
  );

  /// Lets [draw] draw with x and y in each other's place: what it draws from left
  /// to right runs from top to bottom.
  void transposed(MacOsXPainter draw) {
    canvas
      ..save()
      ..transform(
        Float64List.fromList([0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
      );
    draw(
      MacOsXCanvas(
        canvas,
        size.flipped,
        devicePixelRatio: devicePixelRatio,
        textDirection: textDirection,
        isLit: isLit,
        isDark: isDark,
      ),
    );
    canvas.restore();
  }

  /// Draws the lines of the focus round [w] by [h] at [x], [y].
  void ring(double x, double y, double w, double h, MacOsXRing ring) =>
      MacOsXMesh.paint(
        canvas,
        _snapped(x, y, w, h),
        ring,
        devicePixelRatio: devicePixelRatio,
      );

  /// Draws [shadow] round [w] by [h] at [x], [y].
  void shadow(double x, double y, double w, double h, MacOsXShadow shadow) =>
      MacOsXMesh.paint(
        canvas,
        _snapped(x, y, w, h),
        shadow,
        devicePixelRatio: devicePixelRatio,
      );

  /// Fills [path] with [color].
  void fill(Path path, Color color) =>
      canvas.drawPath(path, Paint()..color = color);

  /// Fills [w] by [h] at [x], [y] with [colors] that run into each other from the
  /// top down, or [sideways] from the start to the end.
  void blend(
    double x,
    double y,
    double w,
    double h,
    List<Color> colors, {
    List<double>? stops,
    BorderRadius corners = BorderRadius.zero,
    bool sideways = false,
  }) {
    if (w <= 0 || h <= 0) return;
    final box = _snapped(x, y, w, h);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: sideways ? Alignment.centerLeft : Alignment.topCenter,
        end: sideways ? Alignment.centerRight : Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(box);
    corners == BorderRadius.zero
        ? canvas.drawRect(box, paint..isAntiAlias = false)
        : canvas.drawRRect(corners.toRRect(box), paint);
  }

  /// Calls [draw] with an area at [x], [y], [w] wide, that isn't turned round
  /// where the text runs from right to left.
  void upright(double x, double y, double w, void Function() draw) {
    canvas
      ..save()
      ..translate(x, y);
    if (textDirection == TextDirection.rtl) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }
    draw();
    canvas.restore();
  }
}

/// Draws on a [MacOsXCanvas].
///
/// {@category Painting}
typedef MacOsXPainter = void Function(MacOsXCanvas canvas);

/// Draws on whole device pixels behind its child ([painter]) or over it
/// ([foregroundPainter]).
///
/// It is as large as its child, rounded up to whole device pixels, and at least
/// [minSize]. What it draws may go further, as a shadow does.
///
/// ```dart
/// MacOsXPaint(
///   painter: (canvas) =>
///       canvas.rect(0, 0, canvas.size.width, 1, const Color(0xFF838383)),
///   child: const SizedBox(width: 120, height: 40),
/// )
/// ```
///
/// {@category Painting}
class MacOsXPaint extends SingleChildRenderObjectWidget {
  /// Draws [painter] behind [child] and [foregroundPainter] over it.
  const MacOsXPaint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.minSize = Size.zero,
    this.repaint,
    super.child,
  });

  /// Draws behind the child.
  final MacOsXPainter? painter;

  /// Draws over the child.
  final MacOsXPainter? foregroundPainter;

  /// The smallest size.
  final Size minSize;

  /// Draws again when this notifies, such as an animation.
  final Listenable? repaint;

  static bool _isDarkIn(BuildContext context) =>
      MacOsXTheme.of(context).colors.isDark;

  @override
  RenderMacOsXPaint createRenderObject(BuildContext context) =>
      RenderMacOsXPaint(
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        isLit: MacOsXWindowLight.of(context),
        isDark: _isDarkIn(context),
        painter: painter,
        foregroundPainter: foregroundPainter,
        minSize: minSize,
        repaint: repaint,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMacOsXPaint renderObject,
  ) {
    renderObject
      ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..isLit = MacOsXWindowLight.of(context)
      ..isDark = _isDarkIn(context)
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// The render object of a [MacOsXPaint].
///
/// {@category Painting}
class RenderMacOsXPaint extends RenderProxyBox {
  /// Draws [painter] on a screen with [devicePixelRatio].
  RenderMacOsXPaint({
    required this._devicePixelRatio,
    required this._textDirection,
    this._isLit = true,
    this._isDark = false,
    this._painter,
    this._foregroundPainter,
    this._minSize = Size.zero,
    this._repaint,
  });

  /// How many device pixels a logical one has.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsLayout();
  }

  /// The text direction, which says where the start side is.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// Whether gels have their colour.
  bool get isLit => _isLit;
  bool _isLit;
  set isLit(bool value) {
    if (value == _isLit) return;
    _isLit = value;
    markNeedsPaint();
  }

  /// Whether it is for dark mode.
  bool get isDark => _isDark;
  bool _isDark;
  set isDark(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    markNeedsPaint();
  }

  /// Draws behind the child.
  MacOsXPainter? get painter => _painter;
  MacOsXPainter? _painter;
  set painter(MacOsXPainter? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Draws over the child.
  MacOsXPainter? get foregroundPainter => _foregroundPainter;
  MacOsXPainter? _foregroundPainter;
  set foregroundPainter(MacOsXPainter? value) {
    _foregroundPainter = value;
    markNeedsPaint();
  }

  /// The smallest size.
  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsLayout();
  }

  /// Draws again when this notifies, such as an animation.
  Listenable? get repaint => _repaint;
  Listenable? _repaint;
  set repaint(Listenable? value) {
    if (value == _repaint) return;
    if (attached) _repaint?.removeListener(markNeedsPaint);
    _repaint = value;
    if (attached) _repaint?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _repaint?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _repaint?.removeListener(markNeedsPaint);
    super.detach();
  }

  // Up to a whole device pixel; a hair over one doesn't count.
  double _up(double value) => value.isFinite
      ? (value * _devicePixelRatio - 1e-4).ceil() / _devicePixelRatio
      : value;

  BoxConstraints _inner(BoxConstraints constraints) => constraints.enforce(
    BoxConstraints(
      minWidth: math.min(_up(_minSize.width), constraints.maxWidth),
      minHeight: math.min(_up(_minSize.height), constraints.maxHeight),
    ),
  );

  Size _sized(BoxConstraints constraints, Size? child) => child == null
      ? _inner(constraints).smallest
      : constraints.constrain(Size(_up(child.width), _up(child.height)));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sized(constraints, child?.getDryLayout(_inner(constraints)));

  @override
  void performLayout() {
    child?.layout(_inner(constraints), parentUsesSize: true);
    size = _sized(constraints, child?.size);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _up(math.max(_minSize.width, super.computeMinIntrinsicWidth(height)));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _up(math.max(_minSize.width, super.computeMaxIntrinsicWidth(height)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _up(math.max(_minSize.height, super.computeMinIntrinsicHeight(width)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _up(math.max(_minSize.height, super.computeMaxIntrinsicHeight(width)));

  void _draw(Canvas canvas, Offset offset, MacOsXPainter painter) {
    final corner = offset + macOsXToPixels(this, _devicePixelRatio);
    canvas
      ..save()
      ..translate(corner.dx, corner.dy);
    if (_textDirection == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    painter(
      MacOsXCanvas(
        canvas,
        size,
        devicePixelRatio: _devicePixelRatio,
        textDirection: _textDirection,
        isLit: _isLit,
        isDark: _isDark,
      ),
    );
    canvas.restore();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final back = _painter, front = _foregroundPainter;
    if (back != null) _draw(context.canvas, offset, back);
    final child = this.child;
    if (child != null) context.paintChild(child, offset);
    if (front != null) _draw(context.canvas, offset, front);
  }
}

/// How far the corner of [box] is from the nearest whole device pixel of the
/// window, so that lines stay sharp while they scroll.
Offset macOsXToPixels(RenderBox box, double devicePixelRatio) {
  final corner = MatrixUtils.transformPoint(
    box.getTransformTo(null),
    Offset.zero,
  );
  double whole(double value) {
    final pixels = value * devicePixelRatio;
    return (pixels.roundToDouble() - pixels) / devicePixelRatio;
  }

  return Offset(whole(corner.dx), whole(corner.dy));
}
