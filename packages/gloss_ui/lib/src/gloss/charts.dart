/// Line, area, bar and pie charts, and sparklines.
library;

import 'parts/part_style.dart';
import 'parts/gels.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/label_stride.dart';
import 'display.dart' show GlossDisclosure;
import 'surface.dart';
import 'theme.dart';
import 'parts/corners.dart';

/// One series of values in a chart.
@immutable
class GlossSeries {
  /// A series [label] with [values], one for each label along the axis.
  const GlossSeries(this.label, this.values, {this.color});

  /// The name, in the legend and for a screen reader.
  final String label;

  /// Its figures.
  final List<double> values;

  /// The colour; null takes the next of Gloss's five: jade, blue, amber, violet
  /// and rose.
  final Color? color;
}

/// One slice of a [GlossPieChart].
@immutable
class GlossSlice {
  /// A slice [label] worth [value].
  const GlossSlice(this.label, this.value, {this.color});

  /// Its name.
  final String label;

  /// Its size, as a share of all slices.
  final double value;

  /// The colour; null takes the next of Gloss's five.
  final Color? color;
}

/// [value] in the reader's digits, shortened past a thousand (1.2k).
String _compact(double value, String figure, RawWidgetsLocalizations words) {
  if (value.abs() < 1000) return figure;
  final k = words.formatDecimal(
    value / 1000,
    fractionDigits: value % 1000 == 0 ? 0 : 1,
  );
  return '${k}k';
}

/// The chart's own format, or [_compact].
RawChartValueFormat _formatOf(RawChartValueFormat? format) =>
    format ?? const RawChartValueFormat.custom(_compact);

class _Legend extends StatelessWidget {
  const _Legend(this.entries);

  final List<(String, Color)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: GlossSpacing.regular,
        runSpacing: GlossSpacing.tight,
        children: [
          for (final (label, color) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 12,
                  child: GlossSurface(decoration: glossGelOf(color)),
                ),
                const SizedBox(width: GlossSpacing.small),
                Flexible(child: Text(label, style: theme.textTheme.caption)),
              ],
            ),
        ],
      ),
    );
  }
}

/// What charts with axes share: the background, the legend for more than one
/// series, and the sentence for a screen reader.
class _Framed extends StatelessWidget {
  const _Framed({
    required this.semanticLabel,
    required this.readOut,
    required this.legend,
    required this.height,
    required this.painter,
    required this.fill,
    required this.corners,
    required this.series,
    required this.labels,
    required this.bars,
    required this.valueFormat,
    required this.onShowTable,
  });

  final String semanticLabel;
  final String readOut;
  final List<(String, Color)> legend;
  final double height;

  /// Paints the plot, given the point picked or null.
  final _AxesPainter Function(_GlossPick? pick) painter;
  final List<GlossSeries> series;
  final List<String> labels;
  final bool bars;
  final RawChartValueFormat valueFormat;
  final VoidCallback onShowTable;
  final Color? fill;
  // The tray's corners an app gave (start on the left), or null.
  final BorderRadius? corners;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    var tray = GlossSurfaceDecoration.well(
      c,
      radius: glossCorner(theme, RawCorner.medium),
    ).copyWith(lift: -0.55, corners: corners);
    if (fill != null) tray = tray.glazed(fill!);
    final words = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final probe = painter(null);
    final n = bars && labels.isNotEmpty
        ? labels.length
        : series.fold(0, (a, s) => math.max(a, s.values.length));
    String name(double x) {
      final i = x.round();
      return i >= 0 && i < labels.length
          ? labels[i]
          : words.formatDecimal(i + 1);
    }

