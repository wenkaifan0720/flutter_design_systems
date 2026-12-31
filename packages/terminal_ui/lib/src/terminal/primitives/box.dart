/// Paints the lines, brackets, blocks and dots of the components.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart' show ColoredBox, DecoratedBox, Widget;

import '../box_set.dart';
import '../brackets.dart';
import '../cursor.dart';
import '../progress_glyphs.dart';
import '../grid.dart';
import 'frame_edge.dart';
import 'style_slots.dart';

/// A gap in the line of a frame for a text, in pixels from the left.
typedef TermGap = ({double start, double end});

/// The distance between the two lines of a double line.
double termDoubleGap(TermGrid grid, double stroke) =>
    math.max(stroke * 2 + 1, grid.cellWidth / 3);

/// The radius of a rounded corner.
double termFrameRadius(TermGrid grid) =>
    math.min(grid.cellWidth, grid.lineHeight) / 2;

/// The background of a frame, as far as its line.
Widget termFrameBackground(
  Color color, {
  required bool rounded,
  required TermGrid grid,
  required double inset,
  ShapeBorder? outline,
}) => outline != null
    ? DecoratedBox(
        decoration: ShapeDecoration(
          color: color,
          shape: termConcentric(outline, grid.cellWidth / 2 - inset),
        ),
      )
    : rounded
    ? DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(
            termFrameRadius(grid) + math.max(0, grid.cellWidth / 2 - inset),
          ),
        ),
      )
    : ColoredBox(color: color);

/// Paints a frame with gaps for its texts. Its line is single or double.
class TermFramePainter extends CustomPainter {
  /// A frame in [color].
  const TermFramePainter({
    required this.grid,
    required this.color,
    required this.stroke,
    this.doubled = 0,
    this.topGaps = const [],
    this.topGapsEndInset,
    this.topEndGaps = const [],
    this.bottomGaps = const [],
    this.bottomGapsEndInset,
    this.bottomEndGaps = const [],
    this.fill,
    this.textBackground,
    this.shadow,
    this.textDirection = TextDirection.ltr,
    this.box = TermBoxSet.light,
    this.glyphStyle,
    this.outline,
    this.shadows,
  });

  /// How its lines are drawn.
  final TermBoxSet box;

  /// The text style for lines of characters; null takes the device's monospaced
  /// font.
  final TextStyle? glyphStyle;

  /// Whether its corners are round.
  bool get rounded => box.isRounded;

  /// The text direction.
  final TextDirection textDirection;

  /// The grid.
  final TermGrid grid;

  /// The colour of the line.
  final Color color;

  /// The width of the line.
  final double stroke;

  /// 0 for a single line, 1 for a double one.
  final double doubled;

  /// The gaps at the top, from the start.
  final List<TermGap> topGaps;

  /// How near [topGaps] may come to the end; null has no limit.
  final double? topGapsEndInset;

  /// The gaps at the top, from the end.
  final List<TermGap> topEndGaps;

  /// The gaps at the bottom, from the start.
  final List<TermGap> bottomGaps;

  /// How near [bottomGaps] may come to the end; null has no limit.
  final double? bottomGapsEndInset;

  /// The gaps at the bottom, from the end.
  final List<TermGap> bottomEndGaps;

  /// The colour inside the frame; null for none.
  final Color? fill;

  /// The colour behind the texts in the line, outside the frame; null takes
  /// [fill].
  final Color? textBackground;

  /// The colour of the shadow; null for none.
  final Color? shadow;

  /// The outline that the style gives, in place of [box]; null for none.
  final ShapeBorder? outline;

