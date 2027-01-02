import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import 'grid.dart';

/// A small drawing given as rows of letters, each letter a pixel.
///
/// `0` to `f` are the sixteen greys of [MacOs9Colors.shades]. `L`, `B`, `D`,
/// `E`, `H` and `G` are the steps of the accent from light to dark, `F` is the focus,
/// `I` is the text,
/// `O` the text of what is switched off and `P` that of what is pressed. Any
/// other letter is left empty.
///
/// ```dart
/// final arrow = MacOs9Picture(const ['...I...', '..III..', '.IIIII.', 'IIIIIII']);
/// ```
///
/// {@category Grid}
@immutable
class MacOs9Picture {
  /// A picture drawn by [rows].
  MacOs9Picture(List<String> rows)
    : width = rows.isEmpty ? 0 : rows.first.length,
      height = rows.length,
      _areas = _areasOf(rows);

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  // The pixels as areas of one letter.
  final List<(String, int, int, int, int)> _areas;

  static const String _letters = '0123456789abcdefLBDEHGFIOP';

  static List<(String, int, int, int, int)> _areasOf(List<String> rows) {
    final areas = <(String, int, int, int, int)>[];
    final left = [for (final row in rows) row.split('')];
    bool runs(int y, int from, int to, String letter) =>
        left[y].getRange(from, to).every((pixel) => pixel == letter);
    for (var y = 0; y < left.length; y++) {
      for (var x = 0; x < left[y].length; x++) {
        final letter = left[y][x];
        if (!_letters.contains(letter)) continue;
        var end = x + 1;
        while (end < left[y].length && left[y][end] == letter) {
          end++;
        }
        var below = y + 1;
        while (below < left.length && runs(below, x, end, letter)) {
          below++;
        }
        for (var j = y; j < below; j++) {
          left[j].fillRange(x, end, '.');
        }
        areas.add((letter, x, y, end - x, below - y));
      }
    }
    return areas;
  }
}

/// Draws rectangles, outlines and pictures in whole pixels, with sharp edges.
///
/// A pixel is one square of [grid]. Positions are from the top at the start side,
/// so that a drawing is the other way round where the text runs from right to
/// left.
///
/// {@category Grid}
class MacOs9Canvas {
  /// Draws on [canvas] from [origin], in an area of [width] by [height] pixels.
  MacOs9Canvas(
    this.canvas,
    this.origin,
    this.grid, {
    required this.width,
    required this.height,
    this.textDirection = TextDirection.ltr,
  });

  /// The canvas it draws on.
  final Canvas canvas;

  /// The position of its top left corner. It must be on a whole device pixel.
  final Offset origin;

  /// The grid.
  final MacOs9Grid grid;

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  /// The text direction, which says where the start side is.
  final TextDirection textDirection;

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

  /// Draws [picture] at [x], [y] in [colors], or all of it in [color], [times] as
  /// large. It isn't turned round where the text runs from right to left, unless
  /// [directional].
  void picture(
    MacOs9Picture picture,
    int x,
    int y,
    MacOs9Colors colors, {
    Color? color,
    int times = 1,
    bool directional = false,
  }) {
    final turned = !directional && textDirection == TextDirection.rtl;
    for (final (letter, left, top, w, h) in picture._areas) {
      rect(
        x + (turned ? picture.width - left - w : left) * times,
        y + top * times,
        w * times,
        h * times,
        color ?? _colorOf(colors, letter),
      );
    }
  }

  /// Draws [picture] over [w] by [h] pixels at [x], [y]: its [column] and its
  /// [row] fill what it is smaller, and the rest keeps its size.
  void stretch(
    MacOs9Picture picture,
    int x,
    int y,
    int w,
    int h,
    MacOs9Colors colors, {
    required int column,
    required int row,
  }) {
    final wide = w - picture.width, high = h - picture.height;
    int across(int at) => at <= column ? at : at + wide;
    int down(int at) => at <= row ? at : at + high;
    for (final (letter, left, top, pw, ph) in picture._areas) {
      final from = across(left), under = down(top);
      rect(
        x + from,
        y + under,
        across(left + pw) - from,
        down(top + ph) - under,
        _colorOf(colors, letter),
      );
    }
  }

