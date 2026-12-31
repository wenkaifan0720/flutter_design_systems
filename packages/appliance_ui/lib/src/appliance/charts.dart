/// Charts on a display: [ApplianceLineChart], [ApplianceAreaChart],
/// [ApplianceBarChart], [ApplianceDonutChart] and [ApplianceSparkline]. The
/// pointer or the arrow keys pick a point, whose values then show. A screen
/// reader reads the values.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'containers.dart';
import 'feedback.dart';
import 'localizations.dart';
import 'material.dart';
import 'shared/glyphs.dart';
import 'shared/window.dart';
import 'theme.dart';

/// A series of values in a chart, with a name.
@immutable
class ApplianceChartSeries {
  /// The series [values], called [label], with a value for each label of the
  /// chart.
  const ApplianceChartSeries(this.label, this.values, {this.color});

  /// The name, below the chart and beside a picked value.
  final String label;

  /// A value for each label of the chart.
  final List<double> values;

  /// The colour; null uses the theme's, by the place in the list.
  final Color? color;
}

// Whether the display is a pale LCD (in light mode) rather than smoked glass.
bool _lcd(ApplianceColors c) => c.display.computeLuminance() > 0.4;

// The display's faint words (the scale, a caption): [strength] on
// the glass, stronger on the LCD, where dark ink fades faster.
Color _faint(ApplianceColors c, double strength) => c.onDisplay.withValues(
  alpha: _lcd(c) ? math.max(strength, 0.76) : strength,
);

/// How the charts write a value: in the user's digits, with up to three
/// decimals beside a picked point.
const RawChartValueFormat _values = RawChartValueFormat();

/// The display of a chart.
class _Window extends StatelessWidget {
  const _Window({
    required this.height,
    required this.child,
    required this.focused,
    required this.style,
  });

