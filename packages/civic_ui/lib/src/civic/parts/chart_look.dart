// What Civic's charts share: how a series is told apart without its colour
// (a dash, a mark's shape, a hatch), the legend that names them in words, the
// table a chart's data folds out as, and the frame that holds them.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'content.dart';
import '../components/details/details.dart';
import '../theme.dart';
import 'paint.dart';
import 'spring.dart';

/// The shape of a chart's points.
enum CivicMarkShape {
  /// A circle.
  circle,

  /// A square.
  square,

  /// A triangle.
  triangle,

  /// A diamond.
  diamond,
}

/// The stripes over a chart's bars and slices.
enum CivicHatch {
  /// None.
  none,

  /// Diagonal.
  diagonal,

  /// Horizontal.
  horizontal,

  /// Diagonal and horizontal.
  cross,
}

/// How a series of a chart is drawn, so that it isn't told apart only by its colour.
@immutable
class CivicSeriesLook {
  /// How a series is drawn.
  const CivicSeriesLook({
    required this.color,
    required this.dash,
    required this.mark,
    required this.hatch,
  });

  /// How the series [index] is drawn in [t]. After four the colours start again,
  /// darker or lighter, each with the next pattern.
  factory CivicSeriesLook.of(CivicThemeData t, int index) {
    final color = RawPalette.seriesColor(
      [t.action, t.textPrimary, t.success, t.danger],
      index,
      on: [t.background],
      ratio: 3,
    );
    return switch ((index + index ~/ 4) % 4) {
      0 => CivicSeriesLook(
        color: color,
        dash: null,
        mark: CivicMarkShape.circle,
        hatch: CivicHatch.none,
      ),
      1 => CivicSeriesLook(
        color: color,
        dash: const [8, 5],
        mark: CivicMarkShape.square,
        hatch: CivicHatch.diagonal,
      ),
      2 => CivicSeriesLook(
        color: color,
        dash: const [2, 4],
        mark: CivicMarkShape.triangle,
        hatch: CivicHatch.horizontal,
      ),
      _ => CivicSeriesLook(
        color: color,
        dash: const [14, 4, 2, 4],
        mark: CivicMarkShape.diamond,
        hatch: CivicHatch.cross,
      ),
    };
  }

  /// The colour.
  final Color color;

  /// The lengths of the dashes and gaps of a line; null for a solid one.
  final List<double>? dash;

  /// The shape of its points.
  final CivicMarkShape mark;

  /// The stripes over its bars or slices.
  final CivicHatch hatch;
}

/// Draws [path] with [dash], or solid when null.
void civicStrokeDashed(
  Canvas canvas,
  Path path,
  Paint paint,
  List<double>? dash,
) {
  if (dash == null || dash.isEmpty) {
    canvas.drawPath(path, paint);
    return;
  }
  for (final metric in path.computeMetrics()) {
    var at = 0.0;
    var i = 0;
    while (at < metric.length) {
      final run = dash[i % dash.length];
      if (i.isEven) {
        canvas.drawPath(
          metric.extractPath(at, math.min(at + run, metric.length)),
          paint,
        );
      }
      at += run;
      i++;
    }
  }
}

/// The outline of a point of [shape].
Path civicMarkPath(CivicMarkShape shape, Offset centre, double radius) =>
    switch (shape) {
      CivicMarkShape.circle =>
        Path()..addOval(Rect.fromCircle(center: centre, radius: radius)),
      CivicMarkShape.square =>
        Path()..addRect(Rect.fromCircle(center: centre, radius: radius * 0.9)),
      CivicMarkShape.triangle =>
        Path()
          ..moveTo(centre.dx, centre.dy - radius * 1.15)
          ..lineTo(centre.dx + radius * 1.1, centre.dy + radius * 0.8)
          ..lineTo(centre.dx - radius * 1.1, centre.dy + radius * 0.8)
          ..close(),
      CivicMarkShape.diamond =>
        Path()
          ..moveTo(centre.dx, centre.dy - radius * 1.2)
          ..lineTo(centre.dx + radius * 1.2, centre.dy)
          ..lineTo(centre.dx, centre.dy + radius * 1.2)
          ..lineTo(centre.dx - radius * 1.2, centre.dy)
          ..close(),
    };

