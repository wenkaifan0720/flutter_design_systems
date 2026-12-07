/// Box drawing, painted on the grid: the frames, brackets, shades, braille
/// and blocks a terminal draws with its line-drawing characters. Painted
/// rather than set as glyphs, so the lines join exactly, a single line can
/// split into a double one as focus arrives, and a screen reader never reads
/// them.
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

/// A gap cut into a frame's top or bottom line, where its title or its
/// note stands: from `start` to `end`, in pixels from the frame's left.
typedef TermGap = ({double start, double end});

/// How far apart the two lines of a double line stand at [grid]: about a
/// third of a cell, as a font's `═` draws them.
double termDoubleGap(TermGrid grid, double stroke) =>
    math.max(stroke * 2 + 1, grid.cellWidth / 3);

/// The radius of a rounded frame's corner on [grid], through the middle of
/// its line: half a cell across, as a terminal draws `╭`.
double termFrameRadius(TermGrid grid) =>
    math.min(grid.cellWidth, grid.lineHeight) / 2;

/// The same as [termFrameBackground].
@Deprecated(
  'Use termFrameBackground. This was deprecated in terminal_ui 4.1.0.',
)
Widget termFrameGround(
  Color color, {
  required bool rounded,
  required TermGrid grid,
  required double inset,
  ShapeBorder? outline,
}) => termFrameBackground(
  color,
  rounded: rounded,
  grid: grid,
  inset: inset,
  outline: outline,
);

/// A background in [color] out to a frame's outer edge, [inset] in from the
/// frame's box at its sides: square, or for a [rounded] frame on [grid]
/// with its corners following the arcs.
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

