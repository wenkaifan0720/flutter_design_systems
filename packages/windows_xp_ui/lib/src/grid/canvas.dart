import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'dot_origin.dart';
import 'grid.dart';
import 'surface.dart';

/// A picture given as rows of text. `#` is a pixel, anything else is empty.
///
/// ```dart
/// final arrow = WinXpBitmap(const ['#######', '.#####.', '..###..', '...#...']);
/// ```
///
/// {@category Grid}
@immutable
class WinXpBitmap {
  /// A picture drawn by [rows].
  WinXpBitmap(List<String> rows)
    : width = rows.isEmpty ? 0 : rows.first.length,
      height = rows.length,
      runs = _runs(rows, '#');

  const WinXpBitmap._(this.width, this.height, this.runs);

  /// Several pictures in one drawing, one for each letter in [rows].
  static Map<String, WinXpBitmap> layers(List<String> rows) => {
    for (final letter in {...rows.join().split('')}..remove('.'))
      letter: WinXpBitmap._(
        rows.first.length,
        rows.length,
        _runs(rows, letter),
      ),
  };

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  /// The pixels as rectangles: x, y, width and height.
  final List<(int, int, int, int)> runs;

  static List<(int, int, int, int)> _runs(List<String> rows, String letter) => [
    for (final (y, row) in rows.indexed)
      for (var x = 0; x < row.length; x++)
        if (row[x] == letter && (x == 0 || row[x - 1] != letter))
          (x, y, _run(row, x, letter), 1),
  ];

  static int _run(String row, int from, String letter) {
    var end = from;
    while (end < row.length && row[end] == letter) {
      end++;
    }
    return end - from;
  }
}

/// Draws rectangles, surfaces, dots and pictures in whole pixels.
///
/// A pixel is one square of [grid]. Positions are from the top at the start side,
/// so that a drawing is the other way round where the text runs from right to
/// left.
///
/// {@category Grid}
class WinXpCanvas {
  /// Draws on [canvas] from [origin], in an area of [width] by [height] pixels.
  WinXpCanvas(
    this.canvas,
    this.origin,
    this.grid, {
    required this.width,
    required this.height,
    this.textDirection = TextDirection.ltr,
    this.column = 0,
    this.row = 0,
  });

  /// The canvas it draws on.
  final Canvas canvas;

  /// The position of its top left corner. It must be on a whole device pixel.
  final Offset origin;

  /// The grid.
  final WinXpGrid grid;

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  /// The text direction, which says where the start side is.
  final TextDirection textDirection;

  /// The column of [origin] in the control that this is a part of, so that the
  /// dots of its parts fit together; 0 when it is the whole control.
  final int column;

  /// The row of [origin] in that control.
  final int row;

  final Paint _paint = Paint()..isAntiAlias = false;

  /// Fills [w] by [h] pixels at [x], [y] with [color].
  void rect(int x, int y, int w, int h, Color color) {
    if (w <= 0 || h <= 0 || color.a == 0) return;
    final u = grid.unit;
    final left = textDirection == TextDirection.rtl ? width - x - w : x;
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + left * u, origin.dy + y * u, w * u, h * u),
      _paint..color = color,
    );
  }

  /// Draws a line of one pixel round an area.
  void outline(int x, int y, int w, int h, Color color) {
    rect(x, y, w, 1, color);
    rect(x, y + h - 1, w, 1, color);
    rect(x, y + 1, 1, h - 2, color);
    rect(x + w - 1, y + 1, 1, h - 2, color);
  }

  /// Draws [surface] in an area, or in all of it when [area] is null. Each of
  /// its pixels is [times] as large, so that the area takes that many times its
  /// width and height. It is turned round where the text runs from right to left,
  /// unless it isn't [directional].
  void surface(
    WinXpSurface surface, {
    WinXpArea? area,
    int times = 1,
    bool directional = true,
  }) {
    final (:x, :y, :w, :h) = area ?? (x: 0, y: 0, w: width, h: height);
    if (w <= 0 || h <= 0) return;
    final rtl = textDirection == TextDirection.rtl;
    final u = grid.unit, steps = grid.devicePixels * times;
    canvas
      ..save()
      ..translate(
        origin.dx + (rtl ? width - x - w * times : x) * u,
        origin.dy + y * u,
      )
      ..scale(u / grid.devicePixels);
    surface.paint(canvas, w, h, steps, _paint, mirrored: rtl && directional);
    canvas.restore();
  }

  /// Draws a dotted line round an area, as round what has the focus: every
  /// second pixel, in the colour that [colorAt] gives for its place.
  void dots(int x, int y, int w, int h, Color Function(int x, int y) colorAt) {
    void dot(int px, int py) {
      if ((column + px + row + py).isOdd) rect(px, py, 1, 1, colorAt(px, py));
    }

    for (var i = 0; i < w; i++) {
      dot(x + i, y);
      dot(x + i, y + h - 1);
    }
    for (var j = 1; j < h - 1; j++) {
      dot(x, y + j);
      dot(x + w - 1, y + j);
    }
  }

  /// Draws [bitmap] at [x], [y] in [color], [times] as large. It isn't turned
  /// round where the text runs from right to left, unless [directional].
  void bitmap(
    WinXpBitmap bitmap,
    int x,
    int y,
    Color color, {
    int times = 1,
    bool directional = false,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    for (final (bx, by, bw, bh) in bitmap.runs) {
      final from = rtl && !directional ? bitmap.width - bx - bw : bx;
      rect(x + from * times, y + by * times, bw * times, bh * times, color);
    }
  }
}