    final names = [for (var i = 0; i < n; i++) name(i.toDouble())];
    // ui_core's chart picks the point under a pointer or a finger, steps it
    // with the keys and reads the chart and each point to a screen reader;
    // its plot is the painter's.
    final plot = RawChart(
      series: [
        for (final s in series)
          RawChartSeries(
            label: s.label,
            points: [
              for (final (i, v) in s.values.indexed)
                RawChartPoint(i.toDouble(), v),
            ],
          ),
      ],
      semanticLabel: semanticLabel,
      semanticSummary: readOut,
      xAxis: bars ? RawChartXAxis.band : RawChartXAxis.linear,
      categories: bars ? names : null,
      formatX: name,
      valueFormat: valueFormat,
      padding: probe.plotPadding,
      onShowTable: onShowTable,
      builder: (context, d) {
        // Before their first arrow the keys stand on the first point.
        final keys = d.states.contains(WidgetState.focused);
        final at = d.active?.index ?? (keys && n > 0 ? 0 : null);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              size: d.size,
              painter: painter(at == null ? null : _GlossPick(at, keys: keys)),
            ),
            if (at != null)
              Positioned.fill(
                child: CustomSingleChildLayout(
                  delegate: _Beside(
                    probe.xAt(probe.plotIn(d.size), at, n),
                    bars ? probe.plotIn(d.size).width / n * .35 + 6 : 12,
                    direction,
                  ),
                  child: _Readout(
                    title: name(at.toDouble()),
                    rows: [
                      for (final (i, s) in series.indexed)
                        if (at < s.values.length)
                          (
                            glossGelAt(probe.c, s.color, i),
                            '${s.label} ${valueFormat.format(s.values[at], words)}',
                          ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SizedBox(
            height: height,
            child: GlossSurface(
              decoration: tray,
              child: Padding(
                // The figures' side (the start) and the far side, mirrored
                // on a right-to-left page.
                padding: const EdgeInsetsDirectional.fromSTEB(
                  GlossSpacing.small,
                  GlossSpacing.regular - GlossMetrics.borderPadding,
                  GlossSpacing.regular - GlossMetrics.borderPadding,
                  GlossSpacing.small,
                ),
                child: plot,
              ),
            ),
          ),
        ),
        if (legend.length > 1) ...[
          const SizedBox(height: GlossSpacing.small),
          _Legend(legend),
        ],
      ],
    );
  }
}

/// The point picked by the pointer or the keyboard, for a painter.
@immutable
class _GlossPick {
  const _GlossPick(this.at, {this.keys = false});

  final int at;

  /// Whether the keyboard picked it, which lights it more.
  final bool keys;

  /// How strong the light on it is.
  double get light => keys ? 1 : .45;

  @override
  bool operator ==(Object other) =>
      other is _GlossPick && other.at == at && other.keys == keys;

  @override
  int get hashCode => Object.hash(at, keys);
}

/// A chart with its values as a table below: opened with "Show data table", or
/// by a screen reader's action of that name.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  /// The chart, given what opens the table.
  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  // The height of the plot, which gives way in a short box; 0 for a pie.
  final double height;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  // Whether a screen reader asked for the table.
  bool _asked = false;

  void _show() => setState(() => _asked = true);

  @override
  Widget build(BuildContext context) {
    final chart = widget.chart(_show);
    if (!widget.toggle && !_asked) {
      return RawChartBounds(
        plotHeight: widget.height,
        minWidth: 120,
        child: chart,
      );
    }
    final table = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: widget.table(),
    );
    return RawChartBounds(
      plotHeight: widget.height,
      minWidth: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: chart),
          const SizedBox(height: GlossSpacing.regular),
          GlossDisclosure(
            // A screen reader's ask opens it afresh.
            key: ValueKey(_asked),
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            initiallyExpanded: _asked,
            onExpansionChanged: (open) {
              if (!open && _asked) setState(() => _asked = false);
            },
            child: table,
          ),
        ],
      ),
    );
  }
}

/// The chart's values as a table: a row for each label, a column for each
/// series.
Widget _table(
  List<String> labels,
  List<GlossSeries> series,
  RawChartValueFormat format,
  String? labelHeader,
  String semanticLabel,
  RawWidgetsLocalizations words,
) {
  final n = labels.isNotEmpty
      ? labels.length
      : series.fold(0, (a, s) => math.max(a, s.values.length));
  return RawChartTable(
    series: [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, v) in s.values.indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ],
    xAxis: RawChartXAxis.band,
    categories: [
      for (var i = 0; i < n; i++)
        i < labels.length ? labels[i] : words.formatDecimal(i + 1),
    ],
    valueFormat: format,
    xHeader: labelHeader ?? '',
    semanticLabel: semanticLabel,
    cellBuilder: _tableCell,
  );
}

/// A cell of that table; numbers stand at the end.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = GlossTheme.of(context);
  final c = theme.colors;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: c.hairline)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: GlossSpacing.regular,
        vertical: GlossSpacing.small,
      ),
      child: Text(
        cell.text,
        textAlign: cell.column == 0 ? TextAlign.start : TextAlign.end,
        style: cell.isHeader
            ? theme.textTheme.caption.copyWith(color: c.textSecondary)
            : theme.textTheme.body.copyWith(
                color: c.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
      ),
    ),
  );
}