/// Draws a point of [shape] in [fill], with a ring in [ring] when given.
void civicMark(
  Canvas canvas,
  Offset centre,
  double radius,
  CivicMarkShape shape,
  Color fill, [
  Color? ring,
]) {
  if (ring != null) {
    canvas.drawPath(
      civicMarkPath(shape, centre, radius + 2),
      Paint()..color = ring,
    );
  }
  canvas.drawPath(civicMarkPath(shape, centre, radius), Paint()..color = fill);
}

/// A point at its place in a chart.
@immutable
class CivicPlacedMark {
  /// A point of [shape] at [centre].
  const CivicPlacedMark(
    this.centre,
    this.radius,
    this.shape,
    this.color, {
    this.gap = 2,
  });

  /// The middle.
  final Offset centre;

  /// The size, from the middle.
  final double radius;

  /// The shape.
  final CivicMarkShape shape;

  /// The colour.
  final Color color;

  /// The empty space around it.
  final double gap;

  /// The area that is kept empty for it.
  Path get room => civicMarkPath(shape, centre, math.max(0, radius + gap));

  /// Draws it, without the areas of the points in [over].
  void paint(Canvas canvas, [Iterable<CivicPlacedMark> over = const []]) {
    var path = civicMarkPath(shape, centre, radius);
    for (final other in over) {
      final near = 1.4 * (radius + other.radius + other.gap);
      if ((other.centre - centre).distanceSquared > near * near) continue;
      path = Path.combine(PathOperation.difference, path, other.room);
    }
    canvas.drawPath(path, Paint()..color = color);
  }
}

/// Fills [area] with [color] and stripes in [background]; see-through stripes when null.
void civicFillHatched(
  Canvas canvas,
  Path area,
  Color color,
  CivicHatch hatch, [
  Color? background,
]) {
  final fill = Paint()..color = color;
  if (background != null || hatch == CivicHatch.none) {
    canvas.drawPath(area, fill);
  }
  if (hatch == CivicHatch.none) return;
  final box = area.getBounds();
  // One stripe every 7 px, 2 px wide: the hatch's pitch, a painter's measure.
  const pitch = 7.0, stripe = 2.0;
  final level = hatch != CivicHatch.diagonal;
  final slanted = hatch != CivicHatch.horizontal;
  final levels = [
    if (level)
      for (var y = box.top + pitch / 2; y < box.bottom; y += pitch) y,
  ];
  canvas
    ..save()
    ..clipPath(area);
  // The slanted lines run from foot to top and on past both, a pitch apart.
  void slants(double from, Paint paint) {
    for (var x = from; x < box.right + pitch; x += pitch) {
      canvas.drawLine(
        Offset(x - pitch, box.bottom + pitch),
        Offset(x + box.height + pitch, box.top - pitch),
        paint,
      );
    }
  }

  final first = box.left - box.height;
  if (background != null) {
    final line = Paint()
      ..color = background
      ..strokeWidth = stripe;
    if (slanted) slants(first, line);
    for (final y in levels) {
      canvas.drawLine(Offset(box.left, y), Offset(box.right, y), line);
    }
  } else {
    // What stands between the stripes.
    if (level) {
      final between = Path();
      var from = box.top;
      for (final y in [...levels, box.bottom + stripe]) {
        if (y - stripe / 2 > from) {
          between.addRect(
            Rect.fromLTRB(
              box.left,
              from,
              box.right,
              math.min(y - stripe / 2, box.bottom),
            ),
          );
        }
        from = y + stripe / 2;
      }
      canvas.clipPath(between);
    }
    if (slanted) {
      final apart = pitch * math.sqrt1_2;
      slants(
        first - pitch / 2,
        Paint()
          ..color = color
          ..strokeWidth = apart - stripe,
      );
    } else {
      canvas.drawRect(box, fill);
    }
  }
  canvas.restore();
}