  final double height;
  final Widget child;
  final bool focused;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    // A style's sizes hold the window: its height, and a width of its own.
    final box = layered.sizeOf(Size(0, height));
    return SizedBox(
      width: (layered.fixedSize?.width.isFinite ?? false) ? box.width : null,
      height: box.height,
      child: ApplianceSurface(
        decoration: layered.on(
          applianceWindowDecoration(
            theme,
            ApplianceSurfaceDecoration.well(
              c,
              fill: c.display,
              radius: theme.radiusWell,
            ).copyWith(focus: focused ? c.focus : c.focus.withValues(alpha: 0)),
          ),
        ),
        child: applianceWindowFigures(
          theme,
          Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  ApplianceSpacing.medium,
                  ApplianceSpacing.medium,
                  ApplianceSpacing.medium,
                  ApplianceSpacing.small,
                ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// What a chart shows while it loads or when it is empty.
class _Idle extends StatelessWidget {
  const _Idle({required this.loading, required this.emptyLabel});

  final bool loading;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return Center(
      child: loading
          ? ApplianceProgressRing(
              semanticLabel: RawWidgetsLocalizations.of(context).loadingLabel,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The dashes are a reading, not words: they keep their
                // size as the text grows, so the words under them fit.
                ExcludeSemantics(
                  child: Text(
                    '- - -',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.display.copyWith(
                      color: c.onDisplay.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                const SizedBox(height: ApplianceSpacing.tight),
                Text(
                  emptyLabel,
                  style: theme.textTheme.secondary.copyWith(
                    color: _faint(c, 0.7),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The names of the series below a chart, each with a light in its colour.
class _Legend extends StatelessWidget {
  const _Legend({required this.entries, this.textStyle});

  final List<(String, Color)> entries;

  // The chart style's words, over the legend's.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: ApplianceSpacing.regular,
        runSpacing: ApplianceSpacing.tight,
        children: [
          for (final (label, color) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ApplianceLamp(lit: true, color: color, size: 8),
                const SizedBox(width: ApplianceSpacing.small),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.secondary
                        .copyWith(color: theme.colors.textMuted)
                        .merge(textStyle),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// How a [_SeriesChart] draws its series.
enum _Mark { line, area, bar }

/// A line, area or bar chart, with the values of the picked point.
class _SeriesChart extends StatefulWidget {
  const _SeriesChart({
    required this.mark,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    required this.height,
    required this.valueText,
    required this.loading,
    required this.emptyLabel,
    required this.style,
    required this.showTableToggle,
    required this.labelHeader,
  });

  final _Mark mark;
  final List<String> labels;
  final List<ApplianceChartSeries> series;
  final String semanticLabel;
  final double height;
  final String Function(double value)? valueText;
  final bool loading;
  final String? emptyLabel;
  final ApplianceStyle? style;
  final bool showTableToggle;
  final String? labelHeader;

  @override
  State<_SeriesChart> createState() => _SeriesChartState();
}

class _SeriesChartState extends State<_SeriesChart> {
  // The keys' focus shows on the reading they are on (ui_core's focused
  // state, the keyboard's only), never round the window.
  final FocusNode _focus = FocusNode(debugLabel: 'ApplianceChart');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  String _text(double v) =>
      widget.valueText?.call(v) ??
      _values.format(v, RawWidgetsLocalizations.of(context));

  int get _count => widget.labels.length;

  bool get _empty =>
      _count == 0 ||
      widget.series.isEmpty ||
      widget.series.every((s) => s.values.isEmpty);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The axes' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _chart(context),
  );

  Widget _chart(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final traces = applianceTraces(c, count: widget.series.length);
    final colours = [
      for (final (i, s) in widget.series.indexed) s.color ?? traces[i],
    ];
    if (widget.loading || _empty) {
      final emptyLabel =
          widget.emptyLabel ??
          RawWidgetsLocalizations.of(context).emptyValueLabel;
      // Nothing to pick: the window says why.
      return RawChartBounds(
        plotHeight: widget.height,
        child: Semantics(
          container: true,
          label: widget.loading
              ? widget.semanticLabel
              : '${widget.semanticLabel}, $emptyLabel',
          child: _Window(
            height: widget.height,
            focused: false,
            style: widget.style,
            child: ExcludeSemantics(
              excluding: !widget.loading,
              child: _Idle(loading: widget.loading, emptyLabel: emptyLabel),
            ),
          ),
        ),
      );
    }
    final scale = MediaQuery.textScalerOf(context);
    // The scale's and the legend's words in a style's textStyle.
    final words = RawStyleOf([widget.style, theme.chartStyle], const {});
    final axisStyle = words.text(
      theme.textTheme.legend.copyWith(color: _faint(c, 0.6)),
    );
    final line = applianceLabelSize(
      context,
      RawWidgetsLocalizations.of(context).formatDecimal(0),
      axisStyle,
    ).height;
    final factor = scale.scale(axisStyle.fontSize!) / axisStyle.fontSize!;
    final foot = math.max(18.0, line + 2);
    final labelWidths = [
      for (final label in widget.labels)
        applianceLabelSize(context, label, axisStyle).width,
    ];
    final data = [
      for (final s in widget.series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, v) in s.values.take(_count).indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ];
    final xAxis = widget.mark == _Mark.bar
        ? RawChartXAxis.band
        : RawChartXAxis.linear;
    String label(double x) {
      final i = x.round();
      return i >= 0 && i < _count ? widget.labels[i] : '';
    }

    Widget chartOf(VoidCallback showTable) => RawChart(
      onShowTable: showTable,
      semanticLabel: widget.semanticLabel,
      series: data,
      xAxis: xAxis,
      categories: widget.labels,
      formatX: label,
      formatY: widget.valueText,
      valueFormat: _values,
      tickCount: 4,
      // The scale's figures at the start, as wide as the widest of them
      // needs; the labels at the foot.
      yLabelGutter: (ticks) => math.max(
        34 * factor,
        RawScaleTick.widestLabel(
              ticks,
              style: axisStyle,
              textScaler: scale,
              textDirection: Directionality.of(context),
            ) +
            8,
      ),
      padding: EdgeInsetsDirectional.only(
        top: 4 + (line - 16).clamp(0.0, double.infinity) / 2,
        bottom: foot,
      ),
      focusNode: _focus,
      builder: (context, chart) {
        // The keys' place before their first arrow is the first reading.
        final keys = chart.states.contains(WidgetState.focused);
        final at = chart.active?.index ?? (keys ? 0 : null);
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SeriesPainter(
                  mark: widget.mark,
                  chart: chart,
                  colours: colours,
                  grid: c.onDisplay.withValues(alpha: 0.14),
                  scale: axisStyle,
                  textScaler: scale,
                  direction: Directionality.of(context),
                  labelWidths: labelWidths,
                  labelSpacing: 44 * factor,
                  labels: widget.labels,
                  foot: foot,
                  glass: c.display,
                  slot: c.onDisplay.withValues(alpha: _lcd(c) ? 0.09 : 0.1),
                  signal: c.displaySignal,
                  focus: keys ? c.focus : null,
                ),
              ),
            ),
            if (at != null && at < _count)
              // The readout stands on the far side from its point, so the
              // point and its neighbours show.
              _farFrom(
                chart,
                at,
                _Readout(
                  title: widget.labels[at],
                  lines: [
                    for (final (i, s) in widget.series.indexed)
                      if (at < s.values.length)
                        (s.label, _text(s.values[at]), colours[i]),
                  ],
                ),
              ),
          ],
        );
      },
    );
    return _WithTable(
      height: widget.height,
      toggle: widget.showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: xAxis,
        categories: widget.labels,
        formatX: label,
        formatY: widget.valueText,
        valueFormat: _values,
        xHeader: widget.labelHeader ?? '',
        semanticLabel: widget.semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: _Window(
              height: widget.height,
              focused: false,
              style: widget.style,
              child: chartOf(showTable),
            ),
          ),
          if (widget.series.length > 1) ...[
            const SizedBox(height: ApplianceSpacing.small),
            ExcludeSemantics(
              child: _Legend(
                textStyle: words.textStyle,
                entries: [
                  for (final (i, s) in widget.series.indexed)
                    (s.label, colours[i]),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A chart with its values as a table below. A screen reader's "Show data
/// table" opens it, and with [toggle] so does a section below the chart.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  // The height of the plot, which gives way in a short box; 0 for a pie.
  final double height;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: ApplianceSpacing.small),
          ApplianceDisclosure(
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            open: _open,
            onChanged: (open) => setState(() => _open = open),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.table(),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A cell of a chart's table.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = ApplianceTheme.of(context);
  final c = theme.colors;
  final t = theme.textTheme;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: cell.isHeader ? c.textMuted : c.hairline),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ApplianceSpacing.small,
        vertical: ApplianceSpacing.tight + 2,
      ),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? t.legend.copyWith(color: c.textMuted)
            : t.secondary.copyWith(
                color: c.text,
                fontFeatures: numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
      ),
    ),
  );
}

/// [child] at the top of [chart], on the side away from the picked point [at].
Widget _farFrom(RawChartDetails chart, int at, Widget child) {
  final plot = chart.plotArea;
  final left = chart.x.map(at.toDouble()) > plot.center.dx;
  return Positioned(
    top: 0,
    left: left ? plot.left : null,
    right: left ? null : chart.size.width - plot.right,
    child: child,
  );
}

/// The label and the values of the picked point.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.lines});

  final String title;
  final List<(String, String, Color)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ApplianceSpacing.small,
        vertical: ApplianceSpacing.tight,
      ),
      decoration: BoxDecoration(
        color: Color.lerp(c.display, c.onDisplay, 0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c.onDisplay.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: t.legend.copyWith(color: _faint(c, 0.7))),
          for (final (label, value, color) in lines)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: ApplianceSpacing.tight),
                Flexible(
                  child: Text(
                    lines.length > 1 ? '$label  $value' : value,
                    style: t.secondary.copyWith(
                      color: c.onDisplay,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _SeriesPainter extends CustomPainter {
  _SeriesPainter({
    required this.mark,
    required this.chart,
    required this.colours,
    required this.grid,
    required this.scale,
    required this.textScaler,
    required this.direction,
    required this.labelWidths,
    required this.labelSpacing,
    required this.labels,
    required this.foot,
    required this.glass,
    required this.slot,
    required this.signal,
    required this.focus,
  });

  final _Mark mark;

  // ui_core's plot, scales, ticks, the values as drawn and the pick.
  final RawChartDetails chart;
  final List<Color> colours;
  final Color grid;
  final TextStyle scale;
  final TextScaler textScaler;
  final TextDirection direction;
  // What each label takes, and the least from one's middle to the next's.
  final List<double> labelWidths;
  final double labelSpacing;
  final List<String> labels;
  final double foot;
  final Color glass;
  // A bar's slot in the glass, and the light of the reading picked.
  final Color slot;
  final Color signal;
  // The keys' focus, the lamp lit behind the reading they are on; null
  // while it doesn't show.
  final Color? focus;

  // [within]: the start and the end the words keep between (a label at
  // either end of the plot stays on the glass, clear of the scale's figures,
  // rather than running under them or off the edge).
  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    double align = 0,
    (double, double)? within,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: scale),
      textDirection: direction,
      textScaler: textScaler,
    )..layout();
    var left = at.dx - tp.width * align;
    if (within case (final start, final end)) {
      left = left.clamp(start, math.max(start, end - tp.width));
    }
    tp
      ..paint(canvas, Offset(left, at.dy - tp.height / 2))
      ..dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plotArea;
    final rtl = chart.x.end < chart.x.start;
    final count = labels.length;
    final series = [
      for (final s in chart.series) [for (final p in s.points) p.y ?? 0.0],
    ];
    double y(double v) => chart.y.map(v);
    double x(int i) => chart.x.map(i.toDouble());

    // The scale: faint rules across the glass, their figures at the side.
    final rule = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final tick in chart.yTicks) {
      final yy = tick.position;
      canvas.drawLine(Offset(plot.left, yy), Offset(plot.right, yy), rule);
      _text(
        canvas,
        tick.label,
        Offset(rtl ? plot.right + 6 : plot.left - 6, yy),
        align: rtl ? 0 : 1,
      );
    }
    // The floor: the scale's nought in the display's ink.
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      Paint()
        ..color = grid.withValues(alpha: math.min(1.0, grid.a * 3))
        ..strokeWidth = 1,
    );
    // The labels under it: every one that fits, within the glass's width, so
    // the first and last stand clear of the scale's figures at its side.
    var every = math.max(
      1,
      (count * labelSpacing / math.max(plot.width, 1)).ceil(),
    );
    // A label held in at either end stands nearer its neighbour.
    double centre(int i) {
      final start = plot.left + labelWidths[i] / 2;
      return x(i)
          .clamp(start, math.max(start, plot.right - labelWidths[i] / 2));
    }

    bool crowded(int every) {
      for (var i = every; i < count; i += every) {
        final before = i - every;
        if ((centre(i) - centre(before)).abs() <
            (labelWidths[before] + labelWidths[i]) / 2 + 8) {
          return true;
        }
      }
      return false;
    }

    while (every < count && crowded(every)) {
      every++;
    }
    for (var i = 0; i < count; i += every) {
      _text(
        canvas,
        labels[i],
        Offset(x(i), size.height - foot / 2 + 2),
        align: 0.5,
        within: (plot.left, plot.right),
      );
    }
    // The cursor at the readout's point; the keys' place before their first
    // arrow is the first reading.
    final cursor = chart.active?.index ?? (focus != null ? 0 : null);
    if (cursor != null && cursor < count) {
      canvas.drawLine(
        Offset(x(cursor), plot.top),
        Offset(x(cursor), plot.bottom),
        Paint()
          ..color = signal
          ..strokeWidth = 1,
      );
    }
    if (mark == _Mark.bar) {
      final n = series.length;
      final band = (chart.x as RawBandScale).step.abs();
      final gap = band * 0.24;
      final w = (band - gap) / n;
      const corner = Radius.circular(2);
      for (final (si, values) in series.indexed) {
        for (var i = 0; i < math.min(count, values.length); i++) {
          final left = rtl
              ? x(i) + band / 2 - gap / 2 - w * (si + 1)
              : x(i) - band / 2 + gap / 2 + w * si;
          final across = (left + 0.5, left + w - 0.5);
          // The slot sunk in the glass, the plot's height: the reading's
          // place, lit or not. Under the keys the slot of the reading they
          // are on is backlit in the focus lamp's colour, as a lit segment
          // glows behind the glass; nothing is drawn round it.
          final slotBox = RRect.fromLTRBR(
            across.$1,
            plot.top,
            across.$2,
            plot.bottom,
            corner,
          );
          canvas.drawRRect(slotBox, Paint()..color = slot);
          final lamp = focus;
          if (lamp != null && cursor == i) {
            canvas
              ..save()
              ..clipRRect(RawClipRRect.outlineOf(slotBox))
              ..drawRRect(
                slotBox,
                Paint()
                  ..shader = RawLinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      lamp.withValues(alpha: 0.2),
                      lamp.withValues(alpha: 0.55),
                    ],
                  ).createShader(slotBox.outerRect),
              )
              ..restore();
          }
          // The reading in the display's ink; nought a stub at the slot's
          // floor, told from a missing one.
          final top = math.min(y(values[i]), plot.bottom - 2);
          final picked = cursor == i;
          final bar = RRect.fromLTRBR(
            across.$1,
            top,
            across.$2,
            plot.bottom,
            corner,
          );
          canvas.drawRRect(
            bar,
            Paint()..color = picked && n == 1 ? signal : colours[si],
          );
          // Grouped, the picked group's bars keep their inks and take the
          // signal's cap.
          if (picked && n > 1) {
            canvas.drawRRect(
              RRect.fromLTRBR(
                across.$1,
                top,
                across.$2,
                math.min(plot.bottom, top + 3),
                corner,
              ),
              Paint()..color = signal,
            );
          }
        }
      }
      return;
    }
    for (final (si, values) in series.indexed) {
      final n = math.min(count, values.length);
      if (n == 0) continue;
      final path = Path()..moveTo(x(0), y(values[0]));
      for (var i = 1; i < n; i++) {
        path.lineTo(x(i), y(values[i]));
      }
      if (mark == _Mark.area) {
        final fill = Path.from(path)
          ..lineTo(x(n - 1), plot.bottom)
          ..lineTo(x(0), plot.bottom)
          ..close();
        canvas.drawPath(
          fill,
          Paint()
            ..shader = RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colours[si].withValues(alpha: 0.38),
                colours[si].withValues(alpha: 0.04),
              ],
            ).createShader(plot),
        );
      }
      // A soft glow under the trace, then the trace.
      canvas
        ..drawPath(
          path,
          Paint()
            ..color = colours[si].withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          path,
          Paint()
            ..color = colours[si]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
      if (cursor != null && cursor < n) {
        final p = Offset(x(cursor), y(values[cursor]));
        // Under the keys the reading's lamp lights: it glows behind the
        // glass in the focus lamp's colour. Nothing is drawn round it.
        final lamp = focus;
        if (lamp != null) {
          paintSoftShadow(
            canvas,
            RRect.fromRectXY(Rect.fromCircle(center: p, radius: 9), 9, 9),
            color: lamp.withValues(alpha: 0.55),
            sigma: 4,
          );
        }
        canvas
          ..drawCircle(p, lamp != null ? 6 : 5, Paint()..color = signal)
          ..drawCircle(p, 3, Paint()..color = glass)
          ..drawCircle(p, 2, Paint()..color = colours[si]);
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) => true;
}

/// A line chart.
///
/// ```dart
/// ApplianceLineChart(semanticLabel: 'Spending by month', labels: const ['Jun', 'Jul', 'Aug'], series: const [ApplianceChartSeries('Spent', [42, 58, 51])])
/// ```
class ApplianceLineChart extends StatelessWidget {
  /// A line chart of [series], with a point for each of [labels].
  const ApplianceLineChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.emptyLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the points, along the bottom.
  final List<String> labels;

  /// The series, each a line.
  final List<ApplianceChartSeries> series;

  /// The name for a screen reader, as what the chart shows.
  final String semanticLabel;

  /// The height.
  final double height;

  /// Writes a value, as "£42"; null writes the number in the user's language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading.
  final bool loading;

  /// The text of a chart without values; null says "Empty" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [ApplianceThemeData.chartStyle].
  final ApplianceStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _SeriesChart(
    mark: _Mark.line,
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    valueText: valueText,
    loading: loading,
    emptyLabel: emptyLabel,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties.add(IntProperty('series', series.length));
  }
}

/// An area chart: lines with a faint light below them.
///
/// ```dart
/// ApplianceAreaChart(semanticLabel: 'Orders by week', labels: const ['W1', 'W2', 'W3'], series: const [ApplianceChartSeries('Orders', [12, 18, 15])])
/// ```
class ApplianceAreaChart extends StatelessWidget {
  /// An area chart of [series], with a point for each of [labels].
  const ApplianceAreaChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.emptyLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the points, along the bottom.
  final List<String> labels;

  /// The series, each a line with an area below.
  final List<ApplianceChartSeries> series;

  /// The name for a screen reader, as what the chart shows.
  final String semanticLabel;

  /// The height.
  final double height;

  /// Writes a value, as "£42"; null writes the number in the user's language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading.
  final bool loading;

  /// The text of a chart without values; null says "Empty" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [ApplianceThemeData.chartStyle].
  final ApplianceStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _SeriesChart(
    mark: _Mark.area,
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    valueText: valueText,
    loading: loading,
    emptyLabel: emptyLabel,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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

/// A bar chart, with the bars of all series side by side at each label.
///
/// ```dart
/// ApplianceBarChart(semanticLabel: 'Items by room', labels: const ['Kitchen', 'Hall'], series: const [ApplianceChartSeries('Items', [14, 6])])
/// ```
class ApplianceBarChart extends StatelessWidget {
  /// A bar chart of [series], with a group of bars for each of [labels].
  const ApplianceBarChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.emptyLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the groups, along the bottom.
  final List<String> labels;

  /// The series, each a bar in every group.
  final List<ApplianceChartSeries> series;

  /// The name for a screen reader, as what the chart shows.
  final String semanticLabel;

  /// The height.
  final double height;

  /// Writes a value, as "£42"; null writes the number in the user's language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading.
  final bool loading;

  /// The text of a chart without values; null says "Empty" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [ApplianceThemeData.chartStyle].
  final ApplianceStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _SeriesChart(
    mark: _Mark.bar,
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    valueText: valueText,
    loading: loading,
    emptyLabel: emptyLabel,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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

/// A pie chart as a ring, with the total or the picked slice in the middle
/// and the share of each slice beside it.
///
/// ```dart
/// ApplianceDonutChart(semanticLabel: 'Spending by room', slices: const [('Kitchen', 120), ('Hall', 40)])
/// ```
class ApplianceDonutChart extends StatefulWidget {
  /// A ring of [slices].
  const ApplianceDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 168,
    this.valueText,
    this.loading = false,
    this.emptyLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name and the value of each slice.
  final List<(String label, double value)> slices;

  /// The name for a screen reader, as what the chart shows.
  final String semanticLabel;

  /// The width and height.
  final double size;

  /// Writes a value, as "£42"; null writes the number in the user's language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading.
  final bool loading;

  /// The text of a chart without values; null says "Empty" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [ApplianceThemeData.chartStyle].
  final ApplianceStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  State<ApplianceDonutChart> createState() => _ApplianceDonutChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties.add(IntProperty('slices', slices.length));
  }
}

class _ApplianceDonutChartState extends State<ApplianceDonutChart> {
  // The keys' focus shows on the slice they are on (ui_core's focused
  // state, the keyboard's only), never round the window.
  final FocusNode _focus = FocusNode(debugLabel: 'ApplianceDonutChart');

  // The slice picked, for the legend.
  int? _at;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  double get _total =>
      widget.slices.fold<double>(0, (sum, s) => sum + math.max(0.0, s.$2));

  String _share(double v) =>
      RawWidgetsLocalizations.of(context)
          .formatPercent(_total <= 0 ? 0 : v / _total);

  String _text(double v) =>
      widget.valueText?.call(v) ??
      _values.format(v, RawWidgetsLocalizations.of(context));

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final look = RawStyleOf([widget.style, theme.chartStyle], const {});
    final empty = widget.slices.isEmpty || _total <= 0;
    final at = empty ? null : _at;
    final colours = applianceTraces(c, count: widget.slices.length);
    final slices = [
      for (final (label, value) in widget.slices)
        RawPieSlice(label: label, value: math.max(0.0, value)),
    ];
    Widget chartOf(VoidCallback showTable) {
      final Widget ring;
      if (widget.loading || empty) {
        final emptyLabel =
            widget.emptyLabel ??
            RawWidgetsLocalizations.of(context).emptyValueLabel;
        // Nothing to pick: the window says why.
        ring = Semantics(
          container: true,
          label: widget.loading
              ? widget.semanticLabel
              : '${widget.semanticLabel}, $emptyLabel',
          child: ExcludeSemantics(
            excluding: !widget.loading,
            child: _Idle(loading: widget.loading, emptyLabel: emptyLabel),
          ),
        );
      } else {
        ring = RawPieChart(
          onShowTable: showTable,
          semanticLabel: widget.semanticLabel,
          slices: slices,
          holeRadius: 0.5,
          formatValue: _text,
          focusNode: _focus,
          onActiveSliceChanged: (i) => setState(() => _at = i),
          builder: (context, pie) {
            // The keys' place before their first arrow is the first slice.
            final keys = pie.states.contains(WidgetState.focused);
            final a = pie.active ?? (keys ? 0 : null);
            return CustomPaint(
              painter: _DonutPainter(
                pie: pie,
                colours: colours,
                slot: c.onDisplay.withValues(alpha: 0.08),
                focus: keys ? c.focus : null,
              ),
              child: Center(
                // Inside the hole, whatever the text size.
                child: SizedBox.square(
                  dimension: pie.holeRadius * math.sqrt2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          a == null
                              ? _text(_total)
                              : _share(widget.slices[a].$2),
                          style: look.text(
                            t.figure.copyWith(color: c.onDisplay),
                          ),
                        ),
                        Text(
                          a == null
                              ? ApplianceLocalizations.of(context).totalLabel
                              : widget.slices[a].$1,
                          style: t.legend.copyWith(color: _faint(c, 0.65)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }
      return Wrap(
        spacing: ApplianceSpacing.large,
        runSpacing: ApplianceSpacing.regular,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: widget.size,
            child: _Window(
              height: widget.size,
              focused: false,
              style: widget.style,
              child: ring,
            ),
          ),
          if (!empty)
            ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (label, value)) in widget.slices.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: ApplianceSpacing.tight,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ApplianceLamp(lit: true, color: colours[i], size: 8),
                          const SizedBox(width: ApplianceSpacing.small),
                          // The figures drop under a name they don't fit beside.
                          Flexible(
                            child: Wrap(
                              spacing: ApplianceSpacing.small,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  label,
                                  style: look.text(
                                    t.secondary.copyWith(
                                      color: c.text,
                                      fontWeight: at == i
                                          ? FontWeight.w600
                                          : null,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${_text(value)} · ${_share(value)}',
                                  style: look.text(
                                    t.secondary.copyWith(
                                      color: c.textMuted,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      );
    }

    return _WithTable(
      toggle: widget.showTableToggle && !widget.loading && !empty,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: _text,
        valueFormat: _values,
        xHeader: widget.labelHeader ?? '',
        semanticLabel: widget.semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: chartOf,
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.pie,
    required this.colours,
    required this.slot,
    required this.focus,
  });

  // ui_core's centre, radius, angles (counter-clockwise right to left) and
  // the pick.
  final RawPieChartDetails pie;
  final List<Color> colours;
  final Color slot;
  // The keys' focus, the lamp lit behind the slice they are on; null while
  // it doesn't show.
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 18.0;
    final rect = Rect.fromCircle(
      center: pie.centre,
      radius: pie.radius - width / 2 - 2,
    );
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..color = slot
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    // The keys' place before their first arrow is the first slice.
    final at = pie.active ?? (focus != null ? 0 : null);
    for (final (i, s) in pie.slices.indexed) {
      // A hair's gap at each end of a slice.
      final sign = s.sweepAngle.isNegative ? -1.0 : 1.0;
      final sweep = math.max(0.0, s.sweepAngle.abs() - 0.04);
      if (sweep == 0) continue;
      final lamp = focus;
      if (lamp != null && at == i) {
        // Under the keys the slice is backlit: the focus lamp's colour
        // glows behind it through the glass. Nothing is drawn round it.
        paintSoftShadow(
          canvas,
          RRect.fromRectAndRadius(
            rect.inflate(2 + (width + 10) / 2),
            Radius.zero,
          ),
          shape: _SliceShape(
            s.startAngle + 0.02 * sign,
            sweep * sign,
            width + 10,
          ),
          color: lamp.withValues(alpha: 0.6),
          sigma: 5,
        );
      }
      final lit = at == null || at == i;
      canvas.drawArc(
        at == i ? rect.inflate(2) : rect,
        s.startAngle + 0.02 * sign,
        sweep * sign,
        false,
        Paint()
          ..color = colours[i].withValues(alpha: lit ? 0.95 : 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = at == i ? width + 4 : width,
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

/// A small line without a frame, to show the trend beside a number. A light
/// marks the last value.
///
/// ```dart
/// const ApplianceSparkline(values: [3, 5, 4, 7, 6, 9], semanticLabel: 'Orders this week, rising')
/// ```
class ApplianceSparkline extends StatelessWidget {
  /// A line of [values].
  const ApplianceSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 72,
    this.height = 24,
    this.style,
  });

  /// The values, the oldest first.
  final List<double> values;

  /// The name for a screen reader, as what the line shows and whether it rises
  /// or falls.
  final String semanticLabel;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// Its style, over [ApplianceThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).chartStyle,
    ], const {});
    final c = ApplianceTheme.of(context).colors;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.fromSize(
          size: look.sizeOf(Size(width, height)),
          child: CustomPaint(
            painter: _SparkPainter(
              values: values,
              line: look.foregroundColor ?? c.textMuted,
              lamp: c.signal,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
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
  _SparkPainter({
    required this.values,
    required this.line,
    required this.lamp,
    required this.rtl,
  });

  final List<double> values;
  final Color line;
  final Color lamp;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    final n = values.length;
    Offset p(int i) {
      final f = n == 1 ? 1.0 : i / (n - 1);
      final x = 3 + (size.width - 6) * (rtl ? 1 - f : f);
      final y = 3 + (size.height - 6) * (1 - (values[i] - lo) / span);
      return Offset(x, y);
    }

    final path = Path()..moveTo(p(0).dx, p(0).dy);
    for (var i = 1; i < n; i++) {
      path.lineTo(p(i).dx, p(i).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(p(n - 1), 3, Paint()..color = lamp);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) || old.line != line || old.rtl != rtl;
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