  static Color _colorOf(MacOs9Colors colors, String letter) => switch (letter) {
    'L' => colors.accent.light,
    'B' => colors.accent.base,
    'D' => colors.accent.dark,
    'F' => colors.focus,
    'E' => colors.accent.deep,
    'H' => colors.accent.deeper,
    'G' => colors.accent.deepest,
    'I' => colors.text,
    'O' => colors.disabledText,
    'P' => colors.onPressed,
    _ => colors.shades[int.parse(letter, radix: 16)],
  };
}

/// Draws on a [MacOs9Canvas].
typedef MacOs9PainterCallback = void Function(MacOs9Canvas canvas);

/// Draws in pixels behind its child ([painter]) or over it
/// ([foregroundPainter]).
///
/// It is [size] pixels large; when [size] is null, it is as large as its
/// child, rounded up to whole pixels.
///
/// ```dart
/// MacOs9Paint(
///   painter: (canvas) => canvas.outline(0, 0, 120, 40, colors.shades[0]),
///   child: const SizedBox(width: 120, height: 40),
/// )
/// ```
///
/// {@category Grid}
class MacOs9Paint extends SingleChildRenderObjectWidget {
  /// Draws [painter] behind [child] and [foregroundPainter] over it.
  const MacOs9Paint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.size,
    this.minSize,
    this.repaint,
    super.child,
  });

  /// Draws behind the child.
  final MacOs9PainterCallback? painter;

  /// Draws over the child.
  final MacOs9PainterCallback? foregroundPainter;

  /// The width and height in pixels; null takes the size of the child.
  final (int, int)? size;

  /// The smallest width and height in pixels, when [size] is null.
  final (int, int)? minSize;

  /// Draws again when this notifies, such as an animation.
  final Listenable? repaint;

  @override
  RenderMacOs9Paint createRenderObject(BuildContext context) =>
      RenderMacOs9Paint(
        grid: MacOs9Grid.of(context),
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        painter: painter,
        foregroundPainter: foregroundPainter,
        size: size,
        minSize: minSize,
        repaint: repaint,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMacOs9Paint renderObject,
  ) {
    renderObject
      ..grid = MacOs9Grid.of(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..fixedSize = size
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// The render object of a [MacOs9Paint].
///
/// {@category Grid}
class RenderMacOs9Paint extends RenderProxyBox {
  /// Draws [painter] on [grid].
  RenderMacOs9Paint({
    required MacOs9Grid grid,
    required TextDirection textDirection,
    MacOs9PainterCallback? painter,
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
  MacOs9Grid get grid => _grid;
  MacOs9Grid _grid;
  set grid(MacOs9Grid value) {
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

  /// Draws behind the child.
  MacOs9PainterCallback? get painter => _painter;
  MacOs9PainterCallback? _painter;
  set painter(MacOs9PainterCallback? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Draws over the child.
  MacOs9PainterCallback? get foregroundPainter => _foregroundPainter;
  MacOs9PainterCallback? _foregroundPainter;
  set foregroundPainter(MacOs9PainterCallback? value) {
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

  MacOs9Canvas _canvas(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final delta = _grid.snap(global);
    return MacOs9Canvas(
      context.canvas,
      offset + delta,
      _grid,
      width: _grid.round(size.width),
      height: _grid.round(size.height),
      textDirection: _textDirection,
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
      ..add(DiagnosticsProperty<MacOs9Grid>('grid', _grid))
      ..add(
        DiagnosticsProperty<(int, int)?>(
          'fixedSize',
          _fixedSize,
          defaultValue: null,
        ),
      );
  }
}
