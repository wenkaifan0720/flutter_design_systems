import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'grid.dart';
import 'shape.dart';

/// The 4 x 4 ordered-dither (Bayer) thresholds, 0 to 15.
///
/// {@category Grid}
const List<List<int>> pixelBayer4 = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

// Tiles by (level, colour). Cleared, not disposed, when full: a picture that
// still draws an old tile keeps its own reference.
final Map<(int, int), ui.Image> _tiles = {};

/// Disposes the dither tiles Pixel keeps between frames. Tests that track
/// leaks call it after each test (`tearDown(debugPixelDisposeTiles)`); an
/// app never needs it.
@visibleForTesting
void debugPixelDisposeTiles() {
  for (final image in _tiles.values) {
    image.dispose();
  }
  _tiles.clear();
}

ui.Image _tile(int level, Color ink) {
  final key = (level, ink.toARGB32());
  final hit = _tiles[key];
  if (hit != null) return hit;
  if (_tiles.length > 256) _tiles.clear();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()
    ..color = ink
    ..isAntiAlias = false;
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < 4; x++) {
      if (pixelBayer4[y][x] < level) {
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
      }
    }
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(4, 4);
  picture.dispose();
  return _tiles[key] = image;
}

/// A one-colour bitmap: rows of `#` (ink) and anything else (clear), one
/// character an art pixel.
///
/// ```dart
/// final arrow = PixelBitmap(const ['#..', '##.', '###', '##.', '#..']);
/// ```
///
/// {@category Grid}
@immutable
class PixelBitmap {
  /// The bitmap drawn by [rows].
  PixelBitmap(List<String> rows)
    : width = rows.isEmpty ? 0 : rows.first.length,
      height = rows.length,
      runs = _runs(rows);

  /// Its width in art pixels.
  final int width;

  /// Its height in art pixels.
  final int height;

  /// Its ink as rectangles (x, y, width, height).
  final List<(int, int, int, int)> runs;

  static List<(int, int, int, int)> _runs(List<String> rows) {
    final s = PixelRuns(rows.length);
    for (var y = 0; y < rows.length; y++) {
      final r = rows[y];
      var x = 0;
      while (x < r.length) {
        if (r[x] == '#') {
          final x0 = x;
          while (x < r.length && r[x] == '#') {
            x++;
          }
          s.add(y, x0, x);
        } else {
          x++;
        }
      }
    }
    return s.rects();
  }
}

/// Draws in whole art pixels from an origin on the art grid: rectangles,
/// shapes, runs, ordered dither and bitmaps, every one without anti-aliasing.
///
/// [width] and [height] are the box's size in art pixels. Coordinates run
/// from the top left; [startRect] measures from the start edge, so a right
/// to left box mirrors it.
///
/// {@category Grid}
class PixelCanvas {
  /// A canvas over [canvas] from [origin], [width] by [height] art pixels.
  PixelCanvas(
    this.canvas,
    this.origin,
    this.grid, {
    required this.width,
    required this.height,
    this.textDirection = TextDirection.ltr,
    this.gridX = 0,
    this.gridY = 0,
  });

  /// The canvas painted on.
  final Canvas canvas;

  /// The top left of art pixel (0, 0), on the art grid.
  final Offset origin;

  /// The art grid.
  final PixelGrid grid;

  /// The box's width in art pixels.
  final int width;

  /// The box's height in art pixels.
  final int height;

  /// The box's text direction: right to left mirrors start and end.
  final TextDirection textDirection;

  /// The origin's column on the view's art grid, which keeps dither patterns
  /// in phase from box to box.
  final int gridX;

  /// The origin's row on the view's art grid.
  final int gridY;

  /// Whether start is the right.
  bool get rtl => textDirection == TextDirection.rtl;

  final Paint _paint = Paint()..isAntiAlias = false;

  Rect _rect(int x, int y, int w, int h) {
    final u = grid.unit;
    return Rect.fromLTWH(origin.dx + x * u, origin.dy + y * u, w * u, h * u);
  }

  /// Fills [w] by [h] art pixels at [x], [y] with [color].
  void rect(int x, int y, int w, int h, Color color) {
    if (w <= 0 || h <= 0 || color.a == 0) return;
    _paint
      ..color = color
      ..shader = null;
    canvas.drawRect(_rect(x, y, w, h), _paint);
  }