/// A sample of a series for the legend.
class CivicSeriesSample extends StatelessWidget {
  /// A sample of [look].
  const CivicSeriesSample({super.key, required this.look, this.line = true});

  /// How the series is drawn.
  final CivicSeriesLook look;

  /// Whether it shows a line, or else a filled block.
  final bool line;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return CustomPaint(
      size: Size(32 * scale, 16 * scale),
      painter: _Sample(look, line),
    );
  }
}

class _Sample extends CustomPainter {
  _Sample(this.look, this.line);

  final CivicSeriesLook look;
  final bool line;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    if (line) {
      final mark = CivicPlacedMark(
        Offset(size.width / 2, mid),
        4,
        look.mark,
        look.color,
      );
      canvas.save();
      clipOut(canvas, Offset.zero & size, [mark.room]);
      civicStrokeDashed(
        canvas,
        Path()
          ..moveTo(0, mid)
          ..lineTo(size.width, mid),
        Paint()
          ..color = look.color
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
        look.dash,
      );
      canvas.restore();
      mark.paint(canvas);
    } else {
      civicFillHatched(
        canvas,
        Path()..addRect(Offset.zero & size),
        look.color,
        look.hatch,
      );
    }
  }

  @override
  bool shouldRepaint(_Sample old) => old.look != look || old.line != line;
}

/// The names of the series with their samples.
class CivicChartLegend extends StatelessWidget {
  /// A legend with [entries].
  const CivicChartLegend({super.key, required this.entries, this.lines = true});

  /// The names and how their series are drawn, in order.
  final List<(String, CivicSeriesLook)> entries;

  /// Whether the samples are lines, or else filled blocks.
  final bool lines;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // The chart's own semantics say each series; the legend is for the eye.
    return ExcludeSemantics(
      child: Wrap(
        spacing: CivicSpacing.s24,
        runSpacing: CivicSpacing.s8,
        children: [
          for (final (name, look) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                CivicSeriesSample(look: look, line: lines),
                Flexible(
                  child: Text(
                    name,
                    style: context.civicText.body.copyWith(
                      color: t.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The values of a chart as a table. In a narrow space each row becomes a block.
class CivicChartTableView extends StatelessWidget {
  /// A table with [headers] and [rows].
  const CivicChartTableView({
    super.key,
    required this.label,
    required this.headers,
    required this.rows,
    required this.missing,
  });

  /// The name for a screen reader.
  final String label;

  /// The headings of the columns.
  final List<String> headers;

  /// The cells of each row; null for a missing value.
  final List<List<String?>> rows;

  /// The text for a missing value.
  final String missing;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final l = RawWidgetsLocalizations.of(context);
    const figures = [ui.FontFeature.tabularFigures()];
    final names = text.label.copyWith(color: t.textPrimary);
    final body = text.body.copyWith(
      color: t.textPrimary,
      fontFeatures: figures,
    );
    String say(String? cell) => cell ?? missing;
    double wide(String words, TextStyle style) {
      final p = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final width = p.width;
      p.dispose();
      return width;
    }

    // How wide the table stands: each column as its widest cell, and the
    // room after it.
    var needed = 0.0;
    for (var c = 0; c < headers.length; c++) {
      var column = wide(headers[c], names);
      for (final row in rows) {
        if (c < row.length) column = math.max(column, wide(say(row[c]), body));
      }
      needed += column + CivicSpacing.s24;
    }
    // The last column needs no room after it.
    needed -= CivicSpacing.s24;

    Widget cell(String words, {required bool header, required int column}) =>
        Semantics(
          container: true,
          role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
          label: words,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: header
                      ? BorderSide(color: t.border, width: CivicMetrics.edge)
                      : BorderSide(color: t.rule),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  top: CivicSpacing.s12,
                  bottom: CivicSpacing.s12,
                  end: column == headers.length - 1 ? 0 : CivicSpacing.s24,
                ),
                child: Align(
                  alignment: column == 0
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  widthFactor: 1,
                  child: Text(words, style: header ? names : body),
                ),
              ),
            ),
          ),
        );

    Widget grid() => Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          children: [
            for (final (c, words) in headers.indexed)
              cell(words, header: true, column: c),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              for (var c = 0; c < headers.length; c++)
                cell(
                  say(c < row.length ? row[c] : null),
                  header: false,
                  column: c,
                ),
            ],
          ),
      ],
    );

    // A row as a block: its name, then each column's name and its value,
    // the value at the end where both fit on a line, under it where not.
    Widget block(List<String?> row) => Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.rule)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CivicSpacing.s4,
            children: [
              Text(say(row.firstOrNull), style: names),
              for (var c = 1; c < headers.length; c++)
                Semantics(
                  container: true,
                  label: [
                    headers[c],
                    say(c < row.length ? row[c] : null),
                  ].join(l.listSeparator),
                  child: ExcludeSemantics(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: CivicSpacing.s16,
                      children: [
                        Text(
                          headers[c],
                          style: body.copyWith(color: t.textSecondary),
                        ),
                        Text(say(c < row.length ? row[c] : null), style: body),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, constraints) => needed <= constraints.maxWidth
            ? Align(alignment: AlignmentDirectional.centerStart, child: grid())
            : DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: t.border, width: CivicMetrics.edge),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final row in rows) block(row)],
                ),
              ),
      ),
    );
  }
}

