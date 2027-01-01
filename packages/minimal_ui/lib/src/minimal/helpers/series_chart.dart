/// The chart that Minimal's lines, areas and zooming bars share.
library;

import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../components/charts.dart';
import '../components/feedback.dart';
import '../components/series_charts.dart';
import '../localizations.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'chart_figures.dart';
import 'chart_view.dart';
import 'controls.dart';
import 'styled.dart';

/// A round number near [rough], for the steps of a scale.
double _nice(double rough) {
  if (rough <= 0) return 1;
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final f = rough / power;
  final step = f <= 1
      ? 1
      : f <= 2
      ? 2
      : f <= 5
      ? 5
      : 10;
  return step * power;
}

/// The lowest and the highest value of the scale for [series], and its step.
// A line reads its values' own range, as Material's does; an area stands on
// zero, its fill meaning the whole of each value.
({double bottom, double top, double step}) _scaleOf(
  List<List<double>> series, {
  bool fromZero = true,
}) {
  final all = [for (final s in series) ...s];
  var lo = all.reduce(math.min);
  var hi = all.reduce(math.max);
  if (fromZero && lo > 0) lo = 0;
  if (hi == lo) hi = lo + 1;
  final step = _nice((hi - lo) / 4);
  return (
    bottom: (lo / step).floor() * step,
    top: (hi / step).ceil() * step,
    step: step,
  );
}

/// What stands for the values in a [MinimalSeriesChart].
enum MinimalSeriesKind {
  /// A line for each series.
  line,

  /// A line with a tint below it, which stands on zero.
  area,

  /// A bar for each value of the one series.
  bars,
}

/// A line, area or bar chart with a scale, labels, a readout and its table.
class MinimalSeriesChart extends StatefulWidget {
  /// A chart of [series].
  const MinimalSeriesChart({
    super.key,
    required this.kind,
    required this.series,
    required this.labels,
    required this.height,
    required this.semanticLabel,
    required this.format,
    required this.styles,
    required this.showTableToggle,
    required this.labelHeader,
    this.range,
    this.loading = false,
    this.emptyLabel,
    this.highlight,
    this.barFace,
  });

  /// What stands for the values.
  final MinimalSeriesKind kind;

  /// What is in view; null for a chart that doesn't zoom.
  final RawChartRangeController? range;

  /// Whether a button below the chart shows the table.
  final bool showTableToggle;

  /// The heading of the table's first column.
  final String? labelHeader;

  /// The series.
  final List<MinimalChartSeries> series;

  /// A label for each value.
  final List<String>? labels;

  /// The height of the plot; null uses the style's.
  final double? height;

  /// Its styles; the first that sets a property counts.
  final List<MinimalStyle?> styles;

  /// Whether the data is still loading.
  final bool loading;

  /// Shown when there are no values.
  final String? emptyLabel;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of a value; null writes it short.
  final String Function(double value)? format;

  /// The index of the bar in the text colour.
  final int? highlight;

  /// How a bar looks, and how the one in the text colour does.
  final Decoration Function(bool on)? barFace;

  @override
  State<MinimalSeriesChart> createState() => _MinimalSeriesChartState();
}

class _MinimalSeriesChartState extends State<MinimalSeriesChart> {
  // Whether the values show as a table under the chart.
  var _open = false;

  final _ChartWords _words = _ChartWords();