/// The label and values of the point picked.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows});

  final String title;
  final List<(Color, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return ExcludeSemantics(
      child: GlossSurface(
        decoration: GlossSurfaceDecoration.pearl(
          c,
          radius: glossCorner(theme, RawCorner.small),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GlossSpacing.regular,
            vertical: GlossSpacing.small,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.caption.copyWith(color: c.textSecondary),
              ),
              for (final (gel, words) in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: GlossSurface(decoration: glossGelOf(gel)),
                    ),
                    const SizedBox(width: GlossSpacing.small),
                    Flexible(
                      child: Text(
                        words,
                        style: theme.textTheme.body.copyWith(
                          color: c.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays out the readout [gap] beside x [at]: after it, or before it where there
/// is no room.
class _Beside extends SingleChildLayoutDelegate {
  _Beside(this.at, this.gap, this.direction);

  final double at;
  final double gap;
  final TextDirection direction;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final after = direction == TextDirection.ltr
        ? at + gap
        : at - gap - child.width;
    final before = direction == TextDirection.ltr
        ? at - gap - child.width
        : at + gap;
    final fits = after >= 0 && after + child.width <= size.width;
    final x = (fits ? after : before)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    return Offset(x, 0);
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.at != at || old.gap != gap || old.direction != direction;
}

String _readOut(
  List<String> labels,
  List<GlossSeries> series,
  RawWidgetsLocalizations words,
  RawChartValueFormat format,
) => [
  for (final s in series)
    '${s.label}: ${[for (final (i, v) in s.values.indexed) '${i < labels.length ? labels[i] : words.formatDecimal(i + 1)} ${format.format(v, words)}'].join(', ')}',
].join('. ');

/// Paints the grid and the labels of both axes.
abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.c,
    required this.text,
    required this.labels,
    required this.series,
    required this.direction,
    required this.textScaler,
    required this.t,
    required this.words,
    required this.valueFormat,
    this.pick,
  });

  /// The point picked.
  final _GlossPick? pick;

  final GlossColors c;
  final TextStyle text;
  final List<String> labels;
  final List<GlossSeries> series;
  final TextDirection direction;
  final TextScaler textScaler;
  final double t;

  /// ui_core's strings in the reader's language.
  final RawWidgetsLocalizations words;

  /// How the value axis writes its numbers.
  final RawChartValueFormat valueFormat;

  // Whether no value is above 0.
  bool get _empty => series.expand((s) => s.values).fold(0.0, math.max) <= 0;

  /// The value axis, from 0 up in round steps (1, 2 or 5 times a power of ten).
  late final RawLinearScale _scale = () {
    final most = series
        .expand((s) => s.values)
        .fold(0.0, (a, b) => math.max(a, b));
    return RawLinearScale.nice(
      // An empty or all-zero chart still climbs to 1.
      min: 0,
      max: most > 0 ? most : 1,
      start: 0,
      end: 1,
      includeZero: true,
    );
  }();

  /// The axis's top.
  double get top => _scale.max;

  TextPainter _words(String s, {TextAlign align = TextAlign.start}) =>
      TextPainter(
        text: TextSpan(text: s, style: text),
        textDirection: direction,
        textScaler: textScaler,
        textAlign: align,
        maxLines: 1,
      )..layout();

  // Nothing above 0: the axis counts 0 and 1, not tenths of a scale no
  // value reaches.
  List<RawScaleTick> get _ticks =>
      valueFormat.labelTicks(_scale.ticks(words, count: _empty ? 1 : 5), words);

  /// The room for the plot: the numbers stand at its start, the labels under
  /// it.
  EdgeInsetsDirectional get room {
    final ticks = _ticks;
    final figures = [for (final tick in ticks) _words(tick.label)];
    final gutter =
        RawScaleTick.widestLabel(
          ticks,
          style: text,
          textScaler: textScaler,
          textDirection: direction,
        ) +
        GlossSpacing.small;
    final lineHeight = figures.map((f) => f.height).fold(0.0, math.max);
    for (final f in figures) {
      f.dispose();
    }
    // The tray already has room for a 16 px caption and its two half-lines
    // at the ends of the value axis.
    return EdgeInsetsDirectional.fromSTEB(
      gutter,
      math.max(
        0.0,
        lineHeight / 2 - (GlossSpacing.regular - GlossMetrics.borderPadding),
      ),
      0,
      20 + math.max(0.0, lineHeight - 16),
    );
  }

  /// Where the points stand across the chart, as [RawChart] picks them.
  EdgeInsetsDirectional get plotPadding => room;

  /// The plot's rectangle in a box of [size].
  Rect plotIn(Size size) {
    final r = room;
    final gutter = math.min(size.width, r.start);
    final upper = math.min(size.height, r.top);
    final rtl = direction == TextDirection.rtl;
    return Rect.fromLTRB(
      rtl ? 0 : gutter,
      upper,
      rtl ? size.width - gutter : size.width,
      math.max(upper, size.height - r.bottom),
    );
  }

  /// Paints the grid and the labels, and returns the plot's rectangle.
  Rect paintAxes(Canvas canvas, Size size) {
    final ticks = _ticks;
    final figures = [for (final tick in ticks) _words(tick.label)];
    final plot = plotIn(size);
    final rtl = direction == TextDirection.rtl;
    double yAt(int i) => plot.bottom - plot.height * ticks[i].position;
    for (var i = 0; i < ticks.length; i++) {
      final y = yAt(i);
      // An engraved line: a dark cut, light on its lower lip.
      canvas
        ..drawLine(
          Offset(plot.left, y),
          Offset(plot.right, y),
          Paint()
            ..color = c.hairline
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(plot.left, y + 1),
          Offset(plot.right, y + 1),
          Paint()
            ..color = c.lip.withValues(alpha: c.lip.a * 0.6)
            ..strokeWidth = 1,
        );
    }
    // The figures: every one that keeps clear of the next, or every other,
    // every third...: evenly, from 0 up.
    final rows = glossLabelStride(figures.length, (every) {
      var floor = double.infinity;
      for (var i = 0; i < figures.length; i += every) {
        final above = yAt(i) - figures[i].height / 2;
        if (above + figures[i].height > floor) return false;
        floor = above - GlossSpacing.tight;
      }
      return true;
    });
    if (rows != null) {
      for (var i = 0; i < figures.length; i += rows) {
        final f = figures[i];
        f.paint(
          canvas,
          Offset(
            rtl ? plot.right + 8 : plot.left - 8 - f.width,
            yAt(i) - f.height / 2,
          ),
        );
      }
    }
    for (final f in figures) {
      f.dispose();
    }
    // The labels under it: every one, or every other, every third...,
    // evenly, so no two kept stand closer than a word's space.
    final n = labels.length;
    if (n > 0 && plot.width > 0) {
      final names = [for (final l in labels) _words(l)];
      double leftOf(int i) => (xAt(plot, i, n) - names[i].width / 2)
          .clamp(plot.left, math.max(plot.left, plot.right - names[i].width))
          .toDouble();
      final steps = glossLabelStride(n, (every) {
        final kept = [for (var i = 0; i < n; i += every) i]
          ..sort((a, b) => leftOf(a).compareTo(leftOf(b)));
        var end = double.negativeInfinity;
        for (final i in kept) {
          if (leftOf(i) < end) return false;
          end = leftOf(i) + names[i].width + GlossSpacing.small;
        }
        return true;
      });
      if (steps != null) {
        for (var i = 0; i < n; i += steps) {
          names[i].paint(canvas, Offset(leftOf(i), plot.bottom + 5));
        }
      }
      for (final w in names) {
        w.dispose();
      }
    }
    return plot;
  }

  /// Where point [i] of [n] stands along [plot].
  double xAt(Rect plot, int i, int n);

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.t != t ||
      old.c != c ||
      old.text != text ||
      old.direction != direction ||
      old.textScaler != textScaler ||
      old.words != words ||
      old.valueFormat != valueFormat ||
      old.pick != pick ||
      !listEquals(old.labels, labels) ||
      !listEquals(
        [for (final s in old.series) ...s.values],
        [for (final s in series) ...s.values],
      );
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.c,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    required super.textScaler,
    required super.t,
    required super.words,
    required super.valueFormat,
    super.pick,
    required this.area,
  });

  final bool area;

  // The first and last points stand [_edge] in from the plot's ends.
  @override
  EdgeInsetsDirectional get plotPadding =>
      room.add(const EdgeInsetsDirectional.symmetric(horizontal: _edge))
          as EdgeInsetsDirectional;

  // The first and last points stand in from the plot's ends, so a day's
  // name centred under them stays inside the well.
  static const double _edge = 20;

  @override
  double xAt(Rect plot, int i, int n) {
    final f = n <= 1 ? 0.5 : i / (n - 1);
    final edge = math.min(_edge, plot.width / 2);
    final run = plot.width - 2 * edge;
    return direction == TextDirection.rtl
        ? plot.right - edge - run * f
        : plot.left + edge + run * f;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = paintAxes(canvas, size);
    if (plot.isEmpty) return;
    final top = this.top;
    final pick = this.pick;
    final most = series.fold(0, (a, s) => math.max(a, s.values.length));
    if (pick != null && pick.at < most) {
      // An engraved line down the picked x: a dark cut, light on its edge.
      final x = xAt(plot, pick.at, most);
      canvas
        ..drawLine(
          Offset(x, plot.top),
          Offset(x, plot.bottom),
          Paint()
            ..color = c.hairline
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(x + 1, plot.top),
          Offset(x + 1, plot.bottom),
          Paint()
            ..color = c.lip.withValues(alpha: c.lip.a * 0.6)
            ..strokeWidth = 1,
        );
    }
    for (final (si, s) in series.indexed) {
      if (s.values.isEmpty) continue;
      final color = glossGelAt(c, s.color, si);
      final n = s.values.length;
      final points = [
        for (final (i, v) in s.values.indexed)
          Offset(xAt(plot, i, n), plot.bottom - plot.height * (v / top) * t),
      ];
      final line = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final a = points[i - 1];
        final b = points[i];
        final mid = (b.dx - a.dx) / 2;
        line.cubicTo(a.dx + mid, a.dy, b.dx - mid, b.dy, b.dx, b.dy);
      }
      if (area) {
        final fill = Path.from(line)
          ..lineTo(points.last.dx, plot.bottom)
          ..lineTo(points.first.dx, plot.bottom)
          ..close();
        canvas.drawPath(
          fill,
          Paint()
            ..shader = RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.42),
                color.withValues(alpha: 0.04),
              ],
            ).createShader(plot),
        );
      }
      // The glow under the line, then the gel line, then its sheen.
      canvas
        ..drawPath(
          line.shift(const Offset(0, 2)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = color.withValues(alpha: 0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = color,
        )
        ..drawPath(
          line.shift(const Offset(0, -0.8)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9
            ..color = const Color(0x8CFFFFFF),
        );
      for (final (i, p) in points.indexed) {
        final picked = pick != null && i == pick.at;
        if (n > 14 && !picked) continue;
        if (picked) {
          paintSoftShadow(
            canvas,
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: p, radius: 9.5),
              const Radius.circular(9.5),
            ),
            color: (pick.keys ? c.focus : color).withValues(
              alpha: .4 * pick.light,
            ),
            sigma: 4,
          );
        }
        // The picked bead swells and catches the light: the keyboard's in
        // full, a pointer's softer.
        paintGlossSurface(
          canvas,
          Rect.fromCircle(center: p, radius: picked ? 7.5 : 4.5),
          picked
              ? glossGelOf(color)
                    .copyWith(focus: c.focus.withValues(alpha: pick.light))
              : glossGelOf(color),
        );
      }
    }
  }
}