/// A chart with its title, summary, legend and, below, its values as a table that can be opened.
class CivicChartFrame extends StatefulWidget {
  /// A frame for [chart].
  const CivicChartFrame({
    super.key,
    required this.title,
    required this.chart,
    required this.table,
    this.summary,
    this.legend,
    this.tableLabel,
    this.height = 0,
  });

  /// The title.
  final Widget title;

  /// A sentence about what the chart shows.
  final Widget? summary;

  /// The legend.
  final Widget? legend;

  /// Builds the chart, with a function that opens the table.
  final Widget Function(VoidCallback showTable) chart;

  /// The table.
  final Widget table;

  /// The label for opening the table; "Show data table" in the app's language when null.
  final String? tableLabel;

  /// The height of the chart; 0 when it has its own.
  final double height;

  @override
  State<CivicChartFrame> createState() => _CivicChartFrameState();
}

class _CivicChartFrameState extends State<CivicChartFrame> {
  var _open = false;
  var _opened = 0;

  void _showTable() => setState(() {
    _open = true;
    _opened++;
  });

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final summary = widget.summary;
    final legend = widget.legend;
    return RawChartBounds(
      plotHeight: widget
          .height, // A sample beside its name has its room at any text size.
      minWidth: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The chart says its name itself; this is its caption to the eye.
          ExcludeSemantics(
            child: civicText(
              widget.title,
              text.headingS.copyWith(color: t.textPrimary),
            ),
          ),
          if (summary != null) ...[
            const SizedBox(height: CivicSpacing.s4),
            civicText(summary, text.body.copyWith(color: t.textSecondary)),
          ],
          if (legend != null) ...[
            const SizedBox(height: CivicSpacing.s16),
            legend,
          ],
          const SizedBox(height: CivicSpacing.s16),
          Flexible(child: widget.chart(_showTable)),
          const SizedBox(height: CivicSpacing.s16),
          CivicDetails(
            key: ValueKey(_opened),
            title: Text(
              widget.tableLabel ??
                  RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            initiallyExpanded: _open,
            onExpansionChanged: (open) => _open = open,
            child: widget.table,
          ),
        ],
      ),
    );
  }
}

/// The focus ring around a chart.
class CivicChartFocus extends StatelessWidget {
  /// [child] with a focus ring when [focused].
  const CivicChartFocus({
    super.key,
    required this.focused,
    required this.child,
  });