/// Paints a frame through the middle of the outer cells of [size]: a
/// single line, splitting into a double one as [doubled] goes from 0 to 1,
/// with [topGaps] and [bottomGaps] cut out for the text in its borders.
class TermFramePainter extends CustomPainter {
  /// A frame in [color] on [grid].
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
    Color? textBackground,
    @Deprecated('Use textBackground. This was deprecated in terminal_ui 4.1.0.')
    Color? wordGround,
    this.shadow,
    this.textDirection = TextDirection.ltr,
    this.box = TermBoxSet.light,
    this.glyphStyle,
    this.outline,
    this.shadows,
  }) : textBackground = textBackground ?? wordGround;

  /// The box drawing it is drawn in: doubled lines stand doubled at rest,
  /// dashed lines are broken, a set of glyphs is set cell by cell in place
  /// of the lines, rounded corners are arcs. Its weight is in [stroke].
  final TermBoxSet box;

  /// The text a set of [TermBoxSet.glyphs] is set in (its colour is
  /// [color]); null, the grid's size in the platform's monospace.
  final TextStyle? glyphStyle;

  /// Whether its corners are arcs (`╭`, [termFrameRadius]) rather than
  /// square.
  bool get rounded => box.isRounded;

  /// Which edge the gaps are measured from: the start edge.
  final TextDirection textDirection;

  /// The grid the frame is drawn on.
  final TermGrid grid;

  /// The line's colour.
  final Color color;

  /// One line's width.
  final double stroke;

  /// 0: a single line; 1: a double one; between, the line splitting.
  final double doubled;

  /// Where the top line breaks for the title, measured from the start edge.
  final List<TermGap> topGaps;

  /// How near the end edge [topGaps] may reach, or null: a title cut to
  /// the space it has (with an ellipsis) breaks the line only that far.
  final double? topGapsEndInset;

  /// Where the top line breaks for text at its end, measured from the end
  /// edge.
  final List<TermGap> topEndGaps;

  /// Where the bottom line breaks for a note, measured from the start edge.
  final List<TermGap> bottomGaps;

  /// How near the end edge [bottomGaps] may reach, or null.
  final double? bottomGapsEndInset;

  /// Where the bottom line breaks for text at its end, measured from the
  /// end edge.
  final List<TermGap> bottomEndGaps;

  /// The inside of the frame, out to its outer line, and the cells of the
  /// text in its borders, filled before the line, or null.
  final Color? fill;

  /// The background beside the frame (the page's), under the text's cells past
  /// the frame's outer line, or null: [fill] stands under the whole cell.
  ///
  /// With it, the text blank what is under them as a terminal's cells do,
  /// and no tab of [fill] stands out past the line.
  final Color? textBackground;

  /// The same as [textBackground].
  @Deprecated('Use textBackground. This was deprecated in terminal_ui 4.1.0.')
  Color? get wordGround => textBackground;

  /// A shade one cell right and half a line down, as a raised window casts
  /// in a text-mode program, or null.
  final Color? shadow;

  /// The outline an app gives the frame (its style's `shape`,
  /// `borderRadius` or `corners`): drawn through the middle of the outer
  /// cells in place of [box]'s lines and corners, its fill and shade
  /// following it, a double line's two lines concentric. Null: [box]'s
  /// frame.
  final ShapeBorder? outline;

  /// Shadows an app gives the frame (its style's `shadows`), under its
  /// outer edge in place of [shadow]'s cells. Null: [shadow].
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
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;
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
        (glyphStyle ?? termGlyphStyle(grid)).copyWith(color: color),
        top: top,
        bottom: bottom,
      );
    } else if (half < 0.01) {
      _rect(canvas, mid, paint, top, bottom, radius);
    } else {
      _rect(
        canvas,
        Rect.fromLTRB(
          mid.left - dx,
          mid.top - dy,
          mid.right + dx,
          mid.bottom + dy,
        ),
        paint,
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
        paint,
        top,
        bottom,
        rounded ? math.max(0, radius - math.min(dx, dy)) : 0,
      );
    }
  }

  /// The frame along [outline]: the word backgrounds, the shade or [shadows],
  /// the fill out to the line's outer edge, then the line (two concentric
  /// lines at [half] either side when doubled), cut at the gaps.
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
    final gaps = Path();
    for (final g in top) {
      gaps.addRect(Rect.fromLTRB(g.start, 0, g.end, lh));
    }
    for (final g in bottom) {
      gaps.addRect(
        Rect.fromLTRB(g.start, size.height - lh, g.end, size.height),
      );
    }
    canvas.save();
    if (top.isNotEmpty || bottom.isNotEmpty) {
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect((Offset.zero & size).inflate(out + 1)),
          gaps,
        ),
      );
    }
    for (final d in half < 0.01 ? const [0.0] : [-half, half]) {
      final path = termOutlinePath(shape, mid, textDirection, by: -d);
      canvas.drawPath(
        box.line == TermBoxLine.dashed ? termDashed(path, grid) : path,
        paint,
      );
    }
    canvas.restore();
  }

  void _rect(
    Canvas canvas,
    Rect r,
    Paint paint,
    List<TermGap> topGaps,
    List<TermGap> bottomGaps, [
    double radius = 0,
  ]) {
    final path = Path();
    final k = math.min(radius, math.min(r.width, r.height) / 2);
    // Left, bottom and right as one run where nothing breaks them.
    _horizontal(path, r.left + k, r.right - k, r.top, topGaps);
    path
      ..moveTo(r.left, r.top + k)
      ..lineTo(r.left, r.bottom - k);
    path
      ..moveTo(r.right, r.top + k)
      ..lineTo(r.right, r.bottom - k);
    _horizontal(path, r.left + k, r.right - k, r.bottom, bottomGaps);
    if (k > 0) {
      // The arcs, each a quarter turn on its corner cell's middle.
      for (final (x, y, from) in [
        (r.left + k, r.top + k, math.pi),
        (r.right - k, r.top + k, -math.pi / 2),
        (r.right - k, r.bottom - k, 0.0),
        (r.left + k, r.bottom - k, math.pi / 2),
      ]) {
        path.addArc(
          Rect.fromCircle(center: Offset(x, y), radius: k),
          from,
          math.pi / 2,
        );
      }
    }
    canvas.drawPath(
      box.line == TermBoxLine.dashed ? termDashed(path, grid) : path,
      paint,
    );
  }

  void _horizontal(
    Path path,
    double from,
    double to,
    double y,
    List<TermGap> gaps,
  ) {
    final sorted = [...gaps]..sort((a, b) => a.start.compareTo(b.start));
    var x = from;
    for (final gap in sorted) {
      if (gap.start > x) {
        path
          ..moveTo(x, y)
          ..lineTo(math.min(gap.start, to), y);
      }
      x = math.max(x, gap.end);
    }
    if (x < to) {
      path
        ..moveTo(x, y)
        ..lineTo(to, y);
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

/// Paints a rule through the middle of a line, from one end to the other
/// ([axis] horizontal), or down the middle of a column ([axis] vertical),
/// with [gaps] cut out, in [box]'s drawing.
class TermRulePainter extends CustomPainter {
  /// A rule in [color].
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

  /// The line's colour.
  final Color color;

  /// The line's width.
  final double stroke;

  /// Where it breaks.
  final List<TermGap> gaps;

  /// 0 single, 1 double.
  final double doubled;

  /// The distance between the two lines of a double rule.
  final double gap;

  /// The box drawing it is drawn in: doubled stands doubled at rest, dashed
  /// is broken, a set of glyphs is set cell by cell (with [grid]).
  final TermBoxSet box;

  /// The grid a set of glyphs is set on, and a dash measured by; null, the
  /// rule is drawn in lines.
  final TermGrid? grid;

  /// The text a set of glyphs is set in (its colour is [color]).
  final TextStyle? glyphStyle;

  /// Which way it runs.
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
          style: (glyphStyle ?? termGlyphStyle(g)).copyWith(color: color),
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
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke;
    final mid = (across ? size.height : size.width) / 2;
    final length = across ? size.width : size.height;
    final pair = box.line == TermBoxLine.doubled
        ? 1.0
        : doubled.clamp(0.0, 1.0);
    final half = gap / 2 * pair;
    for (final d in half < 0.01 ? const [0.0] : [-half, half]) {
      final path = Path();
      void run(double from, double to) {
        if (across) {
          path
            ..moveTo(from, mid + d)
            ..lineTo(to, mid + d);
        } else {
          path
            ..moveTo(mid + d, from)
            ..lineTo(mid + d, to);
        }
      }

      var x = 0.0;
      for (final s in sorted) {
        if (s.start > x) run(x, s.start);
        x = math.max(x, s.end);
      }
      if (x < length) run(x, length);
      canvas.drawPath(
        box.line == TermBoxLine.dashed && g != null
            ? termDashed(path, g)
            : path,
        paint,
      );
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

/// The text a set of box glyphs is set in on [grid] when none is given:
/// the grid's size and line, in the platform's monospace.
TextStyle termGlyphStyle(TermGrid grid) => TextStyle(
  fontFamily: 'monospace',
  fontSize: grid.fontSize,
  height: grid.heightFactor,
);

/// [path] broken into dashes on [grid]: two to a cell, as `╌` draws them.
Path termDashed(Path path, TermGrid grid) {
  final period = grid.cellWidth / 2;
  final on = period * 0.6;
  final out = Path();
  for (final metric in path.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += period) {
      out.addPath(
        metric.extractPath(d, math.min(d + on, metric.length)),
        Offset.zero,
      );
    }
  }
  return out;
}

/// Sets [glyphs] round the outer cells of [size] on [grid], cell by cell:
/// a corner glyph in each corner cell, the horizontal one along the top and
/// the bottom (none where [top] and [bottom] cut the line for text), the
/// vertical one down the sides.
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

/// Paints a bracket in the first cell and its pair in the last cell of
/// [size], each a single line splitting into a double one as [doubled]
/// goes from 0 to 1. Between them, [fill] covers the inner cells: a press,
/// a selection or a filled button, in inverse video.
///
/// The keyboard's focus is the [cursor]: a block of [cursorColor] over
/// every cell, the brackets taken in and cut out of it in [knockout]. On a
/// part already filled ([hollow]: chosen, or a filled button) the cursor
/// turns it hollow instead: the bracket cells go solid, the fill clears.
class TermBracketPainter extends CustomPainter {
  /// Brackets in [color] round the cells of [size].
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

  /// The outline an app gives the surface (its style's `shape`,
  /// `borderRadius` or `corners`): drawn round the surface in place of the
  /// brackets, the press's fill inside it. Null: [brackets].
  final ShapeBorder? outline;

  /// Which way [outline]'s start and end corners fall.
  final TextDirection textDirection;

  /// Where each bracket's stem stands in its cell, as a share of the cell
  /// from the outer edge. A band whose cells fill beside its brackets (a
  /// toggle group's chosen end) stands it further out, as a `[` glyph
  /// does, so the fill keeps clear of its arms.
  final double stemAt;

  /// Whether the brackets, the fill and the cursor run the whole height
  /// painted, in whole lines (a label on more than one line), rather than
  /// one line about its middle.
  final bool spansHeight;

  /// How far the keyboard's focus has come, 0 to 1.
  final double cursor;

  /// The cursor's colour (the accent); null draws none.
  final Color? cursorColor;

  /// The brackets' colour on the cursor (the text colour text takes on the accent).
  final Color? knockout;

  /// Whether the cursor hollows a filled part rather than covering it.
  final bool hollow;

  /// The grid.
  final TermGrid grid;

  /// The brackets' colour.
  final Color color;

  /// One line's width.
  final double stroke;

  /// 0 single, 1 double.
  final double doubled;

  /// The inverse fill between the brackets, or null.
  final Color? fill;

  /// How much of the fill shows (0 to 1): it grows from the middle line
  /// out to the full line, as a press arrives.
  final double fillAmount;

  /// The pair drawn: square, round, angle, none or characters.
  final TermBrackets brackets;

  /// How the cursor marks the part: a block over its cells (the brackets cut
  /// out of it), or a bar, a line under it or its outline in [cursorColor]
  /// (the brackets in [cursorColor] too).
  final TermCursorShape cursorShape;

  /// The text a pair of [TermBrackets.glyphs] is set in (its colour is the
  /// brackets'); null, the grid's size in the platform's monospace.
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
      final style = (glyphStyle ?? termGlyphStyle(grid)).copyWith(
        color: paint.color,
      );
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

  /// The background kept between a bracket's colour and the text's cells (where a
  /// fill runs), in logical pixels.
  static const double _clear = 0.75;

  /// The half-width of a round bracket's ellipse for arms of [arm].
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

/// The cursor over [band]: a block of [color] over every cell, [amount] of
/// the way in; [hollow], the band's first and last [cellWidth] only, as the
/// cursor stands on a part already in inverse video.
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

/// The cursor on a part with no brackets of its own (a row, a tab, a
/// choice in a group): the block of [termPaintCursor] over [size], and in
/// its first and last cells a pair of brackets one line tall cut out of it
/// in [knockout], the cursor's own edges, so the block never reads as a
/// chosen part's inverse video.
class TermCursorPainter extends CustomPainter {
  /// The cursor over a part [amount] focused.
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

  /// How it marks the cells: a block (the brackets cut out of it), a bar, a
  /// line under them or their outline (the brackets in [color]).
  final TermCursorShape shape;

  /// The brackets cut out of the cursor's end cells.
  final TermBrackets brackets;

  /// The text a pair of [TermBrackets.glyphs] is set in.
  final TextStyle? glyphStyle;

  /// The grid.
  final TermGrid grid;

  /// How far the keyboard's focus has come, 0 to 1.
  final double amount;

  /// The cursor's colour (the accent).
  final Color color;

  /// The brackets cut out of it.
  final Color knockout;

  /// One line's width.
  final double stroke;

  /// Whether the part is in inverse video already: the cursor stands on its
  /// end cells only.
  final bool hollow;

  @override
  void paint(Canvas canvas, Size size) {
    final a = amount.clamp(0.0, 1.0);
    if (a <= 0) return;
    termPaintCursor(
      canvas,
      Offset.zero & size,
      color,
      a,
      grid.cellWidth,
      hollow: hollow,
      shape: shape,
      width: math.max(2, stroke * 2),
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

/// Paints [glyph] in the cell [cell] in [color]: a braille glyph (U+2800 to
/// U+28FF) as its dots, the same on every platform; any other set in [style]
/// (null: the grid's size in the platform's monospace), centred in the cell.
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

/// Paints one braille cell: the eight dots, those in [bits] in [color] and
/// the rest not at all.
class TermBraillePainter extends CustomPainter {
  /// A braille cell lit by [bits].
  const TermBraillePainter({
    required this.grid,
    required this.bits,
    required this.color,
  });

  /// The grid.
  final TermGrid grid;

  /// Which of the eight dots show (Unicode's order: dots 1, 2, 3 down the
  /// left, 4, 5, 6 down the right, then 7 and 8 at the foot).
  final int bits;

  /// The dots' colour.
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

/// Paints a bar of block elements across [size]: [value] of it in whole
/// eighths of a cell (`█▉▊▋▌▍▎▏`) in [color], each empty cell after it a
/// dot (`·`) in [track], so the cells left can be counted, as a terminal
/// draws a progress bar. The dots follow the blocks at the cells' pitch, the
/// first as far from the blocks' end as one dot from the next.
class TermBlocksPainter extends CustomPainter {
  /// A bar [value] full.
  const TermBlocksPainter({
    required this.grid,
    required this.value,
    required this.color,
    required this.track,
    this.textDirection = TextDirection.ltr,
    this.glyphs = TermBarGlyphs.blocks,
    this.glyphStyle,
  });

  /// What it is drawn in: painted blocks, or glyphs cell by cell.
  final TermBarGlyphs glyphs;

  /// The text glyphs are set in (their colour is the bar's); null, the
  /// grid's size in the platform's monospace.
  final TextStyle? glyphStyle;

  /// The grid.
  final TermGrid grid;

  /// How full, 0 to 1; drawn to the nearest eighth of a cell, or for glyphs
  /// to the nearest of their partials.
  final double value;

  /// The blocks' colour.
  final Color color;

  /// The shade's colour.
  final Color track;

  /// Which way it fills.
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
        style: glyphStyle,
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

/// Paints a bar of [glyphs] across [size], cell by cell: [value] of the cells
/// in [TermBarGlyphs.full] (to the nearest of its partials) in [color], the
/// cells left in [TermBarGlyphs.empty] in [track]. [lit], when given, lights
/// those cells instead (an indeterminate bar's moving block).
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