  /// [rect], with [x] measured from the start edge.
  void startRect(int x, int y, int w, int h, Color color) =>
      rect(rtl ? width - x - w : x, y, w, h, color);

  /// Fills [runs] with [color], moved by [dx], [dy].
  void runs(PixelRuns runs, Color color, {int dx = 0, int dy = 0}) {
    if (color.a == 0) return;
    for (final (x, y, w, h) in runs.rects()) {
      rect(x + dx, y + dy, w, h, color);
    }
  }

  /// Fills [shape] with [color], moved by [dx], [dy].
  void shape(PixelShape shape, Color color, {int dx = 0, int dy = 0}) =>
      runs(shape.fill(), color, dx: dx, dy: dy);

  /// Ordered dither: [ink] on [level] of every 16 art pixels of the rect, in
  /// the Bayer order, in phase with the view's grid.
  void dither(int x, int y, int w, int h, Color ink, int level) {
    if (level <= 0 || w <= 0 || h <= 0 || ink.a == 0) return;
    if (level >= 16) return rect(x, y, w, h, ink);
    final u = grid.unit;
    final ox = origin.dx - (gridX & 3) * u, oy = origin.dy - (gridY & 3) * u;
    final matrix = Matrix4.identity()
      ..translateByDouble(ox, oy, 0, 1)
      ..scaleByDouble(u, u, 1, 1);
    _paint
      ..color = const Color(0xFFFFFFFF)
      ..shader = ui.ImageShader(
        _tile(level, ink),
        TileMode.repeated,
        TileMode.repeated,
        matrix.storage,
        filterQuality: FilterQuality.none,
      );
    canvas.drawRect(_rect(x, y, w, h), _paint);
    _paint.shader = null;
  }

  /// [dither] inside [shape], moved by [dx], [dy].
  void ditherShape(
    PixelShape shape,
    Color ink,
    int level, {
    int dx = 0,
    int dy = 0,
  }) {
    if (level <= 0) return;
    if (level >= 16) return this.shape(shape, ink, dx: dx, dy: dy);
    final path = Path();
    for (final (x, y, w, h) in shape.fill().rects()) {
      path.addRect(_rect(x + dx, y + dy, w, h));
    }
    canvas
      ..save()
      ..clipPath(path, doAntiAlias: false);
    dither(dx, dy, shape.width, shape.height, ink, level);
    canvas.restore();
  }

  /// Draws [bitmap] at [x], [y] in [color], each bit [scale] art pixels,
  /// mirrored when [mirror].
  void bitmap(
    PixelBitmap bitmap,
    int x,
    int y,
    Color color, {
    int scale = 1,
    bool mirror = false,
  }) {
    for (final (bx, by, bw, bh) in bitmap.runs) {
      final xx = mirror ? bitmap.width - bx - bw : bx;
      rect(x + xx * scale, y + by * scale, bw * scale, bh * scale, color);
    }
  }
}

/// Paints on a [PixelCanvas].
typedef PixelPainterCallback = void Function(PixelCanvas canvas);