  /// Whether the ring is shown.
  final bool focused;

  /// The chart.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicSpringValue(
      value: focused ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      child: child,
      builder: (context, focus, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: t.focus.withValues(alpha: focus.clamp(0, 1)),
            width: CivicMetrics.focusRing,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(
              color: t.focusBar.withValues(alpha: focus.clamp(0, 1)),
              width: CivicMetrics.edge,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Draws the focus ring around a point, a bar or a slice.
void civicChartFocusRing(Canvas canvas, CivicThemeData t, Path shape) {
  canvas
    ..drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CivicMetrics.focusRing + CivicMetrics.edge * 2
        ..strokeJoin = StrokeJoin.miter
        ..color = t.focus,
    )
    ..drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CivicMetrics.edge * 2
        ..strokeJoin = StrokeJoin.miter
        ..color = t.focusBar,
    );
}

/// A painter for [words] in [style], ready to draw.
TextPainter civicChartTextPainter(
  String words,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) => TextPainter(
  text: TextSpan(text: words, style: style),
  textDirection: direction,
  textScaler: scaler,
  maxLines: 1,
)..layout();

/// Draws the box with the values of the picked point, near [anchor] and inside [bounds].
void civicPaintReadout(
  Canvas canvas, {
  required CivicThemeData t,
  required List<(String, CivicSeriesLook?)> lines,
  required Offset anchor,
  required Rect bounds,
  required TextStyle bold,
  required TextStyle plain,
  required TextScaler scaler,
  required TextDirection direction,
  required bool touch,
  double reach = 0,
}) {
  final painters = [
    for (final (i, (words, _)) in lines.indexed)
      civicChartTextPainter(words, i == 0 ? bold : plain, scaler, direction),
  ];
  const pad = CivicSpacing.s12;
  final sample = scaler.scale(12);
  var width = 0.0;
  var height = pad * 2;
  for (final (i, p) in painters.indexed) {
    final withMark = lines[i].$2 != null ? sample + CivicSpacing.s8 : 0.0;
    width = math.max(width, p.width + withMark);
    height += p.height + (i == 0 ? 0 : CivicSpacing.s4);
  }
  width += pad * 2;
  final lift = touch ? 48.0 : 16.0;
  final rtl = direction == TextDirection.rtl;
  double across(double x) =>
      x.clamp(bounds.left, math.max(bounds.left, bounds.right - width));
  double left;
  double top;
  if (anchor.dy - lift - height >= bounds.top) {
    left = across(anchor.dx - width / 2);
    top = anchor.dy - lift - height;
  } else {
    final gap = touch ? 32.0 : 16.0;
    final out = gap + reach;
    final after = rtl ? anchor.dx - out - width : anchor.dx + out;
    final before = rtl ? anchor.dx + out : anchor.dx - out - width;
    final fits = after >= bounds.left && after + width <= bounds.right;
    left = across(fits ? after : before);
    top = bounds.top + CivicSpacing.s4;
  }
  final card = RRect.fromRectAndRadius(
    Rect.fromLTWH(left, top, width, height),
    Radius.circular(t.shapeScheme.corners.small),
  );
  canvas
    ..drawShadow(
      Path()..addRRect(card),
      const Color(0xFF000000),
      t.isDark ? 6 : 4,
      false,
    )
    ..drawRRect(card, Paint()..color = t.background);
  var y = top + pad;
  for (final (i, p) in painters.indexed) {
    final look = lines[i].$2;
    var x = rtl ? left + width - pad : left + pad;
    if (look != null) {
      final c = Offset(rtl ? x - sample / 2 : x + sample / 2, y + p.height / 2);
      civicMark(canvas, c, sample / 3, look.mark, look.color);
      x += rtl ? -(sample + CivicSpacing.s8) : sample + CivicSpacing.s8;
    }
    p.paint(canvas, Offset(rtl ? x - p.width : x, y));
    y += p.height + CivicSpacing.s4;
    p.dispose();
  }
}