  /// The shadows that the style gives, in place of [shadow].
  final List<BoxShadow>? shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final mid = Rect.fromLTRB(
      cw / 2,
      lh / 2,
      size.width - cw / 2,
      size.height - lh / 2,
    );
    // A doubled set stands doubled at rest; a set of glyphs has no pair.
    final pair = box.glyphs != null
        ? 0.0
        : box.line == TermBoxLine.doubled
        ? 1.0
        : doubled.clamp(0.0, 1.0);
    final half = termDoubleGap(grid, stroke) / 2 * pair;
    // Each line of the pair on whole pixels, each way.
    final dx = termFrameStep(mid.left, half, stroke);
    final dy = termFrameStep(mid.top, half, stroke);
    // The frame's outer edge: the fill and the shade stop at the line, so
    // the frame never stands on a slab wider than itself, over the lines
    // and words beside it.
    final outer = Rect.fromLTRB(
      mid.left - dx - stroke / 2,
      mid.top - dy - stroke / 2,
      mid.right + dx + stroke / 2,
      mid.bottom + dy + stroke / 2,
    );
    final w = size.width;
    List<TermGap> placed(List<TermGap> gaps) => [
      for (final g in gaps)
        if (textDirection == TextDirection.rtl)
          (start: w - g.end, end: w - g.start)
        else
          g,
    ];
    final top = [
      ...placed([
        for (final g in topGaps)
          topGapsEndInset == null
              ? g
              : (start: g.start, end: math.min(g.end, w - topGapsEndInset!)),
      ]),
      for (final g in topEndGaps)
        if (textDirection == TextDirection.rtl)
          g
        else
          (start: w - g.end, end: w - g.start),
    ];
    final bottom = [
      ...placed([
        for (final g in bottomGaps)
          bottomGapsEndInset == null
              ? g
              : (start: g.start, end: math.min(g.end, w - bottomGapsEndInset!)),
      ]),
      for (final g in bottomEndGaps)
        if (textDirection == TextDirection.rtl)
          g
        else
          (start: w - g.end, end: w - g.start),
    ];
    if (outline != null) {
      _outline(canvas, size, mid, pair * half, dx, dy, top, bottom);
      return;
    }
    if (fill != null && textBackground != null) {
      // Past the line, the words' cells stand on the ground beside the
      // frame: they blank what is under them, with no tab of the pane's
      // own ground standing out past its line.
      final beside = Paint()..color = textBackground!;
      for (final g in top) {
        canvas.drawRect(Rect.fromLTRB(g.start, 0, g.end, outer.top), beside);
      }
      for (final g in bottom) {
        canvas.drawRect(
          Rect.fromLTRB(g.start, outer.bottom, g.end, size.height),
          beside,
        );
      }
    }
    if (shadows != null) {
      final r = rounded
          ? termFrameRadius(grid) + math.min(dx, dy) + stroke / 2
          : 0.0;
      termPaintShadows(
        canvas,
        Path()..addRRect(RRect.fromRectAndRadius(outer, Radius.circular(r))),
        shadows!,
      );
    } else if (shadow != null) {
      final s = Paint()..color = shadow!;
      canvas
        ..drawRect(
          Rect.fromLTRB(
            outer.right,
            outer.top + lh / 2,
            outer.right + cw,
            outer.bottom + lh / 2,
          ),
          s,
        )
        ..drawRect(
          Rect.fromLTRB(
            outer.left + cw,
            outer.bottom,
            outer.right,
            outer.bottom + lh / 2,
          ),
          s,
        );
    }
    final radius = rounded ? termFrameRadius(grid) : 0.0;
    if (fill != null) {
      if (rounded) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            outer,
            Radius.circular(radius + math.min(dx, dy) + stroke / 2),
          ),
          Paint()..color = fill!,
        );
      } else {
        canvas.drawRect(outer, Paint()..color = fill!);
      }
    }
    if (fill != null && textBackground == null) {
      // The words cut into the line stand on the ground a whole cell tall,
      // as a terminal's cells do, over whatever is under their half past
      // the line.
      final ground = Paint()..color = fill!;
      for (final g in top) {
        canvas.drawRect(Rect.fromLTRB(g.start, 0, g.end, lh), ground);
      }
      for (final g in bottom) {
        canvas.drawRect(
          Rect.fromLTRB(g.start, size.height - lh, g.end, size.height),
          ground,
        );
      }
    }
    final glyphs = box.glyphs;
    if (glyphs != null) {
      termPaintBoxGlyphs(
        canvas,
        size,
        grid,
        glyphs,
        termGridStyle(glyphStyle, grid).copyWith(color: color),
        top: top,
        bottom: bottom,
      );
    } else if (half < 0.01) {
      _rect(canvas, mid, top, bottom, radius);
    } else {
      _rect(
        canvas,
        Rect.fromLTRB(
          mid.left - dx,
          mid.top - dy,
          mid.right + dx,
          mid.bottom + dy,
        ),
        top,
        bottom,
        rounded ? radius + math.min(dx, dy) : 0,
      );
      _rect(
        canvas,
        Rect.fromLTRB(
          mid.left + dx,
          mid.top + dy,
          mid.right - dx,
          mid.bottom - dy,
        ),
        top,
        bottom,
        rounded ? math.max(0, radius - math.min(dx, dy)) : 0,
      );
    }
  }

  /// Paints the frame along [outline].
  void _outline(
    Canvas canvas,
    Size size,
    Rect mid,
    double half,
    double dx,
    double dy,
    List<TermGap> top,
    List<TermGap> bottom,
  ) {
    final lh = grid.lineHeight;
    final shape = outline!;
    final out = math.max(dx, dy) + stroke / 2;
    final edge = termOutlinePath(shape, mid, textDirection, by: out);
    if (fill != null && textBackground != null) {
      final beside = Paint()..color = textBackground!;
      for (final g in top) {
        canvas.drawRect(
          Rect.fromLTRB(g.start, 0, g.end, mid.top - out),
          beside,
        );
      }
      for (final g in bottom) {
        canvas.drawRect(
          Rect.fromLTRB(g.start, mid.bottom + out, g.end, size.height),
          beside,
        );
      }
    }
    if (shadows != null) {
      termPaintShadows(canvas, edge, shadows!);
    } else if (shadow != null) {
      final shade = edge.shift(Offset(grid.cellWidth, lh / 2));
      canvas.drawPath(
        fill == null
            ? Path.combine(PathOperation.difference, shade, edge)
            : shade,
        Paint()..color = shadow!,
      );
    }
    if (fill != null) {
      canvas.drawPath(edge, Paint()..color = fill!);
      if (textBackground == null) {
        final ground = Paint()..color = fill!;
        for (final g in top) {
          canvas.drawRect(Rect.fromLTRB(g.start, 0, g.end, lh), ground);
        }
        for (final g in bottom) {
          canvas.drawRect(
            Rect.fromLTRB(g.start, size.height - lh, g.end, size.height),
            ground,
          );
        }
      }
    }
    if (stroke <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    // Everything but the gaps as one even-odd path (a Path.combine
    // difference comes back without its holes on the web), the gaps merged
    // first, as two that overlapped would cut their overlap back in.
    final keep = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(out + 1));
    for (final g in _merged(top)) {
      keep.addRect(Rect.fromLTRB(g.start, 0, g.end, lh));
    }
    for (final g in _merged(bottom)) {
      keep.addRect(
        Rect.fromLTRB(g.start, size.height - lh, g.end, size.height),
      );
    }
    canvas.save();
    if (top.isNotEmpty || bottom.isNotEmpty) canvas.clipPath(keep);
    for (final d in half < 0.01 ? const [0.0] : [-half, half]) {
      final path = termOutlinePath(shape, mid, textDirection, by: -d);
      canvas.drawPath(
        box.line == TermBoxLine.dashed ? termDashed(path, grid) : path,
        paint,
      );
    }
    canvas.restore();
  }

  // [gaps] along the line, each run of gaps that overlap or touch as one.
  static List<TermGap> _merged(List<TermGap> gaps) {
    final merged = <TermGap>[];
    for (final g in [...gaps]..sort((a, b) => a.start.compareTo(b.start))) {
      if (merged.isNotEmpty && g.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add((start: last.start, end: math.max(last.end, g.end)));
      } else {
        merged.add(g);
      }
    }
    return merged;
  }

  void _rect(
    Canvas canvas,
    Rect r,
    List<TermGap> topGaps,
    List<TermGap> bottomGaps, [
    double radius = 0,
  ]) {
    final dashes = box.line == TermBoxLine.dashed ? grid : null;
    final k = math.min(radius, math.min(r.width, r.height) / 2);
    // A square corner belongs to the upright lines, which stand on whole
    // pixels, so that no two overlap and none shows a seam.
    final reach = k > 0 ? 0.0 : stroke / 2;
    void line(Offset from, Offset to) =>
        _paintLine(canvas, from, to, color, stroke, dashes: dashes);
    for (final (y, gaps) in [(r.top, topGaps), (r.bottom, bottomGaps)]) {
      final from = r.left + k + reach;
      final to = r.right - k - reach;
      for (final run in _between(from, to, gaps)) {
        line(Offset(run.start, y), Offset(run.end, y));
      }
    }
    for (final x in [r.left, r.right]) {
      line(Offset(x, r.top + k - reach), Offset(x, r.bottom - k + reach));
    }
    if (k <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    // The arcs, each a quarter turn on its corner cell's middle.
    for (final (x, y, from) in [
      (r.left + k, r.top + k, math.pi),
      (r.right - k, r.top + k, -math.pi / 2),
      (r.right - k, r.bottom - k, 0.0),
      (r.left + k, r.bottom - k, math.pi / 2),
    ]) {
      final circle = Rect.fromCircle(center: Offset(x, y), radius: k);
      for (final p in _pieces(k * math.pi / 2, dashes)) {
        canvas.drawArc(
          circle,
          from + p.start / k,
          (p.end - p.start) / k,
          false,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(TermFramePainter old) =>
      old.grid != grid ||
      old.color != color ||
      old.stroke != stroke ||
      old.doubled != doubled ||
      old.fill != fill ||
      old.textBackground != textBackground ||
      old.shadow != shadow ||
      old.box != box ||
      old.glyphStyle != glyphStyle ||
      old.rounded != rounded ||
      old.textDirection != textDirection ||
      old.outline != outline ||
      !listEquals(old.shadows, shadows) ||
      !_sameGaps(old.topGaps, topGaps) ||
      !_sameGaps(old.topEndGaps, topEndGaps) ||
      old.topGapsEndInset != topGapsEndInset ||
      old.bottomGapsEndInset != bottomGapsEndInset ||
      !_sameGaps(old.bottomGaps, bottomGaps) ||
      !_sameGaps(old.bottomEndGaps, bottomEndGaps);

  static bool _sameGaps(List<TermGap> a, List<TermGap> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Paints a horizontal or a vertical line, with [gaps].
class TermRulePainter extends CustomPainter {
  /// A line in [color].
  const TermRulePainter({
    required this.color,
    required this.stroke,
    this.gaps = const [],
    this.doubled = 0,
    this.gap = 3,
    this.box = TermBoxSet.light,
    this.grid,
    this.glyphStyle,
    this.axis = Axis.horizontal,
  });

  /// The colour of the line.
  final Color color;

  /// The width of the line.
  final double stroke;

  /// The gaps in it.
  final List<TermGap> gaps;

  /// 0 for a single line, 1 for a double one.
  final double doubled;

  /// The distance between the two lines of a double line.
  final double gap;

  /// How the line is drawn.
  final TermBoxSet box;

  /// The grid for lines of characters and for dashes.
  final TermGrid? grid;

  /// The text style for lines of characters.
  final TextStyle? glyphStyle;

  /// Its direction.
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final glyphs = box.glyphs;
    final g = grid;
    final across = axis == Axis.horizontal;
    final sorted = [...gaps]..sort((a, b) => a.start.compareTo(b.start));
    if (glyphs != null && g != null) {
      final text = TextPainter(
        text: TextSpan(
          text: across ? glyphs.horizontal : glyphs.vertical,
          style: termGridStyle(glyphStyle, g).copyWith(color: color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final step = across ? g.cellWidth : g.lineHeight;
      final length = across ? size.width : size.height;
      for (var i = 0; (i + 1) * step <= length + 0.5; i++) {
        final from = i * step;
        if (sorted.any(
          (s) => s.start < from + step - 0.5 && s.end > from + 0.5,
        )) {
          continue;
        }
        text.paint(
          canvas,
          across
              ? Offset(
                  from + (step - text.width) / 2,
                  (size.height - text.height) / 2,
                )
              : Offset(
                  (size.width - text.width) / 2,
                  from + (step - text.height) / 2,
                ),
        );
      }
      text.dispose();
      return;
    }
    final mid = (across ? size.height : size.width) / 2;
    final length = across ? size.width : size.height;
    final pair = box.line == TermBoxLine.doubled
        ? 1.0
        : doubled.clamp(0.0, 1.0);
    final half = gap / 2 * pair;
    Offset at(double along, double beside) =>
        across ? Offset(along, beside) : Offset(beside, along);
    for (final d in half < 0.01 ? const [0.0] : [-half, half]) {
      for (final run in _between(0, length, gaps)) {
        _paintLine(
          canvas,
          at(run.start, mid + d),
          at(run.end, mid + d),
          color,
          stroke,
          dashes: box.line == TermBoxLine.dashed ? g : null,
        );
      }
    }
  }

  @override
  bool shouldRepaint(TermRulePainter old) =>
      old.color != color ||
      old.stroke != stroke ||
      old.doubled != doubled ||
      old.gap != gap ||
      old.box != box ||
      old.grid != grid ||
      old.glyphStyle != glyphStyle ||
      old.axis != axis ||
      !TermFramePainter._sameGaps(old.gaps, gaps);
}

/// The text style for characters on [grid], in the device's monospaced font.
TextStyle termGlyphStyle(TermGrid grid) => TextStyle(
  fontFamily: 'monospace',
  fontSize: grid.fontSize,
  height: grid.heightFactor,
  leadingDistribution: TextLeadingDistribution.even,
);

/// [style] at the size of [grid], which grows with the device's text size.
TextStyle termGridStyle(TextStyle? style, TermGrid grid) => style == null
    ? termGlyphStyle(grid)
    : style.copyWith(fontSize: grid.fontSize, height: grid.heightFactor);

// What is left of a line from [from] to [to] with [gaps] cut out.
List<TermGap> _between(double from, double to, List<TermGap> gaps) {
  final left = <TermGap>[];
  var x = from;
  for (final gap in [...gaps]..sort((a, b) => a.start.compareTo(b.start))) {
    final end = math.min(gap.start, to);
    if (end > x) left.add((start: x, end: end));
    x = math.max(x, gap.end);
  }
  if (x < to) left.add((start: x, end: to));
  return left;
}

// The pieces a line [length] long is drawn in: the whole of it, or its
// [dashes] on their grid, two to a cell, as `╌` draws them.
List<TermGap> _pieces(double length, TermGrid? dashes) {
  if (dashes == null) return [(start: 0, end: length)];
  final period = dashes.cellWidth / 2;
  return [
    for (var d = 0.0; d < length; d += period)
      (start: d, end: math.min(d + period * 0.6, length)),
  ];
}

// Draws a level or an upright line, each piece of it a rectangle. A browser
// draws lines gathered in one path on the processor, again in every frame.
void _paintLine(
  Canvas canvas,
  Offset from,
  Offset to,
  Color color,
  double stroke, {
  TermGrid? dashes,
}) {
  final paint = Paint()..color = color;
  final across = from.dy == to.dy;
  final length = across ? to.dx - from.dx : to.dy - from.dy;
  if (length <= 0) return;
  for (final p in _pieces(length, dashes)) {
    canvas.drawRect(
      across
          ? Rect.fromLTRB(
              from.dx + p.start,
              from.dy - stroke / 2,
              from.dx + p.end,
              from.dy + stroke / 2,
            )
          : Rect.fromLTRB(
              from.dx - stroke / 2,
              from.dy + p.start,
              from.dx + stroke / 2,
              from.dy + p.end,
            ),
      paint,
    );
  }
}

/// [path] as a dashed line.
Path termDashed(Path path, TermGrid grid) {
  final out = Path();
  for (final metric in path.computeMetrics()) {
    for (final p in _pieces(metric.length, grid)) {
      out.addPath(metric.extractPath(p.start, p.end), Offset.zero);
    }
  }
  return out;
}

/// Paints a frame of characters.
void termPaintBoxGlyphs(
  Canvas canvas,
  Size size,
  TermGrid grid,
  TermBoxGlyphs glyphs,
  TextStyle style, {
  List<TermGap> top = const [],
  List<TermGap> bottom = const [],
}) {
  final cw = grid.cellWidth;
  final lh = grid.lineHeight;
  final cols = (size.width / cw + 0.01).floor();
  final lines = size.height / lh;
  if (cols < 2 || lines + 0.01 < 2) return;
  // The child and border labels use the actual height, which can include
  // part of a line. Keep the corners on the first and last line and space
  // the side glyphs evenly between them.
  final rows = lines.round();
  final rowStep = (size.height - lh) / (rows - 1);
  TextPainter set(String s) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final corner = set(glyphs.corner);
  final along = set(glyphs.horizontal);
  final down = set(glyphs.vertical);
  void at(TextPainter p, int col, int row) => p.paint(
    canvas,
    Offset(col * cw + (cw - p.width) / 2, row * rowStep + (lh - p.height) / 2),
  );
  bool cut(List<TermGap> gaps, int col) =>
      gaps.any((g) => g.start < (col + 1) * cw - 0.5 && g.end > col * cw + 0.5);
  for (final (c, r) in [
    (0, 0),
    (cols - 1, 0),
    (0, rows - 1),
    (cols - 1, rows - 1),
  ]) {
    at(corner, c, r);
  }
  for (var c = 1; c < cols - 1; c++) {
    if (!cut(top, c)) at(along, c, 0);
    if (!cut(bottom, c)) at(along, c, rows - 1);
  }
  for (var r = 1; r < rows - 1; r++) {
    at(down, 0, r);
    at(down, cols - 1, r);
  }
  corner.dispose();
  along.dispose();
  down.dispose();
}

/// Paints the brackets around a control, with its background and its focus.
class TermBracketPainter extends CustomPainter {
  /// Brackets in [color].
  const TermBracketPainter({
    required this.grid,
    required this.color,
    required this.stroke,
    this.doubled = 0,
    this.fill,
    this.fillAmount = 1,
    this.brackets = TermBrackets.square,
    this.glyphStyle,
    this.cursorShape = TermCursorShape.block,
    this.cursor = 0,
    this.cursorColor,
    this.knockout,
    this.hollow = false,
    this.spansHeight = false,
    this.stemAt = 0.55,
    this.outline,
    this.textDirection = TextDirection.ltr,
  });

  /// The outline that the style gives, in place of the brackets; null for none.
  final ShapeBorder? outline;

  /// The text direction.
  final TextDirection textDirection;

  /// Where the bracket's vertical line is in its cell, from 0 to 1.
  final double stemAt;

  /// Whether everything is as high as the control, and not one line high.
  final bool spansHeight;

  /// How far the focus has arrived, from 0 to 1.
  final double cursor;

  /// The colour of the focus; null paints none.
  final Color? cursorColor;

  /// The colour of the brackets on [cursorColor].
  final Color? knockout;

  /// Whether the focus is only drawn in the first and the last cell, for a
  /// control that has a background.
  final bool hollow;

  /// The grid.
  final TermGrid grid;

  /// The colour of the brackets.
  final Color color;

  /// The width of the line.
  final double stroke;

  /// 0 for a single line, 1 for a double one.
  final double doubled;

  /// The background between the brackets; null for none.
  final Color? fill;

  /// How much of [fill] is shown, from 0 to 1.
  final double fillAmount;

  /// The kind of brackets.
  final TermBrackets brackets;

  /// How the focus is drawn.
  final TermCursorShape cursorShape;

  /// The text style for brackets that are characters; null takes the device's
  /// monospaced font.
  final TextStyle? glyphStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final cy = size.height / 2;
    final height = math.min(grid.fontSize * 1.2, lh);
    final span = spansHeight ? math.max(size.height, lh) : lh;
    final c = cursorColor == null ? 0.0 : cursor.clamp(0.0, 1.0);
    if (c > 0) {
      termPaintCursor(
        canvas,
        Rect.fromLTRB(0, cy - span / 2, size.width, cy + span / 2),
        cursorColor!,
        c,
        cw,
        hollow: hollow,
        shape: cursorShape,
        width: math.max(2, stroke * 2),
      );
    }
    // The outline's box: where the brackets stand, as tall as they reach.
    final reach = (height + span - lh) / 2;
    final face = Rect.fromLTRB(
      cw * stemAt,
      cy - reach,
      size.width - cw * stemAt,
      cy + reach,
    );
    final shape = outline;
    if (shape != null) {
      canvas
        ..save()
        ..clipPath(termOutlinePath(shape, face, textDirection, by: stroke / 2));
    }
    if (fill != null && fillAmount > 0) {
      final amount = fillAmount.clamp(0.0, 1.0);
      final full = shape != null
          ? Rect.fromLTRB(face.left, cy - span / 2, face.right, cy + span / 2)
          : Rect.fromLTRB(cw, cy - span / 2, size.width - cw, cy + span / 2);
      final inner = Rect.fromCenter(
        center: full.center,
        width: full.width,
        height: ui.lerpDouble(height * 0.5, full.height, amount)!,
      );
      final shown = hollow && cursorShape == TermCursorShape.block
          ? 1 - c
          : 1.0;
      canvas.drawRect(
        inner,
        Paint()
          ..color = fill!.withValues(
            alpha: fill!.a * math.min(1, amount * 2) * shown,
          ),
      );
    }
    final paint = Paint()
      ..color = c > 0 && knockout != null
          ? Color.lerp(
              color,
              cursorShape == TermCursorShape.block ? knockout : cursorColor,
              c,
            )!
          : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.miter;
    if (shape != null) {
      canvas.restore();
      if (stroke <= 0) return;
      final half = termDoubleGap(grid, stroke) / 2 * doubled.clamp(0, 1);
      for (final d in half < 0.01 ? const [0.0] : [-half, half]) {
        canvas.drawPath(
          termOutlinePath(shape, face, textDirection, by: -d),
          paint,
        );
      }
      return;
    }
    if (brackets.isNone) return;
    final open = brackets.open;
    if (open != null) {
      final style = termGridStyle(
        glyphStyle,
        grid,
      ).copyWith(color: paint.color);
      for (final (s, left) in [
        (open, 0.0),
        (brackets.close!, size.width - cw),
      ]) {
        final text = TextPainter(
          text: TextSpan(text: s, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(
          canvas,
          Offset(left + (cw - text.width) / 2, cy - text.height / 2),
        );
        text.dispose();
      }
      return;
    }
    final half = termDoubleGap(grid, stroke) / 2 * doubled.clamp(0, 1);
    final offsets = half < 0.01 ? const [0.0] : [-half, half];
    final arm = cw * 0.32;
    // How far each bracket's ink reaches in from its stem: a square's arms end
    // square, an angle's and an arc's ends carry half the line past them.
    final inward = brackets.isAngle
        ? arm + stroke / 2
        : brackets.isRound
        ? _roundWidth(arm) * (1 - math.cos(math.pi * 0.38)) + stroke / 2
        : arm;
    // The stems stand where [stemAt] puts them, or further out when the ink
    // would come within [_clear] of the words' cells, where a fill runs: the
    // brackets frame a fill evenly, with ground between, on both sides.
    final stem = math.max(
      0.0,
      math.min(cw * stemAt, cw - _clear - inward - half),
    );
    for (final d in offsets) {
      // d < 0 is the outer line: further out and taller.
      final h = (height + span - lh) / 2 - d;
      _pair(
        canvas,
        paint,
        Offset(stem + d, cy),
        Offset(size.width - stem - d, cy),
        h,
        arm,
      );
    }
  }

  /// The distance between a bracket and the background.
  static const double _clear = 0.75;

  /// How wide a round bracket is.
  static double _roundWidth(double arm) => arm * 2.2;

  void _pair(
    Canvas canvas,
    Paint paint,
    Offset left,
    Offset right,
    double h,
    double arm,
  ) {
    if (brackets.isAngle) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(left.dx + arm, left.dy - h)
            ..lineTo(left.dx, left.dy)
            ..lineTo(left.dx + arm, left.dy + h),
          paint,
        )
        ..drawPath(
          Path()
            ..moveTo(right.dx - arm, right.dy - h)
            ..lineTo(right.dx, right.dy)
            ..lineTo(right.dx - arm, right.dy + h),
          paint,
        );
      return;
    }
    switch (brackets.isRound) {
      case false:
        canvas
          ..drawPath(
            Path()
              ..moveTo(left.dx + arm, left.dy - h)
              ..lineTo(left.dx, left.dy - h)
              ..lineTo(left.dx, left.dy + h)
              ..lineTo(left.dx + arm, left.dy + h),
            paint,
          )
          ..drawPath(
            Path()
              ..moveTo(right.dx - arm, right.dy - h)
              ..lineTo(right.dx, right.dy - h)
              ..lineTo(right.dx, right.dy + h)
              ..lineTo(right.dx - arm, right.dy + h),
            paint,
          );
      case true:
        final w = _roundWidth(arm);
        canvas
          ..drawArc(
            Rect.fromLTRB(left.dx, left.dy - h, left.dx + w * 2, left.dy + h),
            math.pi * 0.62,
            math.pi * 0.76,
            false,
            paint,
          )
          ..drawArc(
            Rect.fromLTRB(
              right.dx - w * 2,
              right.dy - h,
              right.dx,
              right.dy + h,
            ),
            -math.pi * 0.38,
            math.pi * 0.76,
            false,
            paint,
          );
    }
  }

  @override
  bool shouldRepaint(TermBracketPainter old) =>
      old.grid != grid ||
      old.color != color ||
      old.stroke != stroke ||
      old.doubled != doubled ||
      old.fill != fill ||
      old.fillAmount != fillAmount ||
      old.brackets != brackets ||
      old.glyphStyle != glyphStyle ||
      old.cursorShape != cursorShape ||
      old.cursor != cursor ||
      old.cursorColor != cursorColor ||
      old.knockout != knockout ||
      old.hollow != hollow ||
      old.spansHeight != spansHeight ||
      old.stemAt != stemAt ||
      old.outline != outline ||
      old.textDirection != textDirection;
}

/// Paints the focus over [band].
void termPaintCursor(
  Canvas canvas,
  Rect band,
  Color color,
  double amount,
  double cellWidth, {
  bool hollow = false,
  TermCursorShape shape = TermCursorShape.block,
  double width = 2,
}) {
  final a = amount.clamp(0.0, 1.0);
  if (a <= 0) return;
  final paint = Paint()..color = color.withValues(alpha: color.a * a);
  if (shape != TermCursorShape.block) {
    termPaintCursorShape(canvas, band, shape, paint, width: width);
    return;
  }
  if (!hollow || band.width <= cellWidth * 2) {
    canvas.drawRect(band, paint);
    return;
  }
  canvas
    ..drawRect(
      Rect.fromLTWH(band.left, band.top, cellWidth, band.height),
      paint,
    )
    ..drawRect(
      Rect.fromLTRB(band.right - cellWidth, band.top, band.right, band.bottom),
      paint,
    );
}

/// Paints the focus on a control without brackets, such as a row or a tab.
class TermCursorPainter extends CustomPainter {
  /// The focus on a control.
  const TermCursorPainter({
    required this.grid,
    required this.amount,
    required this.color,
    required this.knockout,
    required this.stroke,
    this.hollow = false,
    this.brackets = TermBrackets.square,
    this.glyphStyle,
    this.shape = TermCursorShape.block,
  });

  /// How the focus is drawn.
  final TermCursorShape shape;

  /// The kind of brackets.
  final TermBrackets brackets;

  /// The text style for brackets that are characters.
  final TextStyle? glyphStyle;

  /// The grid.
  final TermGrid grid;

  /// How far the focus has arrived, from 0 to 1.
  final double amount;

  /// The colour of the focus.
  final Color color;

  /// The colour of the brackets on it.
  final Color knockout;

  /// The width of the line.
  final double stroke;

  /// Whether the control has a background already.
  final bool hollow;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0) return;
    final width = math.max(2.0, stroke * 2);
    final cells = Offset.zero & size;
    termPaintCursor(
      canvas,
      // On a fill a bar, a line and an outline stand its width inside: at its
      // edge they would only make it smaller.
      hollow && shape != TermCursorShape.block ? cells.deflate(width) : cells,
      color,
      a,
      grid.cellWidth,
      hollow: hollow,
      shape: shape,
      width: width,
    );
    final lh = math.min(grid.lineHeight, size.height);
    canvas.save();
    canvas.translate(0, (size.height - lh) / 2);
    TermBracketPainter(
      brackets: brackets,
      glyphStyle: glyphStyle,
      grid: grid,
      color: shape == TermCursorShape.block
          ? knockout.withValues(alpha: knockout.a * a)
          : color.withValues(alpha: color.a * a),
      stroke: stroke,
    ).paint(canvas, Size(size.width, lh));
    canvas.restore();
  }

  @override
  bool shouldRepaint(TermCursorPainter old) =>
      old.grid != grid ||
      old.amount != amount ||
      old.color != color ||
      old.knockout != knockout ||
      old.stroke != stroke ||
      old.hollow != hollow ||
      old.brackets != brackets ||
      old.glyphStyle != glyphStyle ||
      old.shape != shape;
}

/// Paints a character in the middle of a cell.
void termPaintGlyphCell(
  Canvas canvas,
  Rect cell,
  String glyph,
  Color color,
  TermGrid grid, {
  TextStyle? style,
}) {
  final runes = glyph.runes.toList();
  if (runes.length == 1 && runes.first >= 0x2800 && runes.first <= 0x28FF) {
    canvas.save();
    canvas.translate(cell.left, cell.top);
    TermBraillePainter(
      grid: grid,
      bits: runes.first - 0x2800,
      color: color,
    ).paint(canvas, cell.size);
    canvas.restore();
    return;
  }
  final text = TextPainter(
    text: TextSpan(
      text: glyph,
      style: (style ?? termGlyphStyle(grid)).copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  text.paint(
    canvas,
    Offset(cell.center.dx - text.width / 2, cell.center.dy - text.height / 2),
  );
  text.dispose();
}

/// Paints a cell of braille dots.
class TermBraillePainter extends CustomPainter {
  /// The dots in [bits].
  const TermBraillePainter({
    required this.grid,
    required this.bits,
    required this.color,
  });

  /// The grid.
  final TermGrid grid;

  /// Which of the eight dots are shown, in the order of Unicode.
  final int bits;

  /// The colour of the dots.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final fs = grid.fontSize;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final dx = cw * 0.22;
    final dy = fs * 0.22;
    final r = math.max(1.0, cw * 0.11);
    final paint = Paint()..color = color;
    // Dot n's column and row, in Unicode's numbering.
    const places = [
      (0, 0),
      (0, 1),
      (0, 2),
      (1, 0),
      (1, 1),
      (1, 2),
      (0, 3),
      (1, 3),
    ];
    for (var i = 0; i < 8; i++) {
      if (bits & (1 << i) == 0) continue;
      final (col, row) = places[i];
      canvas.drawCircle(
        Offset(cx + (col == 0 ? -dx : dx), cy + (row - 1.5) * dy),
        r,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(TermBraillePainter old) =>
      old.bits != bits || old.color != color || old.grid != grid;
}

/// Paints a progress bar of blocks.
class TermBlocksPainter extends CustomPainter {
  /// A bar filled to [value].
  const TermBlocksPainter({
    required this.grid,
    required this.value,
    required this.color,
    required this.track,
    this.textDirection = TextDirection.ltr,
    this.glyphs = TermBarGlyphs.blocks,
    this.glyphStyle,
  });

  /// How the bar is drawn.
  final TermBarGlyphs glyphs;

  /// The text style for a bar of characters; null takes the device's monospaced
  /// font.
  final TextStyle? glyphStyle;

  /// The grid.
  final TermGrid grid;

  /// How full it is, from 0 to 1.
  final double value;

  /// The colour of what is filled.
  final Color color;

  /// The colour of the rest.
  final Color track;

  /// The text direction.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (!glyphs.isPainted) {
      termPaintBarGlyphs(
        canvas,
        size,
        grid,
        glyphs,
        value: value,
        color: color,
        track: track,
        style: termGridStyle(glyphStyle, grid),
        rtl: textDirection == TextDirection.rtl,
      );
      return;
    }
    final cw = grid.cellWidth;
    final h = grid.fontSize;
    // The blocks stand on whole pixels, as a terminal's block glyphs do: an
    // edge astride two pixels would paint one of them at part strength, a
    // soft line along the bar (a quarter block's end at 38.25).
    final top = ((size.height - h) / 2).roundToDouble();
    final bottom = ((size.height + h) / 2).roundToDouble();
    final eighths = (size.width / cw * 8 * value.clamp(0, 1)).round();
    final reach = eighths * cw / 8;
    final rtl = textDirection == TextDirection.rtl;
    final cells = (size.width / cw + 1e-6).floor();
    final dot = Paint()..color = track;
    final radius = grid.fontSize / 15 * 1.5;
    // The blocks' end, on its whole pixel, from the bar's start.
    final end = eighths > 0
        ? (rtl
              ? size.width - math.max(0, (size.width - reach).roundToDouble())
              : math.min(size.width, reach.roundToDouble()))
        : 0.0;
    // A dot for each cell the blocks leave empty (by the eighths, not the
    // pixel the blocks end on), a cell's pitch apart, the first one gap
    // between two dots past the blocks' end. On the cells' middles a dot
    // after a part block stood up to a cell and a half from it, and one after
    // a whole block half a gap.
    final gap = cw - 2 * radius;
    final left = cells - (eighths / 8).ceil();
    for (var i = 0; i < left; i++) {
      final x = end + gap + radius + cw * i;
      canvas.drawCircle(
        Offset(rtl ? size.width - x : x, size.height / 2),
        radius,
        dot,
      );
    }
    if (eighths > 0) {
      canvas.drawRect(
        rtl
            ? Rect.fromLTRB(size.width - end, top, size.width, bottom)
            : Rect.fromLTRB(0, top, end, bottom),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(TermBlocksPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.grid != grid ||
      old.textDirection != textDirection ||
      old.glyphs != glyphs ||
      old.glyphStyle != glyphStyle;
}

/// Paints a progress bar of characters. If [lit] is given, those cells are
/// filled.
void termPaintBarGlyphs(
  Canvas canvas,
  Size size,
  TermGrid grid,
  TermBarGlyphs glyphs, {
  double value = 0,
  required Color color,
  required Color track,
  TextStyle? style,
  bool rtl = false,
  (int, int)? lit,
}) {
  final cw = grid.cellWidth;
  final cells = (size.width / cw + 1e-6).floor();
  final units = glyphs.partials.length + 1;
  final total = (value.clamp(0.0, 1.0) * cells * units).round();
  final whole = total ~/ units;
  final part = total % units;
  for (var i = 0; i < cells; i++) {
    final String glyph;
    final bool on;
    if (lit != null) {
      on = i >= lit.$1 && i < lit.$1 + lit.$2;
      glyph = on ? glyphs.full! : glyphs.empty!;
    } else if (i < whole) {
      on = true;
      glyph = glyphs.full!;
    } else if (i == whole && part > 0) {
      on = true;
      glyph = glyphs.partials[part - 1];
    } else {
      on = false;
      glyph = glyphs.empty!;
    }
    final left = rtl ? size.width - cw * (i + 1) : cw * i;
    termPaintGlyphCell(
      canvas,
      Rect.fromLTWH(left, 0, cw, size.height),
      glyph,
      on ? color : track,
      grid,
      style: style,
    );
  }
}
