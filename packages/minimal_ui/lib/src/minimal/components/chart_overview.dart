/// A small chart of everything, below charts that people zoom in.
library;

import 'dart:ui' show ClipOp, PointMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../theme.dart';
import 'series_charts.dart';

/// A small chart of everything, for below a [MinimalLineChart], a
/// [MinimalAreaChart] or a [MinimalBarChart] with the same [range]. A window
/// shows which part is in view.
///
/// People drag the window or one of its two ends, or press where it should go.
///
/// ```dart
/// MinimalChartOverview(range: range, series: [MinimalChartSeries('Visits', daily)], labels: days)
/// ```
class MinimalChartOverview extends StatefulWidget {
  /// An overview of [series].
  const MinimalChartOverview({
    super.key,
    required this.range,
    required this.series,
    this.labels,
    this.height = 40,
    this.semanticLabel,
  });

  /// Which part is in view, as the charts have it.
  final RawChartRangeController range;

  /// The series.
  final List<MinimalChartSeries> series;

  /// A label for each value, as the charts have them. A screen reader says the
  /// range with them.
  final List<String>? labels;

  /// The height.
  final double height;

  /// The name for a screen reader; null uses the names of the [series].
  final String? semanticLabel;

  @override
  State<MinimalChartOverview> createState() => _MinimalChartOverviewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawChartRangeController>('range', range))
      ..add(IterableProperty<MinimalChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 40))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _MinimalChartOverviewState extends State<MinimalChartOverview> {
  // The lines, which stay while only the window moves.
  RawChartDetails? _chart;
  List<List<List<Offset>>> _lines = const [];

  List<List<List<Offset>>> _linesOf(RawChartDetails chart) {
    if (chart != _chart) {
      _chart = chart;
      _lines = [for (var i = 0; i < chart.series.length; i++) chart.linesOf(i)];
    }
    return _lines;
  }

  @override
  Widget build(BuildContext context) {
    final MinimalChartOverview(
      :range,
      :series,
      :labels,
      :height,
      :semanticLabel,
    ) = widget;
    final t = context.minimalTheme;
    final palette = minimalChartPalette(t, count: series.length);
    final colours = [
      for (final (i, s) in series.indexed) s.color ?? palette[i],
    ];
    return SizedBox(
      height: height,
      child: RawChartOverview(
        range: range,
        series: [
          for (final s in series)
            RawChartSeries(
              label: s.name,
              points: [
                for (final (i, v) in s.values.indexed)
                  RawChartPoint(i.toDouble(), v),
              ],
            ),
        ],
        semanticLabel:
            semanticLabel ?? [for (final s in series) s.name].join(', '),
        yIncludesZero: false,
        // Half a handle beside the window, and a little air above the line.
        padding: const EdgeInsets.symmetric(horizontal: _grip / 2),
        formatX: (x) {
          final i = x.round();
          return labels != null && i >= 0 && i < labels.length
              ? labels[i]
              : RawWidgetsLocalizations.of(context).formatDecimal(i + 1);
        },
        builder: (context, overview) => CustomPaint(
          size: overview.chart.size,
          painter: _OverviewPainter(
            overview,
            lines: _linesOf(overview.chart),
            colours: colours,
            frame: minimalFrame(
              t.shapes.small,
              side: minimalLineSide(t.border, t.hairline),
            ),
            window: minimalFrame(
              t.shapes.small,
              fill: t.foreground.withValues(alpha: 0.06),
              side: minimalLineSide(t.textTertiary, t.hairline),
            ),
          ),
        ),
        partBuilder: (context, part, states) {
          final focused = states.contains(WidgetState.focused);
          if (part == RawChartOverviewPart.window) {
            return !focused
                ? const SizedBox.expand()
                : DecoratedBox(
                    decoration: minimalFrame(
                      t.shapes.small,
                      side: minimalLineSide(t.ring, t.focusWidth),
                    ),
                  );
          }
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          return Center(
            child: Container(
              width: _grip,
              height: 18,
              decoration: minimalFrame(
                const StadiumBorder(),
                fill: t.card,
                side: focused
                    ? minimalLineSide(t.ring, t.focusWidth)
                    : minimalLineSide(
                        active ? t.foreground : t.mutedForeground,
                        1.5,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The width of the grip at each end of the window.
  static const double _grip = 8;
}

/// The lines of everything, faint outside the window.
class _OverviewPainter extends CustomPainter {
  _OverviewPainter(
    this.overview, {
    required this.lines,
    required this.colours,
    required this.frame,
    required this.window,
  });

  final RawChartOverviewDetails overview;

  /// The lines of each series.
  final List<List<List<Offset>>> lines;
  final List<Color> colours;
  final Decoration frame;
  final Decoration window;

  void _box(Canvas canvas, Rect rect, Decoration decoration) {
    final painter = decoration.createBoxPainter();
    painter.paint(canvas, rect.topLeft, ImageConfiguration(size: rect.size));
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final chart = overview.chart;
    _box(canvas, chart.plotArea, frame);
    _box(canvas, overview.window, window);
    // The lines keep off the frame.
    final area = chart.plotArea;
    canvas
      ..save()
      ..clipPath(frame.getClipPath(area.deflate(1), TextDirection.ltr));
    final air = 4 / (area.height == 0 ? 1 : area.height);
    canvas
      ..save()
      ..translate(0, area.top + area.height * air)
      ..scale(1, 1 - 2 * air)
      ..translate(0, -area.top);
    for (final (within, alpha) in [(false, 0.4), (true, 1.0)]) {
      canvas
        ..save()
        ..clipRect(
          overview.window,
          clipOp: within ? ClipOp.intersect : ClipOp.difference,
        );
      for (final (i, colour) in colours.indexed) {
        for (final line in lines[i]) {
          canvas.drawPoints(
            PointMode.polygon,
            line,
            Paint()
              ..strokeWidth = 1
              ..color = colour.withValues(alpha: colour.a * alpha),
          );
        }
      }
      canvas.restore();
    }
    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_OverviewPainter old) => true;
}
