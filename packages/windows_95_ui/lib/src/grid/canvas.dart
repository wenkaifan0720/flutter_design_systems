import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import 'dot_origin.dart';
import 'grid.dart';

/// A picture given as rows of text. `#` is a pixel, anything else is empty.
///
/// ```dart
/// final arrow = Win95Bitmap(const ['#######', '.#####.', '..###..', '...#...']);
/// ```
///
/// {@category Grid}
@immutable
class Win95Bitmap {
  /// A picture drawn by [rows].
  Win95Bitmap(List<String> rows)
    : width = rows.isEmpty ? 0 : rows.first.length,
      height = rows.length,
      runs = _runs(rows, '#');

  const Win95Bitmap._(this.width, this.height, this.runs);

  /// Several pictures in one drawing, one for each letter in [rows].
  static Map<String, Win95Bitmap> layers(List<String> rows) => {
    for (final letter in {...rows.join().split('')}..remove('.'))
      letter: Win95Bitmap._(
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

/// The lines round a surface that make it look raised or sunk. The light comes
/// from the top at the start side.
///
/// {@category Grid}
enum Win95Edge {
  /// A raised button.
  button,

  /// A window, a menu, or a button inside a field or a scroll bar.
  window,

  /// Something sunk to write or choose in, such as a field, a list or a
  /// checkbox.
  field,

  /// Something sunk by one line, such as a part of a status bar.
  status,

  /// Something raised by one line, such as a button of a tool bar under the
  /// pointer.
  tool,

  /// A small raised button while it is pressed, such as the one that closes a
  /// window.
  pressed,
}

/// Draws rectangles, edges, dots and pictures in whole pixels, with sharp edges.
///
/// A pixel is one square of [grid]. Positions are from the top at the start side,
/// so that a drawing is the other way round where the text runs from right to
/// left.
///
/// {@category Grid}
class Win95Canvas {
  /// Draws on [canvas] from [origin], in an area of [width] by [height] pixels.
  Win95Canvas(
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
  final Win95Grid grid;

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  /// The text direction, which says where the start side is.
  final TextDirection textDirection;

  /// The column of [origin] in the control that this is a part of, so that the
  /// dots of its pieces fit together; 0 when it is the whole control.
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

  /// Draws [edge] round an area, or round all of it when [area] is null.
  void edge(Win95Edge edge, Win95Colors colors, {Win95Area? area}) {
    final (:x, :y, :w, :h) = area ?? (x: 0, y: 0, w: width, h: height);
    final c = colors;
    final (light, innerLight, innerShade, shade) = switch (edge) {
      Win95Edge.button => (c.light, c.innerLight, c.shadow, c.darkShadow),
      Win95Edge.window => (c.innerLight, c.light, c.shadow, c.darkShadow),
      Win95Edge.field => (c.shadow, c.darkShadow, c.innerLight, c.light),
      Win95Edge.status => (c.shadow, null, null, c.light),
      Win95Edge.tool => (c.light, null, null, c.shadow),
      Win95Edge.pressed => (c.darkShadow, c.shadow, c.innerLight, c.light),
    };
    rect(x, y, w - 1, 1, light);
    rect(x, y + 1, 1, h - 2, light);
    rect(x, y + h - 1, w, 1, shade);
    rect(x + w - 1, y, 1, h - 1, shade);
    if (innerLight != null) {
      rect(x + 1, y + 1, w - 3, 1, innerLight);
      rect(x + 1, y + 2, 1, h - 4, innerLight);
    }
    if (innerShade != null) {
      rect(x + 1, y + h - 2, w - 2, 1, innerShade);
      rect(x + w - 2, y + 1, 1, h - 3, innerShade);
    }
  }

  /// Draws a dotted line round an area, as round what has the focus. Every
  /// second pixel is a dot, with [between] in the others. The first pixel of a
  /// control isn't one.
  void dots(int x, int y, int w, int h, Color color, [Color? between]) {
    void dot(int px, int py) {
      final ink = (column + px + row + py).isOdd ? color : between;
      if (ink != null) rect(px, py, 1, 1, ink);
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

  /// Fills an area with dots: every second pixel is [color], with [between] in
  /// the others, as on the track of a scroll bar. The first pixel of a control
  /// is [between].
  void chequer(int x, int y, int w, int h, Color color, Color between) {
    rect(x, y, w, h, between);
    if (w <= 0 || h <= 0) return;
    final u = grid.unit;
    final rtl = textDirection == TextDirection.rtl;
    final left = rtl ? width - x - w : x;
    final start = column + (rtl ? width - 1 - left : left) + row + y;
    final key = (w, h, start.isOdd, u);
    final nets = _nets.remove(key) ?? _net(w, h, start, u);
    _nets[key] = nets;
    canvas
      ..save()
      ..translate(origin.dx + left * u, origin.dy + y * u);
    for (final net in nets) {
      canvas.drawVertices(net, BlendMode.src, _paint..color = color);
    }
    canvas.restore();
    if (_nets.length > 32) {
      for (final net in _nets.remove(_nets.keys.first)!) {
        net.dispose();
      }
    }
  }

  // The dots of the areas drawn last, by their size, their first dot and how large
  // a pixel is: while a page scrolls, each frame draws the same ones.
  static final Map<(int, int, bool, double), List<ui.Vertices>> _nets = {};

  static List<ui.Vertices> _net(int w, int h, int start, double u) {
    final nets = <ui.Vertices>[];
    final corners = <double>[];
    final order = <int>[];
    void draw() {
      if (order.isEmpty) return;
      nets.add(
        ui.Vertices.raw(
          VertexMode.triangles,
          Float32List.fromList(corners),
          indices: Uint16List.fromList(order),
        ),
      );
      corners.clear();
      order.clear();
    }

    for (var j = 0; j < h; j++) {
      final top = j * u;
      final first = (start + j).isOdd ? 0 : 1;
      for (var i = first; i < w; i += 2) {
        final at = corners.length ~/ 2, start = i * u;
        corners.addAll([
          start, top, start + u, top, //
          start, top + u, start + u, top + u,
        ]);
        order.addAll([at, at + 1, at + 2, at + 1, at + 3, at + 2]);
        // An index has 16 bits.
        if (corners.length > 0xFF00) draw();
      }
    }
    draw();
    return nets;
  }

  /// Draws [bitmap] at [x], [y] in [color], [times] as large. It isn't turned
  /// round where the text runs from right to left, unless [directional].
  void bitmap(
    Win95Bitmap bitmap,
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

/// An area of a [Win95Canvas], in pixels.
///
/// {@category Grid}
typedef Win95Area = ({int x, int y, int w, int h});

/// Draws on a [Win95Canvas].
typedef Win95PainterCallback = void Function(Win95Canvas canvas);

/// Draws in pixels behind its child ([painter]) or over it
/// ([foregroundPainter]).
///
/// It is [size] pixels large; when [size] is null, it is as large as its
/// child, rounded up to whole pixels.
///
/// ```dart
/// Win95Paint(
///   painter: (canvas) => canvas.edge(Win95Edge.field, colors),
///   child: const SizedBox(width: 120, height: 40),
/// )
/// ```
///
/// {@category Grid}
class Win95Paint extends SingleChildRenderObjectWidget {
  /// Draws [painter] behind [child] and [foregroundPainter] over it.
  const Win95Paint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.size,
    this.minSize,
    this.repaint,
    super.child,
  });

  /// Draws behind the child.
  final Win95PainterCallback? painter;

  /// Draws over the child.
  final Win95PainterCallback? foregroundPainter;

  /// The width and height in pixels; null takes the size of the child.
  final (int, int)? size;

  /// The smallest width and height in pixels, when [size] is null.
  final (int, int)? minSize;

  /// Draws again when this notifies, such as an animation.
  final Listenable? repaint;

  @override
  RenderWin95Paint createRenderObject(BuildContext context) => RenderWin95Paint(
    grid: Win95Grid.of(context),
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    control: Win95DotOrigin.maybeOf(context),
    painter: painter,
    foregroundPainter: foregroundPainter,
    size: size,
    minSize: minSize,
    repaint: repaint,
  );

  @override
  void updateRenderObject(BuildContext context, RenderWin95Paint renderObject) {
    renderObject
      ..grid = Win95Grid.of(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..control = Win95DotOrigin.maybeOf(context)
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..fixedSize = size
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// The render object of a [Win95Paint].
///
/// {@category Grid}
class RenderWin95Paint extends RenderProxyBox {
  /// Draws [painter] on [grid].
  RenderWin95Paint({
    required Win95Grid grid,
    required TextDirection textDirection,
    this._control,
    Win95PainterCallback? painter,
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
  Win95Grid get grid => _grid;
  Win95Grid _grid;
  set grid(Win95Grid value) {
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
  Win95PainterCallback? get painter => _painter;
  Win95PainterCallback? _painter;
  set painter(Win95PainterCallback? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Draws over the child.
  Win95PainterCallback? get foregroundPainter => _foregroundPainter;
  Win95PainterCallback? _foregroundPainter;
  set foregroundPainter(Win95PainterCallback? value) {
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

  Win95Canvas _canvas(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final delta = _grid.snap(global);
    final (column, row) = _place();
    return Win95Canvas(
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
      ..add(DiagnosticsProperty<Win95Grid>('grid', _grid))
      ..add(
        DiagnosticsProperty<(int, int)?>(
          'fixedSize',
          _fixedSize,
          defaultValue: null,
        ),
      );
  }
}