class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.c,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    required super.textScaler,
    required super.t,
    required super.words,
    required super.valueFormat,
    super.pick,
    required this.corner,
  });

  // The theme's extraSmall step: a bar's crown is rounded in proportion.
  final double corner;

  @override
  bool shouldRepaint(_AxesPainter old) =>
      super.shouldRepaint(old) || (old is _BarPainter && old.corner != corner);

  @override
  double xAt(Rect plot, int i, int n) {
    final slot = plot.width / math.max(1, n);
    final f = (i + 0.5) * slot;
    return direction == TextDirection.rtl ? plot.right - f : plot.left + f;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = paintAxes(canvas, size);
    if (plot.isEmpty) return;
    final top = this.top;
    final n = labels.isEmpty
        ? series.fold(0, (a, s) => math.max(a, s.values.length))
        : labels.length;
    if (n == 0 || series.isEmpty) return;
    final slot = plot.width / n;
    final group = math.min(slot * 0.62, 28.0 * series.length + 4);
    // 4 between a group's wells, less where they are slivers.
    final gap = math.min(4.0, group / (2 * series.length));
    final bar = (group - gap * (series.length - 1)) / series.length;
    final round = Radius.circular(bar / 2);
    for (var i = 0; i < n; i++) {
      final centre = xAt(plot, i, n);
      for (final (si, s) in series.indexed) {
        if (i >= s.values.length) continue;
        final offset = -group / 2 + si * (bar + gap);
        final x = direction == TextDirection.rtl
            ? centre - offset - bar
            : centre + offset;
        // The well a gel stands in: sunk into the panel, the plot's height,
        // round at both ends.
        final well = RRect.fromLTRBR(x, plot.top, x + bar, plot.bottom, round);
        final lit = pick != null && i == pick!.at;
        if (lit) {
          // The picked well lights from inside its foot, as a focused
          // field does.
          paintGlossSurface(
            canvas,
            well.outerRect,
            GlossSurfaceDecoration.well(
              c,
              radius: bar / 2,
            ).copyWith(focus: c.focus.withValues(alpha: pick!.light)),
          );
        } else {
          canvas
            ..drawRRect(well, Paint()..color = c.well)
            ..drawRRect(
              well.deflate(.5),
              Paint()
                ..color = c.wellShade
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1,
            );
        }
        final h = plot.height * (s.values[i] / top) * t;
        final gel = glossGelAt(c, s.color, si);
        if (h < bar) {
          // Too short for a capsule: nought a 2 px stub in the gel's edge, a
          // short value a lozenge of its height.
          final stub = math.max(h, 2.0);
          canvas.drawRRect(
            RRect.fromLTRBR(
              x,
              plot.bottom - stub,
              x + bar,
              plot.bottom,
              Radius.circular(stub / 2),
            ),
            Paint()..color = h < 2 ? glossGelOf(gel).edge : gel,
          );
          continue;
        }
        // A gel capsule, round at both ends, the lens's sheen across its top;
        // the picked one catches the light (the keyboard's in full, a
        // pointer's softer).
        final picked = pick != null && i == pick!.at;
        if (picked) {
          // A lit gel glows round its edge: under the keys an Aqua-like halo
          // in the focus colour, under a pointer softly in its own.
          paintSoftShadow(
            canvas,
            RRect.fromLTRBR(
              x,
              plot.bottom - h,
              x + bar,
              plot.bottom,
              round,
            ).inflate(2),
            color: (pick!.keys ? c.focus : gel).withValues(
              alpha: .4 * pick!.light,
            ),
            sigma: 5,
          );
        }
        paintGlossSurface(
          canvas,
          Rect.fromLTWH(x, plot.bottom - h, bar, h),
          glossGelOf(gel).copyWith(
            corners: BorderRadius.all(round),
            focus: picked ? c.focus.withValues(alpha: pick!.light) : null,
          ),
        );
      }
    }
  }
}