  // Whether the chart shows its focus.
  late final RawFocusShown _shown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  // A font arrived: the gutters and the laid words are measured again.
  void _fontsChanged() => setState(_words.dispose);

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    _shown.dispose();
    _words.dispose();
    super.dispose();
  }

  int get _count =>
      widget.series.fold(0, (n, s) => math.max(n, s.values.length));

  bool get _isBars => widget.kind == MinimalSeriesKind.bars;

  bool get _fromZero => widget.kind != MinimalSeriesKind.line;

  // A value in the readout: a bar's in full, as where it doesn't zoom.
  String _say(double v) =>
      widget.format?.call(v) ??
      (_isBars
          ? minimalPlainFigure(context, v)
          : minimalChartFigure(context, v));

  /// The least width of the scale's texts. Charts that zoom together have room for
  /// numbers in full, so that the same days stand below each other.
  double get _axis => widget.range == null ? 36 : 46;

  /// The gap between the scale's texts and the chart.
  static const double _figureGap = 6;

  /// The gap between the chart and its labels.
  static const double _labelGap = 6;

  /// The room above the chart for half a text of the scale, and below it for
  /// the labels.
  ({double head, double strip}) _bands(TextStyle figure, TextScaler scaler) {
    final tp = TextPainter(
      text: TextSpan(text: _say(0), style: figure),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final line = tp.height;
    tp.dispose();
    return (
      head: (line / 2).ceilToDouble(),
      strip: (_labelGap + line).ceilToDouble(),
    );
  }

  ({double bottom, double top, double step}) get _scale =>
      _scaleOf([for (final s in widget.series) s.values], fromZero: _fromZero);

  // The texts of the scale at [values]: short ones, or the numbers in full where
  // two of the short ones would be the same, such as 1.2k at 1,210 and 1,220.
  List<String> _figuresOf(List<double> values) {
    if (widget.format case final format?) return [...values.map(format)];
    final short = [for (final v in values) minimalChartFigure(context, v)];
    if (short.toSet().length == short.length) return short;
    final l = RawWidgetsLocalizations.of(context);
    var digits = 0;
    for (; digits < 6; digits++) {
      final size = (values[1] - values[0]) * math.pow(10, digits);
      if ((size - size.roundToDouble()).abs() < 1e-6) break;
    }
    return [for (final v in values) l.formatFigure(v, fractionDigits: digits)];
  }

  /// The room before the chart for the scale's texts, and after it for half a
  /// label.
  ({double axis, double end}) _gutters(TextStyle figure, TextScaler scaler) {
    final scale = _scale;
    double widest(Iterable<String> texts) => RawScaleTick.widestLabel(
      [
        for (final text in texts)
          RawScaleTick(value: 0, position: 0, label: text),
      ],
      style: figure,
      textScaler: scaler,
    );
    final figures = widest([
      ..._figuresOf([
        for (
          var v = scale.bottom;
          v <= scale.top + scale.step / 2;
          v += scale.step
        )
          v,
      ]),
      // Zoomed in, the steps are finer and may be written in full.
      if (widget.range != null && widget.format == null)
        for (final v in [scale.bottom, scale.top])
          RawWidgetsLocalizations.of(context)
              .formatFigure(v, fractionDigits: v.abs() < 100 ? 1 : 0),
    ]);
    final label = widest(_longest(widget.labels?.take(_count) ?? const []));
    return (
      axis: math.max(_axis, (figures + _figureGap).ceilToDouble()),
      end: (label / 2).ceilToDouble(),
    );
  }

  // Where all of it stands, within the room that the padding leaves.
  _Plot _plotOf(RawChartDetails chart, {required double room, int? at}) {
    final area = chart.plotArea;
    final zooms = widget.range != null;
    final RawScale y;
    final List<double> values;
    if (zooms) {
      y = chart.y;
      values = [for (final tick in chart.yTicks) tick.value];
    } else {
      final (:bottom, :top, :step) = _scale;
      y = RawLinearScale(
        min: bottom,
        max: top,
        start: area.bottom,
        end: area.top,
      );
      values = [for (var v = bottom; v <= top + step / 2; v += step) v];
    }
    final figures = _figuresOf(values);
    final x = chart.x;
    final n = _count;
    final pitch = n <= 1 ? 0.0 : (x.map(1) - x.map(0)).abs();

    // Labels: as many as fit, each centred on its own point. All of a chart are
    // evenly spaced and keep both ends. Where it moves, they are those of every
    // second, fifth or tenth value, which move with it.
    final names = widget.labels ?? const <String>[];
    final count = math.min(n, names.length);
    final (first, last) = chart.inView(0);
    final List<int> shown;
    if (!zooms) {
      shown = _evenLabels(count, pitch: pitch, room: room);
    } else {
      final every = _every(room / math.max(pitch, 1e-9));
      shown = [
        for (
          var i = (first / every).ceil() * every;
          i <= math.min(last, count - 1);
          i += every
        )
          i,
      ];
    }

    final bars = <_Bar>[];
    if (_isBars) {
      final all = widget.series.single.values;
      final width = math.min(MinimalBarChart.maxBarWidth, pitch * 0.6);
      final zero = y.map(0);
      // Of bars that are too thin to tell apart, the highest of every two
      // pixels.
      final every = math.max(1, (2 / math.max(pitch, 1e-9)).floor());
      final to = math.min(last + 1, all.length - 1);
      for (
        var i = math.max(0, first - 1) ~/ every * every;
        i <= to;
        i += every
      ) {
        var most = i;
        for (var j = i + 1; j < math.min(i + every, all.length); j++) {
          if (all[j].abs() > all[most].abs()) most = j;
        }
        final v = all[most];
        if (v == 0) continue;
        final tall = math.max(2.0, (y.map(v) - zero).abs());
        bars.add((
          rect: Rect.fromLTWH(
            x.map(i.toDouble()) - math.max(width, 1) / 2,
            v > 0 ? zero - tall : zero,
            math.max(width, 1),
            tall,
          ),
          index: most,
          hangs: v < 0,
        ));
      }
    }
    return _Plot(
      area: area,
      scale: [for (final (i, v) in values.indexed) (y.map(v), figures[i])],
      names: [for (final i in shown) (x.map(i.toDouble()), names[i])],
      lines: [
        if (!_isBars)
          for (final (i, s) in widget.series.indexed)
            if (zooms)
              chart.linesOf(i)
            else
              [
                [
                  for (final (i, v) in s.values.indexed)
                    Offset(x.map(i.toDouble()), y.map(v)),
                ],
              ],
      ],
      bars: bars,
      at: at == null ? null : x.map(at.toDouble()),
      picked: [
        if (!_isBars && at != null)
          for (final s in widget.series)
            at < s.values.length
                ? Offset(x.map(at.toDouble()), y.map(s.values[at]))
                : null,
      ],
      marked: chart.marked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(widget.styles, const {});
    final ruleColour = so.side?.color ?? so.sideColor ?? t.border;
    final ruleWidth = so.side?.width ?? t.hairline;
    final frame = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final palette = minimalChartPalette(t, count: widget.series.length);
    final barFace = widget.barFace;
    final colours = [
      for (final (i, s) in widget.series.indexed) s.color ?? palette[i],
    ];
    final legend = widget.series.length > 1
        ? Padding(
            padding: const EdgeInsets.only(bottom: MinimalSpacing.s12),
            child: _Legend(
              names: [for (final s in widget.series) s.name],
              colours: colours,
            ),
          )
        : null;
    final n = _count;
    final figure = so.textStyle == null && so.foregroundColor == null
        ? t.countFigure.c(t.mutedForeground)
        : so.text(t.countFigure, so.foregroundColor ?? t.mutedForeground);
    final scaler = MediaQuery.textScalerOf(context);
    final (:head, :strip) = _bands(figure, scaler);
    final height = widget.height ?? so.boxSize(const Size(0, 180)).height;
    // The box a loaded chart takes under its legend: the plot, half a
    // figure's line over it and the labels under it. Loading and empty
    // charts fill the same box, so nothing blank hangs below them.
    final whole = head + height + strip;
    final name =
        widget.semanticLabel ??
        [for (final s in widget.series) s.name].join(', ');
    final series = [
      for (final s in widget.series)
        RawChartSeries(
          label: s.name,
          points: [
            for (final (i, v) in s.values.indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ];
    final labels = widget.labels;
    String nameOf(int i) => labels != null && i >= 0 && i < labels.length
        ? labels[i]
        : _isBars
        ? MinimalLocalizations.of(context).bar(i + 1)
        : RawWidgetsLocalizations.of(context).formatDecimal(i + 1);
    final Widget plot;
    if (widget.loading) {
      // The chart's whole width, as the empty state: with no axis labels
      // drawn yet, a gutter kept for them reads as a misaligned block. A
      // plot-sized block takes the chart's own corners (its focus frame's),
      // not a text line's.
      plot = SizedBox(
        height: whole,
        child: Semantics(
          label: MinimalLocalizations.of(context).loading,
          child: MinimalSkeleton(height: double.infinity, shape: frame),
        ),
      );
    } else if (n == 0) {
      // The plot's rules with no line on them, and why: one hairline alone
      // would read as a stray divider.
      plot = SizedBox(
        height: whole,
        child: CustomPaint(
          painter: _EmptyPlotPainter(rule: ruleColour, stroke: ruleWidth),
          child: Center(
            child: Text(
              widget.emptyLabel ?? MinimalLocalizations.of(context).noData,
              // Why it is empty is content: the caption's quiet ink, as a
              // table's empty line (the faintest ink is a placeholder's).
              style: t.bodySmall.c(t.mutedForeground),
            ),
          ),
        ),
      );
    } else {
      final (:axis, :end) = _gutters(figure, scaler);
      final direction = Directionality.of(context);
      // The most room that a label needs, with the gap to the next.
      final labelRoom =
          _longest(labels ?? const [])
              .map((s) => _words.of(s, figure, scaler, direction).width)
              .fold(0.0, math.max) +
          12;
      // ui_core picks the point (a pointer along x, a finger's scrub, the
      // keys), says it and the data, and holds the focus; Minimal's painter
      // keeps its own plot, which the padding hands ui_core: the gutters
      // at the sides, half a figure's line over it, the labels under it.
      plot = SizedBox(
        height: whole,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: _shown.onFocusChange,
          child: RawChart(
            onShowTable: () => setState(() => _open = true),
            semanticLabel: name,
            series: series,
            range: widget.range,
            // One point stands in the middle, as the painter draws it.
            xAxis: n <= 1 || _isBars
                ? RawChartXAxis.band
                : RawChartXAxis.linear,
            yIncludesZero: _fromZero,
            // Fewer steps in a low chart.
            tickCount: (height / 36).round().clamp(2, 5),
            padding: EdgeInsetsDirectional.fromSTEB(axis, head, end, strip),
            formatX: (x) => nameOf(x.round()),
            formatY: _isBars ? _say : widget.format,
            valueFormat: minimalChartValues,
            builder: (context, chart) {
              final at = chart.active?.index;
              final width = chart.size.width;
              // While the keys' focus shows, the place they are on (before
              // the first arrow, the first) is marked as picked and its
              // points ringed in the focus ring's ink; the plot keeps no
              // frame of its own.
              final ring =
                  chart.states.contains(WidgetState.focused) && _shown.value;
              final marked = at ?? (ring ? chart.inView(0).$1 : null);
              final x = at == null ? 0.0 : chart.x.map(at.toDouble());
              // Reading a line is aiming at a point: the crosshair.
              return MouseRegion(
                cursor: SystemMouseCursors.precise,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: Size(width, whole),
                      painter: _SeriesPainter(
                        plot: _plotOf(chart, room: labelRoom, at: marked),
                        colours: colours,
                        isArea: widget.kind == MinimalSeriesKind.area,
                        barFace: barFace == null ? null : barFace(false),
                        markedBarFace: barFace == null ? null : barFace(true),
                        bar: marked ?? widget.highlight,
                        focus: ring ? t.ring : null,
                        focusWidth: t.focusWidth,
                        radius: t.smallRadius / 2,
                        rule: ruleColour,
                        guide: t.textTertiary,
                        mark: t.foreground,
                        ground: so.backgroundColor,
                        figure: figure,
                        stroke: ruleWidth,
                        figureGap: _figureGap,
                        labelGap: _labelGap,
                        direction: direction,
                        scaler: scaler,
                        words: _words,
                      ),
                    ),
                    // The mouse moves a chart that is zoomed in by its labels.
                    if (widget.range?.value != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: strip,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          opaque: false,
                        ),
                      ),
                    if (at != null)
                      MinimalChartReadout(
                        label: _isBars || labels != null && at < labels.length
                            ? nameOf(at)
                            : null,
                        rows: [
                          for (final (i, s) in widget.series.indexed)
                            if (at < s.values.length)
                              (
                                _isBars ? widget.semanticLabel ?? '' : s.name,
                                _say(s.values[at]),
                                colours[i],
                              ),
                        ],
                        x: direction == TextDirection.rtl ? width - x : x,
                        width: width,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }
    // A loading or empty plot is no stop: its words are its node.
    final node = widget.loading || n == 0
        ? Semantics(container: true, label: widget.semanticLabel, child: plot)
        : plot;
    final room = _isBars ? null : so.paddingIn(context);
    // The chart stays the column's first rows whether its table shows or
    // not, so opening the table keeps the reading it was on.
    final all = RawChartBounds(
      plotHeight: whole,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?legend,
          Flexible(child: node),
          if (n > 0 && !widget.loading && (widget.showTableToggle || _open))
            minimalChartTable(
              context,
              open: _open,
              onChanged: (open) => setState(() => _open = open),
              table: RawChartTable(
                series: series,
                xAxis: RawChartXAxis.band,
                categories: [for (var i = 0; i < n; i++) nameOf(i)],
                formatY: _isBars ? _say : widget.format,
                valueFormat: minimalChartValues,
                xHeader: widget.labelHeader ?? '',
                semanticLabel: name,
                cellBuilder: minimalChartTableCell,
              ),
            ),
        ],
      ),
    );
    return room == null ? all : Padding(padding: room, child: all);
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.names, required this.colours});

  final List<String> names;
  final List<Color> colours;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return ExcludeSemantics(
      child: Wrap(
        spacing: MinimalSpacing.s12,
        runSpacing: MinimalSpacing.s4,
        children: [
          for (var i = 0; i < names.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: ShapeDecoration(
                    color: colours[i],
                    shape: const CircleBorder(),
                  ),
                ),
                const SizedBox.square(dimension: MinimalSpacing.s4 + 2),
                Flexible(
                  child: minimalCapLabel(
                    Text(names[i], style: t.caption.c(t.mutedForeground)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Paints the lines of a chart without values.
class _EmptyPlotPainter extends CustomPainter {
  const _EmptyPlotPainter({required this.rule, required this.stroke});

  final Color rule;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (stroke <= 0 || size.height < stroke) return;
    final line = Paint()
      ..color = rule
      ..strokeWidth = stroke;
    for (var i = 0; i <= 3; i++) {
      // On the pixel grid, as the scale's rules are, and inside the box.
      final y = ((size.height * i / 3).roundToDouble() + stroke / 2).clamp(
        stroke / 2,
        size.height - stroke / 2,
      );
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_EmptyPlotPainter old) =>
      old.rule != rule || old.stroke != stroke;
}

/// The texts of a chart, kept from one frame to the next.
class _ChartWords {
  final Map<String, TextPainter> _laid = {};
  TextStyle? _style;
  TextScaler? _scaler;
  TextDirection? _direction;

  /// The text [s], ready to paint.
  TextPainter of(
    String s,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
  ) {
    if (style != _style || scaler != _scaler || direction != _direction) {
      dispose();
      _style = style;
      _scaler = scaler;
      _direction = direction;
    }
    return _laid.putIfAbsent(
      s,
      () => TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout(),
    );
  }

  void dispose() {
    for (final painter in _laid.values) {
      painter.dispose();
    }
    _laid.clear();
  }
}

/// A bar: where it stands, the index of its value, and whether it hangs from zero.
typedef _Bar = ({Rect rect, int index, bool hangs});

/// Where everything of a chart stands.
class _Plot {
  const _Plot({
    required this.area,
    required this.scale,
    required this.names,
    required this.lines,
    required this.bars,
    required this.at,
    required this.picked,
    required this.marked,
  });

  final Rect area;

  /// The height of each step, from the lowest, and its text.
  final List<(double, String)> scale;

  /// The place along the chart of each label.
  final List<(double, String)> names;

  /// The lines of each series.
  final List<List<List<Offset>>> lines;

  final List<_Bar> bars;

  /// Where the picked value is along the chart, and the point of each series
  /// there.
  final double? at;
  final List<Offset?> picked;

  /// What a mouse is marking to zoom to.
  final Rect? marked;
}

class _SeriesPainter extends CustomPainter {
  _SeriesPainter({
    required this.plot,
    required this.colours,
    required this.isArea,
    required this.barFace,
    required this.markedBarFace,
    required this.bar,
    required this.rule,
    required this.guide,
    required this.mark,
    required this.ground,
    required this.figure,
    required this.stroke,
    required this.figureGap,
    required this.labelGap,
    required this.direction,
    required this.scaler,
    required this.words,
    required this.radius,
    this.focus,
    this.focusWidth = 0,
  });

  final _Plot plot;

  /// The colour of the focus ring around the picked points or the bar; null for
  /// none.
  final Color? focus;
  final double focusWidth;

  final List<Color> colours;
  final bool isArea;

  /// How a bar looks, and how the one at [bar] does.
  final Decoration? barFace;
  final Decoration? markedBarFace;
  final int? bar;

  /// The corner of a bar.
  final double radius;
  final Color rule;
  final Color guide;

  /// The colour of what a mouse marks.
  final Color mark;

  /// The inside of the picked points; null leaves them open.
  final Color? ground;
  final TextStyle figure;
  final double stroke;
  final double figureGap;

  /// The gap between the chart and its labels.
  final double labelGap;
  final TextDirection direction;
  final TextScaler scaler;

  /// The chart's texts, which its state disposes.
  final _ChartWords words;

  TextPainter _text(String s) => words.of(s, figure, scaler, direction);

  /// A path of more points than this is slow to draw.
  static const int _many = 200;

  @override
  void paint(Canvas canvas, Size size) {
    final area = plot.area;
    final foot = area.bottom;
    final rtl = direction == TextDirection.rtl;

    // The picked points, open to what the chart stands on: all that is under one is
    // left out within it.
    final at = plot.at;
    final open = [
      if (ground == null)
        for (final point in plot.picked)
          Path()..addOval(
            point == null
                ? Rect.zero
                : Rect.fromCircle(center: point, radius: 4),
          ),
    ];
    void clear(int from) =>
        clipOut(canvas, (Offset.zero & size).inflate(12), open.skip(from));
    canvas.save();
    clear(0);

    // The scale: a hairline at each step across the plot, from the first
    // point to the last, where an area's fill ends too; its figure in the
    // start gutter, which is as wide as the widest figure needs. Each
    // figure is centred on its rule but the lowest, which rises to stand
    // on its rule (as far as the figure over it leaves room), so the scale
    // stops above the labels and the corner where the two meet keeps its
    // air.
    // A hairline of 0 draws no rules; the figures stay.
    final line = Paint()
      ..color = stroke > 0 ? rule : const Color(0x00000000)
      ..strokeWidth = stroke;
    final pitch = plot.scale.length < 2
        ? area.height
        : (plot.scale[0].$1 - plot.scale[1].$1).abs();
    for (final (y, figure) in plot.scale) {
      final yy = y.roundToDouble() + stroke / 2;
      canvas.drawLine(Offset(area.left, yy), Offset(area.right, yy), line);
      final tp = _text(figure);
      final tx = rtl
          ? area.right + figureGap
          : area.left - figureGap - tp.width;
      final rise = math.min(
        math.max(0.0, (tp.height + stroke) / 2 - (foot - y)),
        math.max(0.0, pitch - tp.height),
      );
      tp.paint(canvas, Offset(tx, yy - tp.height / 2 - rise));
    }

    // A label that cannot stand on its point inside the chart is left out
    // rather than pushed off it.
    for (final (x, name) in plot.names) {
      final tp = _text(name);
      final left = x - tp.width / 2;
      if (left < -0.5 || left + tp.width > size.width + 0.5) continue;
      tp.paint(canvas, Offset(left, foot + labelGap));
    }

    // The guide under the readout.
    if (at != null && plot.bars.isEmpty) {
      canvas.drawLine(
        Offset(at, area.top),
        Offset(at, foot),
        Paint()
          ..color = stroke > 0 ? guide : const Color(0x00000000)
          ..strokeWidth = stroke,
      );
    }
    canvas.restore();

    if (plot.bars.isNotEmpty) _paintBars(canvas, size);
    for (final (s, lines) in plot.lines.indexed) {
      if (lines.isEmpty || lines.first.isEmpty) continue;
      canvas.save();
      _clip(canvas, size);
      // A long line is slow to draw with a hole in it: only its part there is.
      final many = lines.any((line) => line.length > _many);
      if (many && at != null && !isArea && colours[s].a == 1) {
        for (final line in lines) {
          final (from, to) = _near(line, at);
          _paintLine(canvas, line.sublist(0, from + 1), colours[s], many: many);
          _paintLine(canvas, line.sublist(to), colours[s], many: many);
        }
        clear(s);
        for (final line in lines) {
          final (from, to) = _near(line, at);
          _paintLine(
            canvas,
            line.sublist(from, to + 1),
            colours[s],
            many: many,
          );
        }
      } else {
        clear(s);
        for (final line in lines) {
          _paintLine(canvas, line, colours[s], many: line.length > _many);
        }
      }
      canvas.restore();
      if (plot.picked.elementAtOrNull(s) case final point?) {
        if (ground case final ground?) {
          canvas.drawCircle(point, 4, Paint()..color = ground);
        }
        canvas.save();
        clear(s + 1);
        canvas.drawCircle(
          point,
          4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = colours[s],
        );
        if (focus case final ink? when focusWidth > 0) {
          canvas.drawCircle(point, 5 + 2 + focusWidth / 2, _ring(ink));
        }
        canvas.restore();
      }
    }

    if (plot.marked case final marked?) {
      canvas.drawRect(marked, Paint()..color = mark.withValues(alpha: 0.08));
      for (final x in [marked.left, marked.right]) {
        canvas.drawLine(
          Offset(x, marked.top),
          Offset(x, marked.bottom),
          Paint()
            ..color = mark
            ..strokeWidth = 1,
        );
      }
    }
  }

  Paint _ring(Color ink) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = focusWidth
    ..color = ink;

  // Cuts what goes on past the sides of the plot, but no end of a line there.
  void _clip(Canvas canvas, Size size) {
    final area = plot.area;
    var left = double.infinity, right = double.negativeInfinity;
    for (final line in plot.lines.expand((lines) => lines)) {
      if (line.isEmpty) continue;
      left = math.min(left, math.min(line.first.dx, line.last.dx));
      right = math.max(right, math.max(line.first.dx, line.last.dx));
    }
    final cutsLeft = left < area.left - 0.5,
        cutsRight = right > area.right + 0.5;
    if (!cutsLeft && !cutsRight) return;
    canvas.clipRect(
      Rect.fromLTRB(
        cutsLeft ? area.left : -12,
        -12,
        cutsRight ? area.right : size.width + 12,
        size.height + 12,
      ),
    );
  }

  // The places of the last point of [line] before the picked ones and the first
  // after them.
  static (int, int) _near(List<Offset> line, double at) {
    const room = 4 + 2.0;
    final back = line.first.dx > line.last.dx;
    final (first, last) = back
        ? (at + room, at - room)
        : (at - room, at + room);
    bool before(Offset p) => back ? p.dx > first : p.dx < first;
    bool after(Offset p) => back ? p.dx < last : p.dx > last;
    final from = line.lastIndexWhere(before), to = line.indexWhere(after);
    return (math.max(from, 0), to < 0 ? line.length - 1 : to);
  }

  void _paintLine(
    Canvas canvas,
    List<Offset> line,
    Color colour, {
    required bool many,
  }) {
    final path = Path()..addPolygon(line, false);
    if (isArea) {
      final foot = plot.area.bottom;
      // One flat tint, as a sparkline's: Minimal draws no gradients.
      canvas.drawPath(
        path
          ..lineTo(line.last.dx, foot)
          ..lineTo(line.first.dx, foot)
          ..close(),
        Paint()
          ..color = colour.withValues(alpha: 0.1)
          // The line covers the edge.
          ..isAntiAlias = !many,
      );
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = colour;
    // The joints of a line that can be seen through would be darker.
    if (many && colour.a == 1) {
      canvas.drawPoints(PointMode.polygon, line, pen);
    } else {
      canvas.drawPath(Path()..addPolygon(line, false), pen);
    }
  }

  void _paintBars(Canvas canvas, Size size) {
    final area = plot.area;
    final faces = [
      for (final face in [barFace!, markedBarFace!]) face.createBoxPainter(),
    ];
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(area.left, -12, area.right, size.height));
    for (final (:rect, :index, :hangs) in plot.bars) {
      canvas
        ..save()
        ..translate(rect.left, hangs ? rect.bottom : rect.top)
        ..scale(1, hangs ? -1 : 1);
      faces[index == bar ? 1 : 0].paint(
        canvas,
        Offset.zero,
        ImageConfiguration(size: rect.size, textDirection: direction),
      );
      canvas.restore();
    }
    canvas.restore();
    for (final face in faces) {
      face.dispose();
    }
    if (focus case final ink? when focusWidth > 0) {
      for (final (:rect, :index, hangs: _) in plot.bars) {
        if (index != bar) continue;
        final out = 2 + focusWidth / 2;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.inflate(out),
            Radius.circular(radius + out),
          ),
          _ring(ink),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) => true;
}

/// The texts of [names] with the most letters, the only ones worth measuring in
/// a long list.
Iterable<String> _longest(Iterable<String> names) {
  if (names.length <= 100) return names;
  final most = names.fold(0, (n, s) => math.max(n, s.length));
  return names.where((s) => s.length == most).take(100);
}

/// How many values there are from one label to the next, for [least] or more: 1,
/// 2, 5, 10, 20 and so on.
int _every(double least) {
  for (var unit = 1; ; unit *= 10) {
    for (final by in const [1, 2, 5]) {
      if (by * unit >= least) return by * unit;
    }
  }
}

/// Which of [count] labels are shown when each needs [room]: all, or some at
/// even distances with the first and the last.
List<int> _evenLabels(
  int count, {
  required double pitch,
  required double room,
}) {
  if (count <= 1) return [for (var i = 0; i < count; i++) i];
  final last = count - 1;
  // No more than the even gaps could hold; fewer when rounding brings two
  // picks a point closer than the rest.
  final most = pitch <= 0
      ? 1
      : math.min(count, (last * pitch / room).floor() + 1);
  for (var m = most; m >= 2; m--) {
    final picks = [for (var i = 0; i < m; i++) (i * last / (m - 1)).round()];
    var fits = true;
    for (var i = 1; i < m && fits; i++) {
      fits = (picks[i] - picks[i - 1]) * pitch >= room;
    }
    if (fits) return picks;
  }
  return const [0];
}