/// An area of a [WinXpCanvas], in pixels.
///
/// {@category Grid}
typedef WinXpArea = ({int x, int y, int w, int h});

/// Draws on a [WinXpCanvas].
typedef WinXpPainterCallback = void Function(WinXpCanvas canvas);

/// Draws in pixels behind its child ([painter]) or over it
/// ([foregroundPainter]).
///
/// It is [size] pixels large; when [size] is null, it is as large as its
/// child, rounded up to whole pixels.
///
/// ```dart
/// WinXpPaint(
///   painter: (canvas) => canvas.outline(0, 0, canvas.width, canvas.height, color),
///   child: const SizedBox(width: 120, height: 40),
/// )
/// ```
///
/// {@category Grid}
class WinXpPaint extends SingleChildRenderObjectWidget {
  /// Draws [painter] behind [child] and [foregroundPainter] over it.
  const WinXpPaint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.size,
    this.minSize,
    this.repaint,
    super.child,
  });

  /// Draws behind the child.
  final WinXpPainterCallback? painter;

  /// Draws over the child.
  final WinXpPainterCallback? foregroundPainter;

  /// The width and height in pixels; null takes the size of the child.
  final (int, int)? size;

  /// The smallest width and height in pixels, when [size] is null.
  final (int, int)? minSize;

  /// Draws again when this notifies, such as an animation.
  final Listenable? repaint;

  @override
  RenderWinXpPaint createRenderObject(BuildContext context) => RenderWinXpPaint(
    grid: WinXpGrid.of(context),
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    control: WinXpDotOrigin.maybeOf(context),
    painter: painter,
    foregroundPainter: foregroundPainter,
    size: size,
    minSize: minSize,
    repaint: repaint,
  );

  @override
  void updateRenderObject(BuildContext context, RenderWinXpPaint renderObject) {
    renderObject
      ..grid = WinXpGrid.of(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..control = WinXpDotOrigin.maybeOf(context)
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..fixedSize = size
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// The render object of a [WinXpPaint].
///
/// {@category Grid}
class RenderWinXpPaint extends RenderProxyBox {
  /// Draws [painter] on [grid].
  RenderWinXpPaint({
    required WinXpGrid grid,
    required TextDirection textDirection,
    this._control,
    WinXpPainterCallback? painter,
    this._foregroundPainter,
    (int, int)? size,
    (int, int)? minSize,
    Listenable? repaint,
  }) : _grid = grid, // ignore: prefer_initializing_formals, public names.
       _textDirection = textDirection, // ignore: prefer_initializing_formals
       _painter = painter, // ignore: prefer_initializing_formals
       _fixedSize = size,
       _minSize = minSize, // ignore: prefer_initializing_formals
       _repaint = repaint; // ignore: prefer_initializing_formals

  /// The grid.
  WinXpGrid get grid => _grid;
  WinXpGrid _grid;
  set grid(WinXpGrid value) {
    if (value == _grid) return;
    _grid = value;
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

  /// The control that this is a part of; null when it is the whole control.
  BuildContext? get control => _control;
  BuildContext? _control;
  set control(BuildContext? value) {
    if (value == _control) return;
    _control = value;
    markNeedsPaint();
  }

  /// Draws behind the child.
  WinXpPainterCallback? get painter => _painter;
  WinXpPainterCallback? _painter;
  set painter(WinXpPainterCallback? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Draws over the child.
  WinXpPainterCallback? get foregroundPainter => _foregroundPainter;
  WinXpPainterCallback? _foregroundPainter;
  set foregroundPainter(WinXpPainterCallback? value) {
    _foregroundPainter = value;
    markNeedsPaint();
  }

  /// The width and height in pixels; null takes the size of the child.
  (int, int)? get fixedSize => _fixedSize;
  (int, int)? _fixedSize;
  set fixedSize((int, int)? value) {
    if (value == _fixedSize) return;
    _fixedSize = value;
    markNeedsLayout();
  }

  /// The smallest width and height in pixels, when [fixedSize] is null.
  (int, int)? get minSize => _minSize;
  (int, int)? _minSize;
  set minSize((int, int)? value) {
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

  BoxConstraints _inner(BoxConstraints constraints) {
    final least = _minSize;
    if (least == null) return constraints;
    return constraints.enforce(
      BoxConstraints(
        minWidth: math.min(_grid.size(least.$1), constraints.maxWidth),
        minHeight: math.min(_grid.size(least.$2), constraints.maxHeight),
      ),
    );
  }

  Size _sized(BoxConstraints constraints, Size? child) {
    final fixed = _fixedSize;
    if (fixed != null) {
      return constraints.constrain(
        Size(_grid.size(fixed.$1), _grid.size(fixed.$2)),
      );
    }
    if (child == null) return _inner(constraints).smallest;
    return constraints.constrain(
      Size(_grid.ceilExtent(child.width), _grid.ceilExtent(child.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fixed = _fixedSize;
    if (fixed != null) return _sized(constraints, null);
    final c = child;
    return _sized(constraints, c?.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final fixed = _fixedSize;
    final c = child;
    if (fixed != null) {
      size = _sized(constraints, null);
      c?.layout(BoxConstraints.tight(size));
      return;
    }
    if (c == null) {
      size = _sized(constraints, null);
      return;
    }
    c.layout(_inner(constraints), parentUsesSize: true);
    size = _sized(constraints, c.size);
  }

  double _up(double value, int? least) {
    final floor = (least ?? 0) * _grid.unit;
    return value.isFinite ? math.max(floor, _grid.ceilExtent(value)) : value;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _fixedSize != null
      ? _grid.size(_fixedSize!.$1)
      : _up(super.computeMinIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMaxIntrinsicWidth(double height) => _fixedSize != null
      ? _grid.size(_fixedSize!.$1)
      : _up(super.computeMaxIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMinIntrinsicHeight(double width) => _fixedSize != null
      ? _grid.size(_fixedSize!.$2)
      : _up(super.computeMinIntrinsicHeight(width), _minSize?.$2);

  @override
  double computeMaxIntrinsicHeight(double width) => _fixedSize != null
      ? _grid.size(_fixedSize!.$2)
      : _up(super.computeMaxIntrinsicHeight(width), _minSize?.$2);

  @override
  bool hitTestSelf(Offset position) => child == null && _fixedSize != null;

  // The control, when this is drawn in it: what it opens in an overlay isn't.
  RenderBox? _controlAround() {
    final control = _control?.findRenderObject();
    if (control is! RenderBox) return null;
    RenderObject? at = parent;
    while (at != null && at != control) {
      at = at.parent;
    }
    return at == null ? null : control;
  }

  // How many pixels this is from the corner of its control at the start side.
  (int, int) _place() {
    final control = _controlAround();
    if (control == null) return (0, 0);
    final at = MatrixUtils.transformPoint(getTransformTo(control), Offset.zero);
    final start = _textDirection == TextDirection.rtl
        ? control.size.width - at.dx - size.width
        : at.dx;
    return (_grid.round(start), _grid.round(at.dy));
  }

  WinXpCanvas _canvas(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final delta = _grid.snap(global);
    final (column, row) = _place();
    return WinXpCanvas(
      context.canvas,
      offset + delta,
      _grid,
      width: _grid.round(size.width),
      height: _grid.round(size.height),
      textDirection: _textDirection,
      column: column,
      row: row,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final back = _painter;
    if (back != null) back(_canvas(context, offset));
    final c = child;
    if (c != null) context.paintChild(c, offset);
    final front = _foregroundPainter;
    if (front != null) front(_canvas(context, offset));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WinXpGrid>('grid', _grid))
      ..add(
        DiagnosticsProperty<(int, int)?>(
          'fixedSize',
          _fixedSize,
          defaultValue: null,
        ),
      );
  }
}