/// Paints in art pixels behind its child ([painter]) and over it
/// ([foregroundPainter]), from an origin moved onto the art grid.
///
/// With [size] it is that many art pixels; else it takes its child's size
/// made up to whole art pixels, at least [minSize]. [repaint] repaints it
/// when it changes.
///
/// ```dart
/// PixelPaint(
///   size: (12, 12),
///   painter: (canvas) => canvas.shape(PixelShape.box(12, 12, PixelCorners.small), face),
/// )
/// ```
///
/// {@category Grid}
class PixelPaint extends SingleChildRenderObjectWidget {
  /// Paints [painter] and [foregroundPainter] round [child].
  const PixelPaint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.size,
    this.minSize,
    this.repaint,
    super.child,
  });

  /// Paints behind the child.
  final PixelPainterCallback? painter;

  /// Paints over the child.
  final PixelPainterCallback? foregroundPainter;

  /// Its size in art pixels (width, height); null to take the child's.
  final (int, int)? size;

  /// The least size in art pixels when it takes its child's.
  final (int, int)? minSize;

  /// Repaints when it notifies.
  final Listenable? repaint;

  @override
  RenderPixelPaint createRenderObject(BuildContext context) => RenderPixelPaint(
    grid: PixelGrid.of(context),
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    painter: painter,
    foregroundPainter: foregroundPainter,
    size: size,
    minSize: minSize,
    repaint: repaint,
  );

  @override
  void updateRenderObject(BuildContext context, RenderPixelPaint renderObject) {
    renderObject
      ..grid = PixelGrid.of(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..artSize = size
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// [PixelPaint]'s render object.
///
/// {@category Grid}
class RenderPixelPaint extends RenderProxyBox {
  /// Paints [painter] and [_foregroundPainter] on [grid].
  RenderPixelPaint({
    required PixelGrid grid,
    required TextDirection textDirection,
    PixelPainterCallback? painter,
    this._foregroundPainter,
    (int, int)? size,
    (int, int)? minSize,
    Listenable? repaint,
  }) : _grid = grid, // ignore: prefer_initializing_formals, public names.
       _textDirection = textDirection, // ignore: prefer_initializing_formals
       _painter = painter, // ignore: prefer_initializing_formals
       _artSize = size,
       _minSize = minSize, // ignore: prefer_initializing_formals
       _repaint = repaint; // ignore: prefer_initializing_formals

  /// The art grid.
  PixelGrid get grid => _grid;
  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  /// The text direction the painters draw in.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// Paints behind the child.
  PixelPainterCallback? get painter => _painter;
  PixelPainterCallback? _painter;
  set painter(PixelPainterCallback? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Paints over the child.
  PixelPainterCallback? get foregroundPainter => _foregroundPainter;
  PixelPainterCallback? _foregroundPainter;
  set foregroundPainter(PixelPainterCallback? value) {
    _foregroundPainter = value;
    markNeedsPaint();
  }

  /// The size in art pixels, or null to take the child's.
  (int, int)? get artSize => _artSize;
  (int, int)? _artSize;
  set artSize((int, int)? value) {
    if (value == _artSize) return;
    _artSize = value;
    markNeedsLayout();
  }

  /// The least size in art pixels.
  (int, int)? get minSize => _minSize;
  (int, int)? _minSize;
  set minSize((int, int)? value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsLayout();
  }

  /// Repaints when it notifies.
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
        minWidth: math.min(_grid.art(least.$1), constraints.maxWidth),
        minHeight: math.min(_grid.art(least.$2), constraints.maxHeight),
      ),
    );
  }

  Size _sized(BoxConstraints constraints, Size? child) {
    final fixed = _artSize;
    if (fixed != null) {
      return constraints.constrain(
        Size(_grid.art(fixed.$1), _grid.art(fixed.$2)),
      );
    }
    if (child == null) return _inner(constraints).smallest;
    return constraints.constrain(
      Size(_grid.ceilExtent(child.width), _grid.ceilExtent(child.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fixed = _artSize;
    if (fixed != null) return _sized(constraints, null);
    final c = child;
    return _sized(constraints, c?.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final fixed = _artSize;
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
  double computeMinIntrinsicWidth(double height) => _artSize != null
      ? _grid.art(_artSize!.$1)
      : _up(super.computeMinIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMaxIntrinsicWidth(double height) => _artSize != null
      ? _grid.art(_artSize!.$1)
      : _up(super.computeMaxIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMinIntrinsicHeight(double width) => _artSize != null
      ? _grid.art(_artSize!.$2)
      : _up(super.computeMinIntrinsicHeight(width), _minSize?.$2);

  @override
  double computeMaxIntrinsicHeight(double width) => _artSize != null
      ? _grid.art(_artSize!.$2)
      : _up(super.computeMaxIntrinsicHeight(width), _minSize?.$2);

  @override
  bool hitTestSelf(Offset position) => child == null && _artSize != null;

  PixelCanvas _canvas(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final delta = _grid.snap(global);
    final ap = _grid.devicePixels;
    final dpr = _grid.devicePixelRatio;
    return PixelCanvas(
      context.canvas,
      offset + delta,
      _grid,
      width: _grid.round(size.width),
      height: _grid.round(size.height),
      textDirection: _textDirection,
      gridX: (((global.dx * dpr) / ap).round()),
      gridY: (((global.dy * dpr) / ap).round()),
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
      ..add(DiagnosticsProperty<PixelGrid>('grid', _grid))
      ..add(
        DiagnosticsProperty<(int, int)?>(
          'artSize',
          _artSize,
          defaultValue: null,
        ),
      );
  }
}