/// Grows a chart's values in once, when it first appears; with Reduce Motion
/// on, they are there at once.
class _Grow extends StatelessWidget {
  const _Grow({required this.builder});

  final Widget Function(BuildContext context, double t) builder;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    if (still) return builder(context, 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => builder(context, t),
    );
  }
}

/// A line chart, with a legend for several series.
///
/// ```dart
/// GlossLineChart(labels: const ['Mon', 'Tue', 'Wed'], series: const [GlossSeries('Minutes', [35, 20, 45])], semanticLabel: 'Cooking time this week')
/// ```
class GlossLineChart extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A line chart of [series] over [labels].
  const GlossLineChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueFormat,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The x labels.
  final List<String> labels;

  /// The lines.
  final List<GlossSeries> series;

  /// What the chart shows, for a screen reader, which also reads the values.
  final String semanticLabel;

  /// Its height.
  final double height;

  /// How values are written on the axis and for a screen reader, with a unit if
  /// you like (`RawChartValueFormat(suffix: ' h')`). Null shortens numbers past
  /// a thousand (1.2k).
  final RawChartValueFormat? valueFormat;

  /// Its style, over [GlossThemeData.lineChartStyle] and
  /// [GlossThemeData.chartStyle].
  final GlossStyle? style;

  /// Whether a "Show data table" button stands under the chart. A screen reader
  /// can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      style,
      GlossTheme.of(context).lineChartStyle,
      GlossTheme.of(context).chartStyle,
    ], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) => _axes(context, area: false);

  Widget _axes(BuildContext context, {required bool area}) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.lineChartStyle,
      theme.chartStyle,
    ], const {});
    return _WithTable(
      height: height,
      toggle: showTableToggle,
      table: () => _table(
        labels,
        series,
        _formatOf(valueFormat),
        labelHeader,
        semanticLabel,
        RawWidgetsLocalizations.of(context),
      ),
      chart: (showTable) => _Grow(
        builder: (context, t) => _Framed(
          semanticLabel: semanticLabel,
          readOut: _readOut(
            labels,
            series,
            RawWidgetsLocalizations.of(context),
            _formatOf(valueFormat),
          ),
          legend: [
            for (final (i, s) in series.indexed)
              (s.label, glossGelAt(c, s.color, i)),
          ],
          height: height,
          fill: layered.backgroundColor,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.medium,
            Directionality.of(context),
          ),
          series: series,
          labels: labels,
          bars: false,
          valueFormat: _formatOf(valueFormat),
          onShowTable: showTable,
          painter: (pick) => _LinePainter(
            c: c,
            text: theme.textTheme.caption.copyWith(color: c.textSecondary),
            labels: labels,
            series: series,
            direction: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            words: RawWidgetsLocalizations.of(context),
            valueFormat: _formatOf(valueFormat),
            t: t,
            area: area,
            pick: pick,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('labels', labels))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A line chart with the area under each line filled.
///
/// ```dart
/// GlossAreaChart(labels: const ['Mon', 'Tue', 'Wed'], series: const [GlossSeries('Meals', [2, 3, 2])], semanticLabel: 'Meals cooked')
/// ```
class GlossAreaChart extends GlossLineChart {
  /// An area chart of [series] over [labels].
  const GlossAreaChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height,
    super.valueFormat,
    super.style,
    super.showTableToggle,
    super.labelHeader,
  });

  @override
  Widget build(BuildContext context) => _axes(context, area: true);
}

/// A bar chart, with the series side by side at each label.
///
/// ```dart
/// GlossBarChart(labels: const ['Mon', 'Tue', 'Wed'], series: const [GlossSeries('Recipes', [3, 1, 4])], semanticLabel: 'Recipes cooked each day')
/// ```
class GlossBarChart extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A bar chart of [series] over [labels].
  const GlossBarChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueFormat,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The x labels.
  final List<String> labels;

  /// The series.
  final List<GlossSeries> series;

  /// What the chart shows, for a screen reader, which also reads the values.
  final String semanticLabel;

  /// Its height.
  final double height;

  /// How values are written on the axis and for a screen reader, with a unit if
  /// you like (`RawChartValueFormat(suffix: ' h')`). Null shortens numbers past
  /// a thousand (1.2k).
  final RawChartValueFormat? valueFormat;

  /// Its style, over [GlossThemeData.barChartStyle] and
  /// [GlossThemeData.chartStyle].
  final GlossStyle? style;

  /// Whether a "Show data table" button stands under the chart. A screen reader
  /// can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      style,
      GlossTheme.of(context).barChartStyle,
      GlossTheme.of(context).chartStyle,
    ], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.barChartStyle,
      theme.chartStyle,
    ], const {});
    return _WithTable(
      height: height,
      toggle: showTableToggle,
      table: () => _table(
        labels,
        series,
        _formatOf(valueFormat),
        labelHeader,
        semanticLabel,
        RawWidgetsLocalizations.of(context),
      ),
      chart: (showTable) => _Grow(
        builder: (context, t) => _Framed(
          semanticLabel: semanticLabel,
          readOut: _readOut(
            labels,
            series,
            RawWidgetsLocalizations.of(context),
            _formatOf(valueFormat),
          ),
          legend: [
            for (final (i, s) in series.indexed)
              (s.label, glossGelAt(c, s.color, i)),
          ],
          height: height,
          fill: layered.backgroundColor,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.medium,
            Directionality.of(context),
          ),
          series: series,
          labels: labels,
          bars: true,
          valueFormat: _formatOf(valueFormat),
          onShowTable: showTable,
          painter: (pick) => _BarPainter(
            pick: pick,
            c: c,
            corner: glossCorner(theme, RawCorner.extraSmall),
            text: theme.textTheme.caption.copyWith(color: c.textSecondary),
            labels: labels,
            series: series,
            direction: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            words: RawWidgetsLocalizations.of(context),
            valueFormat: _formatOf(valueFormat),
            t: t,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('labels', labels))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A ring chart with the total in the middle and a legend beside or below it.
///
/// ```dart
/// GlossPieChart(slices: const [GlossSlice('Dinners', 7), GlossSlice('Lunches', 4)], semanticLabel: 'Meals this week')
/// ```
class GlossPieChart extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.pieChartStyle].
  final GlossStyle? style;

  /// A donut of [slices].
  const GlossPieChart({
    this.style,
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 168,
    this.centerLabel,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The slices.
  final List<GlossSlice> slices;

  /// What the chart shows, for a screen reader.
  final String semanticLabel;

  /// Its width and height.
  final double size;

  /// A line under the total; null for none.
  final String? centerLabel;

  /// Whether a "Show data table" button stands under the chart. A screen reader
  /// can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Category".
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).pieChartStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final total = slices.fold(0.0, (a, s) => a + math.max(0, s.value));
    final colors = [
      for (final (i, s) in slices.indexed) glossGelAt(c, s.color, i),
    ];
    final raw = [
      for (final s in slices)
        RawPieSlice(label: s.label, value: math.max(0.0, s.value)),
    ];
    String figure(double v) => _formatOf(null).format(v, words);
    // ui_core's pie picks the slice under a pointer or a finger, steps it
    // with the keys and reads each to a screen reader; its ring is the
    // painter's (the groove's band, 0.17 of the side).
    Widget ring(VoidCallback showTable) => SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: raw,
        semanticLabel: semanticLabel,
        semanticSummary: [
          for (final s in slices) '${s.label} ${figure(s.value)}',
        ].join(', '),
        formatValue: figure,
        holeRadius: (0.5 - _DonutPainter.band) / 0.5,
        onShowTable: showTable,
        builder: (context, d) {
          // Before their first arrow the keys stand on the first slice.
          final keys = d.states.contains(WidgetState.focused);
          final at = d.active ?? (keys && slices.isNotEmpty ? 0 : null);
          final picked = at == null ? null : slices[at];
          return _Grow(
            builder: (context, t) => CustomPaint(
              painter: _DonutPainter(
                c: c,
                values: [for (final s in slices) math.max(0.0, s.value)],
                colors: colors,
                t: t,
                angles: [
                  for (final s in d.slices) (s.startAngle, s.sweepAngle),
                ],
                pick: at == null ? null : _GlossPick(at, keys: keys),
              ),
              // The middle reads the pick, else the total.
              child: Center(
                child: ExcludeSemantics(
                  child: _InHole(
                    radius: d.holeRadius,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          figure(picked?.value ?? total),
                          style: theme.textTheme.title.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (picked != null || centerLabel != null)
                          Text(
                            picked?.label ?? centerLabel!,
                            style: theme.textTheme.caption,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    final entries = [
      for (final (i, s) in slices.indexed)
        ('${s.label} ${_formatOf(null).format(s.value, words)}', colors[i]),
    ];
    final legend = _Legend(entries);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final widest = entries.fold(
      0.0,
      (width, entry) => math.max(
        width,
        TextPainter.computeWidth(
          text: TextSpan(text: entry.$1, style: theme.textTheme.caption),
          textDirection: direction,
          textScaler: scaler,
        ),
      ),
    );
    final legendRoom = math.max(
      180.0,
      GlossSpacing.large + 12 + GlossSpacing.small + widest,
    );
    // The ring speaks for the whole; the legend is not read again.
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: raw,
        formatValue: figure,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => LayoutBuilder(
        builder: (context, box) => box.maxWidth >= size + legendRoom
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ring(showTable),
                  const SizedBox(width: GlossSpacing.large),
                  Flexible(child: legend),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ring(showTable),
                  const SizedBox(height: GlossSpacing.regular),
                  legend,
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('slices', slices.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// Text in the middle of a ring, made smaller where it would touch the ring.
class _InHole extends StatelessWidget {
  const _InHole({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The square inside the hole.
    final side = radius * math.sqrt2;
    return SizedBox.square(
      dimension: side,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: side * 1.5),
          child: child,
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.c,
    required this.values,
    required this.colors,
    required this.t,
    this.angles,
    this.pick,
  });

  /// The ring's width, as a share of the side.
  static const double band = 0.17;

  final GlossColors c;
  final List<double> values;
  final List<Color> colors;
  final double t;

  /// Where each slice starts and how far it goes; clockwise from the top when
  /// null.
  final List<(double, double)>? angles;

  /// The slice picked, which is drawn larger.
  final _GlossPick? pick;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final band = s * _DonutPainter.band;
    final centre = size.center(Offset.zero);
    // The groove stands 2 px out round the gel, inside the chart.
    final r = (s - band) / 2 - 2;
    // The groove.
    canvas
      ..drawCircle(
        centre,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = band + 4
          ..color = c.well,
      )
      ..drawArc(
        Rect.fromCircle(center: centre, radius: r + band / 2 + 1.5),
        math.pi * 0.1,
        math.pi * 0.8,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = c.lip.withValues(alpha: c.lip.a * 0.8),
      );
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;
    const gap = 0.035;
    var start = -math.pi / 2;
    final whole = math.pi * 2 * t;
    for (final (i, v) in values.indexed) {
      final given = angles != null && i < angles!.length ? angles![i] : null;
      // Grown in from twelve, as the ring first shows.
      if (given != null) start = -math.pi / 2 + (given.$1 + math.pi / 2) * t;
      final sweep = given != null ? given.$2 * t : whole * v / total;
      final picked = pick != null && pick!.at == i;
      // The picked gel swells 2 px each way.
      final rr = picked ? r + 2 : r;
      final arc = Rect.fromCircle(center: centre, radius: rr);
      final width = picked ? band + 4 : band;
      if (sweep.abs() > gap) {
        final dir = sweep.sign;
        var color = colors[i];
        if (picked) {
          // The picked gel catches the light: the keyboard's in full, a
          // pointer's softer.
          color = Color.lerp(
            color,
            const Color(0xFFFFFFFF),
            .18 * pick!.light,
          )!;
          paintSoftShadow(
            canvas,
            RRect.fromRectAndRadius(arc.inflate(width / 2 + 3), Radius.zero),
            shape: _SliceShape(
              start + dir * gap / 2,
              sweep - dir * gap,
              width + 6,
            ),
            color: (pick!.keys ? c.focus : color).withValues(
              alpha: .35 * pick!.light,
            ),
            sigma: 4,
          );
        }
        final hsl = HSLColor.fromColor(color);
        final deep = hsl
            .withLightness((hsl.lightness - 0.08).clamp(0.0, 1.0))
            .toColor();
        canvas
          ..drawArc(
            arc,
            start + dir * gap / 2,
            sweep - dir * gap,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width
              ..shader =
                  RawRadialGradient(
                    colors: [deep, color, deep],
                    stops: const [0.72, 0.86, 1],
                  ).createShader(
                    Rect.fromCircle(center: centre, radius: rr + width / 2),
                  ),
          )
          // The sheen: a thin bright arc along the gel's outer top.
          ..drawArc(
            Rect.fromCircle(center: centre, radius: rr + width * 0.22),
            start + dir * gap,
            dir * math.max(0, sweep.abs() - gap * 2),
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width * 0.18
              ..strokeCap = StrokeCap.round
              ..color = const Color(0x52FFFFFF),
          );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.t != t ||
      old.c != c ||
      old.pick != pick ||
      !listEquals(old.angles, angles) ||
      !listEquals(old.values, values) ||
      !listEquals(old.colors, colors);
}

/// A small line without axes that shows a trend beside a number.
///
/// ```dart
/// const GlossSparkline(values: [3, 5, 4, 6, 8], semanticLabel: 'Recipes saved, rising')
/// ```
class GlossSparkline extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.sparklineStyle].
  final GlossStyle? style;

  /// A sparkline of [values].
  const GlossSparkline({
    this.style,
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 96,
    this.height = 28,
    this.color,
  });

  /// The figures.
  final List<double> values;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// The colour; the accent colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).sparklineStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparkPainter(
            values,
            color ?? glossGelAt(c, null, 0),
            Directionality.of(context),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<double>('values', values));
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color, this.direction);

  final List<double> values;
  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    const pad = GlossSpacing.tight;
    final rtl = direction == TextDirection.rtl;
    Offset at(int i) {
      final f = i / (values.length - 1);
      final x = pad + (size.width - 2 * pad) * (rtl ? 1 - f : f);
      final y = pad + (size.height - 2 * pad) * (1 - (values[i] - lo) / span);
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      final a = at(i - 1);
      final b = at(i);
      final mid = (b.dx - a.dx) / 2;
      line.cubicTo(a.dx + mid, a.dy, b.dx - mid, b.dy, b.dx, b.dy);
    }
    canvas
      ..drawPath(
        line.shift(const Offset(0, 1.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = color.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    paintGlossSurface(
      canvas,
      Rect.fromCircle(center: at(values.length - 1), radius: 4),
      glossGelOf(color),
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.color != color || !listEquals(old.values, values);
}

// The outline of a slice of a ring [width] wide, for a glow that needs no blur.
class _SliceShape extends ShapeBorder {
  const _SliceShape(this.start, this.sweep, this.width);

  final double start, sweep, width;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..arcTo(rect, start, sweep, true)
    ..arcTo(rect.deflate(width), start + sweep, -sweep, false)
    ..close();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _SliceShape &&
      other.start == start &&
      other.sweep == sweep &&
      other.width == width;

  @override
  int get hashCode => Object.hash(start, sweep, width);
}
