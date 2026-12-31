/// Keycap's line, area, bar and donut charts, and its sparkline.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'containers.dart' show KeycapDisclosure;
import 'feedback.dart';
import 'foot_light.dart';
import 'parts/backlight.dart';
import 'parts/series_caps.dart';
import 'theme.dart';

/// A series of a chart: a name and its values.
@immutable
class KeycapChartSeries {
  /// A series called [label] with [values].
  const KeycapChartSeries(this.label, this.values, {this.color});

  /// Its name.
  final String label;

  /// The values, one for each label of the chart.
  final List<double> values;

  /// The colour; null uses the theme's, by the place in the list.
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is KeycapChartSeries &&
      other.label == label &&
      listEquals(other.values, values) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(label, Object.hashAll(values), color);
}

/// How much shows of the sides of a bar as large as [rect].
KeycapWalls _wallsFor(KeycapThemeData theme, Rect rect) =>
    keycapWalls(theme, math.min(36, rect.shortestSide));

/// How the charts write a value: with the digits of the user's language.
const _figures = RawChartValueFormat();

/// [v] as a text.
String _plain(BuildContext context, double v) =>
    _figures.format(v, RawWidgetsLocalizations.of(context));

/// The size of [s] in [style] and in the user's text size.
Size _measure(BuildContext context, String s, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final size = tp.size;
  tp.dispose();
  return size;
}

/// The style of the numbers on the scale.
TextStyle _scaleStyle(KeycapThemeData theme) => theme.textTheme.figure.copyWith(
  fontSize: 12,
  height: 16 / 12,
  color: theme.colors.textMuted,
);

/// The recessed area round a chart, with a light below it while the chart has
/// the keyboard focus.
class _Well extends StatefulWidget {
  const _Well({
    required this.height,
    required this.child,
    required this.style,
    this.focusNode,
  });

  final double height;
  final Widget child;
  final KeycapStyle? style;

  /// The focus node of the chart.
  final FocusNode? focusNode;

  @override
  State<_Well> createState() => _WellState();
}

class _WellState extends State<_Well> {
  // Shown as the chart shows its focus: after a key, not after a press.
  late final RawFocusShown _focus;
  bool _lit = false;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) {
      if (mounted && on != _lit) setState(() => _lit = on);
    });
    widget.focusNode?.addListener(_focusChanged);
    _focusChanged();
  }

  @override
  void didUpdateWidget(_Well old) {
    super.didUpdateWidget(old);
    if (old.focusNode == widget.focusNode) return;
    old.focusNode?.removeListener(_focusChanged);
    widget.focusNode?.addListener(_focusChanged);
    _focusChanged();
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_focusChanged);
    _focus.dispose();
    super.dispose();
  }

  void _focusChanged() =>
      _focus.onFocusChange(widget.focusNode?.hasFocus ?? false);

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([widget.style, theme.chartStyle], const {});
    final direction = Directionality.of(context);
    final wellStyle = keycapWellStyle(layered);
    return keycapSized(
      layered,
      SizedBox(
        height: keycapControlSize(layered, Size(0, widget.height)).height,
        child: CustomPaint(
          painter: _lit
              ? KeycapFootLight(
                  color: _focusLight(theme.colors),
                  outline: _wellOutline(theme, wellStyle, direction),
                  direction: direction,
                )
              : null,
          child: KeycapWell(
            backgroundColor: layered.backgroundColor,
            style: wellStyle,
            padding:
                layered.padding(direction) ??
                const EdgeInsets.fromLTRB(
                  KeycapSpacing.medium,
                  KeycapSpacing.medium,
                  KeycapSpacing.medium,
                  KeycapSpacing.small,
                ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// The colour of the light for the keyboard focus.
Color _focusLight(KeycapColors c) =>
    keycapFocusLight(c).withValues(alpha: 0.75);

/// The outline of a [KeycapWell] with [style].
OutlinedBorder _wellOutline(
  KeycapThemeData theme,
  KeycapStyle? style,
  TextDirection direction,
) {
  final look = RawStyleOf([style, theme.wellStyle], const {});
  final given = look.borderRadius;
  final steps = look.corners;
  final radii = (given ?? BorderRadius.circular(theme.radius(RawCorner.medium)))
      .resolve(direction);
  return look.shape ??
      (steps != null
          ? theme.shapeScheme.corners.borderOf(
              steps.over(const RawCorners.all(RawCorner.medium)),
            )
          : given == null
          ? theme.shapeOf(RawCorner.medium)
          : theme.shapeFor(radii)) ??
      RoundedRectangleBorder(borderRadius: radii);
}

/// What a chart shows while it loads or when it is empty.
class _Idle extends StatelessWidget {
  const _Idle({required this.loading, required this.empty});

  final bool loading;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return Center(
      child: loading
          ? KeycapSpinner(
              semanticLabel: RawWidgetsLocalizations.of(context).loadingLabel,
            )
          : keycapText(
              empty,
              textAlign: TextAlign.center,
              style: theme.textTheme.secondary,
            ),
    );
  }
}

/// The names of the series below a chart, each with a square in its colour.
class _Legend extends StatelessWidget {
  const _Legend({required this.entries});

  final List<(String, Color)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: KeycapSpacing.regular,
        runSpacing: KeycapSpacing.tight,
        children: [
          for (final (label, color) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(
                      keycapSmallCorner(theme, 8),
                    ),
                  ),
                  child: const SizedBox.square(dimension: 10),
                ),
                const SizedBox(width: KeycapSpacing.small),
                Flexible(child: Text(label, style: theme.textTheme.secondary)),
              ],
            ),
        ],
      ),
    );
  }
}

enum _Mark { line, area, bar }

class _SeriesChart extends StatefulWidget {
  const _SeriesChart({
    required this.mark,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    required this.height,
    required this.valueText,
    required this.loading,
    required this.empty,
    required this.style,
    required this.showTableToggle,
    required this.labelHeader,
  });

  final _Mark mark;
  final List<String> labels;
  final List<KeycapChartSeries> series;
  final String semanticLabel;
  final double height;
  final String Function(double value)? valueText;
  final bool loading;
  final Widget? empty;
  final KeycapStyle? style;
  final bool showTableToggle;
  final String? labelHeader;

  @override
  State<_SeriesChart> createState() => _SeriesChartState();
}

class _SeriesChartState extends State<_SeriesChart> {
  final FocusNode _focus = FocusNode(debugLabel: 'KeycapChart');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  String _text(double v) => widget.valueText?.call(v) ?? _plain(context, v);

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
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final inks = keycapSeriesInks(c, count: widget.series.length);
    final caps = [
      for (final (i, s) in widget.series.indexed)
        widget.mark == _Mark.bar
            ? keycapSeriesCap(c, i, s.color)
            : KeycapCapColors.moulded(
                s.color ?? inks[i],
                legend: c.background,
                shade: c.shadow,
              ),
    ];
    // A bar is a key, said by its top's plastic; a line is printed in its ink.
    final colours = [
      for (final (i, s) in widget.series.indexed)
        widget.mark == _Mark.bar ? caps[i].top : s.color ?? inks[i],
    ];
    final empty = widget.empty ?? Text(words.noResultsLabel);
    final emptyLabel = keycapTextOf(empty);
    if (widget.loading || _empty) {
      return RawChartBounds(
        plotHeight: widget.height,
        child: Semantics(
          container: true,
          label: widget.loading
              ? widget.semanticLabel
              : [widget.semanticLabel, ?emptyLabel].join(', '),
          child: _Well(
            height: widget.height,
            style: widget.style,
            child: ExcludeSemantics(
              excluding: !widget.loading,
              child: _Idle(loading: widget.loading, empty: empty),
            ),
          ),
        ),
      );
    }
    final scaler = MediaQuery.textScalerOf(context);
    // The scale's figures in the style's type.
    final axis = _scaleStyle(
      theme,
    ).merge(RawStyleOf([widget.style, theme.chartStyle], const {}).textStyle);
    final line = _measure(context, words.formatDecimal(0), axis).height;
    final factor = scaler.scale(axis.fontSize!) / axis.fontSize!;
    // At large text the labels drop clear of the lowest figure beside them.
    final foot = math.max(20.0, line + 4 + math.max(0.0, line - 20));
    final labelSpacing = widget.labels.fold<double>(
      44 * factor,
      (width, label) => math.max(
        width,
        _measure(context, label, axis).width + KeycapSpacing.small,
      ),
    );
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
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
      ),
      semanticLabel: widget.semanticLabel,
      series: data,
      xAxis: xAxis,
      // A line reads its values' own range; bars and areas stand on zero.
      yIncludesZero: widget.mark != _Mark.line,
      categories: widget.labels,
      formatX: label,
      formatY: widget.valueText,
      valueFormat: _figures,
      // As many rules as the figures fit at the reader's text size.
      tickCount: math.max(
        2,
        math.min(4, (widget.height / (line * 2.4)).floor()),
      ),
      // The scale's figures stand beside the plot, as wide as the widest.
      yLabelGutter: (ticks) => math.max(
        32 * factor,
        RawScaleTick.widestLabel(
              ticks,
              style: axis,
              textScaler: scaler,
              textDirection: Directionality.of(context),
            ) +
            KeycapSpacing.small,
      ),
      padding: EdgeInsetsDirectional.only(top: line / 2, bottom: foot),
      focusNode: _focus,
      builder: (context, chart) {
        final at = chart.active?.index;
        // While the keys are on the chart, the point they read is latched and
        // lit from under; before the first arrow, the first point,
        // where they start.
        final focused = chart.states.contains(WidgetState.focused);
        final lit = at ?? (focused ? 0 : null);
        final keys = widget.mark == _Mark.bar
            ? _barRects(chart, _count)
            : const <({int series, int index, Rect rect, bool zero})>[];
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SeriesPainter(
                  mark: widget.mark,
                  chart: chart,
                  colours: colours,
                  caps: caps,
                  rule: c.text.withValues(alpha: 0.12),
                  floor: c.well,
                  corner: theme.radius(RawCorner.extraSmall),
                  slot: c.edge,
                  strong: c.text,
                  scale: axis,
                  textScaler: scaler,
                  direction: Directionality.of(context),
                  labelSpacing: labelSpacing,
                  labels: widget.labels,
                  foot: foot,
                  lit: lit,
                ),
              ),
            ),
            // The bars: a key standing in each slot, the one read out latched
            // part way down and lit from under; a zero an empty slot (drawn
            // under, by the painter).
            for (final k in keys)
              if (!k.zero)
                Positioned.fromRect(
                  rect: k.rect,
                  child: KeycapCap(
                    decoration: keycapSeriesFace(
                      theme,
                      caps[k.series],
                      picked: lit == k.index,
                    ),
                    walls: _wallsFor(theme, k.rect),
                  ),
                ),
            if (at != null && at < _count)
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
        valueFormat: _figures,
        xHeader: widget.labelHeader ?? '',
        semanticLabel: widget.semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: _Well(
              height: widget.height,
              style: widget.style,
              focusNode: _focus,
              child: chartOf(showTable),
            ),
          ),
          if (widget.series.length > 1) ...[
            const SizedBox(height: KeycapSpacing.small),
            _Legend(
              entries: [
                for (final (i, s) in widget.series.indexed)
                  (s.label, colours[i]),
              ],
            ),
          ],
        ],
      ),
    );
  }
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

/// Shows the picked values above the chart. A screen reader gets them from the
/// chart itself.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.lines});

  final String title;
  final List<(String, String, Color)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    return ExcludeSemantics(
      child: KeycapPanel(
        radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall)),
        elevated: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KeycapSpacing.small,
            vertical: KeycapSpacing.tight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: _scaleStyle(theme)),
              for (final (label, value, color) in lines)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(
                          keycapSmallCorner(theme, 8),
                        ),
                      ),
                      child: const SizedBox.square(dimension: 8),
                    ),
                    const SizedBox(width: KeycapSpacing.tight),
                    Flexible(
                      child: Text(
                        lines.length > 1 ? '$label  $value' : value,
                        style: t.figure.copyWith(color: c.text),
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

/// Where the bars of each series are. A value of 0 has an empty place.
List<({int series, int index, Rect rect, bool zero})> _barRects(
  RawChartDetails chart,
  int count,
) {
  final plot = chart.plotArea;
  final rtl = chart.x.end < chart.x.start;
  final n = math.max(1, chart.series.length);
  final band = (chart.x as RawBandScale).step.abs();
  final w = math.min(64.0, band * 0.72 / n);
  final group = w * n;
  final out = <({int series, int index, Rect rect, bool zero})>[];
  for (final (si, s) in chart.series.indexed) {
    for (var i = 0; i < math.min(count, s.points.length); i++) {
      final v = s.points[i].y ?? 0.0;
      final x = chart.x.map(i.toDouble());
      final left = rtl ? x + group / 2 - w * (si + 1) : x - group / 2 + w * si;
      final top = math.min(chart.y.map(v), plot.bottom);
      final zero = plot.bottom - top < 1;
      out.add((
        series: si,
        index: i,
        rect: Rect.fromLTRB(
          left + 2,
          zero ? plot.bottom - 3 : top,
          left + w - 2,
          plot.bottom,
        ),
        zero: zero,
      ));
    }
  }
  return out;
}

class _SeriesPainter extends CustomPainter {
  _SeriesPainter({
    required this.mark,
    required this.chart,
    required this.colours,
    required this.caps,
    required this.rule,
    required this.floor,
    required this.corner,
    required this.slot,
    required this.strong,
    required this.scale,
    required this.textScaler,
    required this.direction,
    required this.labelSpacing,
    required this.labels,
    required this.foot,
    required this.lit,
  });

  final _Mark mark;
  final RawChartDetails chart;
  final List<Color> colours;
  final List<KeycapCapColors> caps;
  final Color rule;
  final Color floor;

  // The theme's smallest corner, for the points' keys.
  final double corner;

  // An empty slot's shade: a zero's mark.
  final Color slot;

  // The label of the point read out.
  final Color strong;
  final TextStyle scale;
  final TextScaler textScaler;
  final TextDirection direction;
  final double labelSpacing;
  final List<String> labels;
  final double foot;

  // The point read out (or the keys' place): lit, its label strong.
  final int? lit;

  double _width(String s) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: scale),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final width = tp.width;
    tp.dispose();
    return width;
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    double align = 0,
    double? within,
    TextStyle? style,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style ?? scale),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    var left = at.dx - tp.width * align;
    if (within != null) {
      left = left.clamp(0.0, math.max(0.0, within - tp.width));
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

    // The scale: hairline rules across the well, their figures at the side.
    final rules = Paint()
      ..color = rule
      ..strokeWidth = 1;
    for (final tick in chart.yTicks) {
      final yy = tick.position;
      canvas.drawLine(Offset(plot.left, yy), Offset(plot.right, yy), rules);
      _text(
        canvas,
        tick.label,
        Offset(rtl ? plot.right + 6 : plot.left - 6, yy),
        align: rtl ? 0 : 1,
      );
    }
    // The labels under it: as many as stand apart, evenly. One at an end is
    // held inside the chart, which brings it nearer to its neighbour.
    final widths = [for (final label in labels) _width(label)];
    bool apart(int every) {
      final ends = [
        for (var i = 0; i < count; i += every)
          () {
            final left = (x(i) - widths[i] / 2).clamp(
              0.0,
              math.max(0.0, size.width - widths[i]),
            );
            return (left, left + widths[i]);
          }(),
      ];
      if (rtl) ends.setAll(0, ends.reversed.toList());
      for (var i = 1; i < ends.length; i++) {
        if (ends[i].$1 - ends[i - 1].$2 < KeycapSpacing.small - 0.5) {
          return false;
        }
      }
      return true;
    }

    var every = math.max(
      1,
      (count * labelSpacing / math.max(plot.width, 1)).ceil(),
    );
    while (every < count && !apart(every)) {
      every++;
    }
    final cursor = chart.active?.index;
    for (var i = 0; i < count; i += every) {
      _text(
        canvas,
        labels[i],
        Offset(x(i), size.height - foot / 2 + 2),
        align: 0.5,
        within: size.width,
        style: i == lit
            ? scale.copyWith(color: strong, fontWeight: FontWeight.w600)
            : null,
      );
    }
    if (cursor != null && cursor < count && mark != _Mark.bar) {
      canvas.drawLine(
        Offset(x(cursor), plot.top),
        Offset(x(cursor), plot.bottom),
        Paint()
          ..color = rule.withValues(alpha: rule.a * 2)
          ..strokeWidth = 1,
      );
    }
    if (mark == _Mark.bar) {
      // The keys stand over this (widgets of their own); a zero leaves its
      // slot empty: a shallow dent at the foot.
      final dent = Radius.circular(math.min(corner, 1.5));
      for (final k in _barRects(chart, count)) {
        if (!k.zero) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(k.rect, dent),
          Paint()..color = slot,
        );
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
        // A flat wash of the ink, as moulded plastic is one colour through.
        canvas.drawPath(
          fill,
          Paint()..color = colours[si].withValues(alpha: 0.16),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colours[si]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      // Each point a small key on the line: its front wall under its
      // top; the point read out a larger one.
      final cap = caps[si];
      final outer = Radius.circular(math.min(corner, 3));
      final inner = Radius.circular(math.min(corner, 2));
      for (var i = 0; i < n; i++) {
        final big = lit == i;
        final side = big ? 12.0 : 8.0;
        final foot = Rect.fromCenter(
          center: Offset(x(i), y(values[i]) + 1),
          width: side,
          height: side + 2,
        );
        final top = Rect.fromLTRB(
          foot.left + 1,
          foot.top + 0.5,
          foot.right - 1,
          foot.bottom - (big ? 3.5 : 2.5),
        );
        if (big) {
          // Lit from under in its own ink's light.
          paintSoftShadow(
            canvas,
            RRect.fromRectAndRadius(foot.inflate(1), outer),
            color: keycapSeriesGlow(cap),
            sigma: 7,
          );
        }
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(foot.inflate(1), outer),
            Paint()..color = floor,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(foot, inner),
            Paint()..color = cap.front,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(top, inner),
            Paint()..color = colours[si],
          );
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) => true;
}

/// A line chart. The pointer, a finger or the arrow keys pick a point and show
/// the values there. If there are several series, their names are below the
/// chart.
///
/// ```dart
/// KeycapLineChart(semanticLabel: 'Words written by week', labels: const ['W1', 'W2', 'W3'], series: const [KeycapChartSeries('Words', [1200, 1800, 1500])])
/// ```
class KeycapLineChart extends StatelessWidget {
  /// A line chart of [series].
  const KeycapLineChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.empty,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// The series, drawn on the same scale.
  final List<KeycapChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height, with the labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading. A spinner then shows.
  final bool loading;

  /// Shown if there are no values; null says "No results" in the user's
  /// language.
  final Widget? empty;

  /// The style; it overrides [KeycapThemeData.chartStyle]. It is for the
  /// recessed area round the chart.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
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
    empty: empty,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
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

/// An area chart: a line chart with the area below each line filled. The y
/// scale starts at zero.
///
/// ```dart
/// KeycapAreaChart(semanticLabel: 'Notes by month', labels: const ['Jan', 'Feb', 'Mar'], series: const [KeycapChartSeries('Notes', [12, 19, 24])])
/// ```
class KeycapAreaChart extends StatelessWidget {
  /// An area chart of [series].
  const KeycapAreaChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.empty,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// The series, drawn on the same scale.
  final List<KeycapChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height, with the labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading. A spinner then shows.
  final bool loading;

  /// Shown if there are no values; null says "No results" in the user's
  /// language.
  final Widget? empty;

  /// The style; it overrides [KeycapThemeData.chartStyle]. It is for the
  /// recessed area round the chart.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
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
    empty: empty,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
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

/// A bar chart, with the bars of all series side by side in each category. The
/// pointer, a finger or the arrow keys pick a category and show its values.
///
/// ```dart
/// KeycapBarChart(semanticLabel: 'Notes by folder', labels: const ['Work', 'Home', 'Ideas'], series: const [KeycapChartSeries('Notes', [14, 9, 21])])
/// ```
class KeycapBarChart extends StatelessWidget {
  /// A bar chart of [series].
  const KeycapBarChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueText,
    this.loading = false,
    this.empty,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// The series, drawn on the same scale.
  final List<KeycapChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height, with the labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading. A spinner then shows.
  final bool loading;

  /// Shown if there are no values; null says "No results" in the user's
  /// language.
  final Widget? empty;

  /// The style; it overrides [KeycapThemeData.chartStyle]. It is for the
  /// recessed area round the chart.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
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
    empty: empty,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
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

/// A pie chart as a ring, with the total or the picked slice in the middle and
/// the share of each slice beside it.
///
/// ```dart
/// KeycapDonutChart(semanticLabel: 'Notes by folder', slices: const [('Work', 14), ('Home', 9), ('Ideas', 21)])
/// ```
class KeycapDonutChart extends StatefulWidget {
  /// A pie chart of [slices].
  const KeycapDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 200,
    this.centerLabel,
    this.valueText,
    this.loading = false,
    this.empty,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The name and the value of each slice.
  final List<(String label, double value)> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width and height.
  final double size;

  /// A text below the number in the middle, such as "Total".
  final String? centerLabel;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final String Function(double value)? valueText;

  /// Whether the values are still loading. A spinner then shows.
  final bool loading;

  /// Shown if there are no values; null says "No results" in the user's
  /// language.
  final Widget? empty;

  /// The style; it overrides [KeycapThemeData.chartStyle]. It is for the
  /// recessed area round the chart.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  State<KeycapDonutChart> createState() => _KeycapDonutChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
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

class _KeycapDonutChartState extends State<KeycapDonutChart> {
  final FocusNode _focus = FocusNode(debugLabel: 'KeycapDonutChart');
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

  String _text(double v) => widget.valueText?.call(v) ?? _plain(context, v);

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final look = RawStyleOf([widget.style, theme.chartStyle], const {});
    final type = look.textStyle;
    final empty = widget.slices.isEmpty || _total <= 0;
    final at = empty ? null : _at;
    final nothing =
        widget.empty ??
        Text(RawWidgetsLocalizations.of(context).noResultsLabel);
    final emptyLabel = keycapTextOf(nothing);
    final caps = [
      for (var i = 0; i < widget.slices.length; i++)
        keycapSeriesCap(c, i, null),
    ];
    final colours = [for (final cap in caps) cap.top];
    // A legend line's first line of words, for its swatch to centre on.
    final probe = TextPainter(
      text: TextSpan(text: 'Hg', style: t.body),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final firstLine = probe.height;
    probe.dispose();
    final slices = [
      for (final (label, value) in widget.slices)
        RawPieSlice(label: label, value: math.max(0.0, value)),
    ];
    Widget ringOf(VoidCallback showTable) {
      if (widget.loading || empty) {
        return Semantics(
          container: true,
          label: widget.loading
              ? widget.semanticLabel
              : [widget.semanticLabel, ?emptyLabel].join(', '),
          child: ExcludeSemantics(
            excluding: !widget.loading,
            child: _Idle(loading: widget.loading, empty: nothing),
          ),
        );
      }
      return RawPieChart(
        onShowTable: showTable,
        motion: RawMotion.spring(
          dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
          stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
        ),
        semanticLabel: widget.semanticLabel,
        slices: slices,
        holeRadius: 0.62,
        formatValue: widget.valueText,
        valueFormat: _figures,
        focusNode: _focus,
        onActiveSliceChanged: (i) => setState(() => _at = i),
        builder: (context, pie) {
          final a = pie.active;
          final under = a == null ? widget.centerLabel : widget.slices[a].$1;
          final focused = pie.states.contains(WidgetState.focused);
          return CustomPaint(
            painter: _DonutPainter(
              pie: pie,
              caps: caps,
              track: c.wellShade,
              // The keys' place before the first arrow: the first share.
              lit: a ?? (focused ? 0 : null),
            ),
            child: Center(
              child: ExcludeSemantics(
                child: _InHole(
                  radius: pie.holeRadius,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        a == null ? _text(_total) : _share(widget.slices[a].$2),
                        style: t.heading.copyWith(
                          color: c.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (under != null)
                        Text(
                          under,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _scaleStyle(theme).merge(type),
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

    return _WithTable(
      toggle: widget.showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: widget.valueText,
        valueFormat: _figures,
        xHeader: widget.labelHeader ?? '',
        semanticLabel: widget.semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => Wrap(
        spacing: KeycapSpacing.large,
        runSpacing: KeycapSpacing.regular,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: keycapControlSize(look, Size.square(widget.size)).width,
            child: _Well(
              height: widget.size,
              style: widget.style,
              focusNode: _focus,
              child: ringOf(showTable),
            ),
          ),
          if (!empty && !widget.loading)
            ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (label, value)) in widget.slices.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: KeycapSpacing.tight,
                      ),
                      // The swatch stands at the line's start on either
                      // reading side (a label written the other way, as an
                      // English name on an Arabic page, can't carry it off),
                      // centred on the first line; the words are one run, so
                      // large text wraps them rather than pushing them past the
                      // chart's edge.
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: firstLine,
                            child: Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colours[i],
                                  borderRadius: BorderRadius.circular(
                                    keycapSmallCorner(theme, 8),
                                  ),
                                ),
                                child: const SizedBox.square(dimension: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: KeycapSpacing.small),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: label,
                                    style: t.body
                                        .merge(type)
                                        .copyWith(
                                          color: type?.color ?? c.text,
                                          fontWeight: at == i
                                              ? FontWeight.w600
                                              : type?.fontWeight,
                                        ),
                                  ),
                                  const WidgetSpan(
                                    child: SizedBox(width: KeycapSpacing.small),
                                  ),
                                  TextSpan(
                                    text: '${_text(value)} · ${_share(value)}',
                                    style: t.figure.copyWith(
                                      color: c.textMuted,
                                    ),
                                  ),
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
    );
  }
}

/// The text in the hole of a pie chart, smaller when it wouldn't fit.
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

/// A chart that can show its values as a table below it.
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
          const SizedBox(height: KeycapSpacing.small),
          KeycapDisclosure(
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            expanded: _open,
            onExpansionChanged: (open) => setState(() => _open = open),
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
  final theme = KeycapTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: cell.isHeader ? c.edge : c.hairline),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KeycapSpacing.small,
        vertical: KeycapSpacing.medium,
      ),
      child: Text(
        cell.isHeader
            ? upperCaseFor(cell.text, Localizations.maybeLocaleOf(context))
            : cell.text,
        semanticsLabel: cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? theme.textTheme.legend.copyWith(color: c.textMuted)
            : theme.textTheme.body.copyWith(
                color: c.text,
                fontFeatures: numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
      ),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.pie,
    required this.caps,
    required this.track,
    required this.lit,
  });

  final RawPieChartDetails pie;
  final List<KeycapCapColors> caps;
  final Color track;

  // The share read out (or the keys' place): a step out, lit from under.
  final int? lit;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 16.0;
    final radius = pie.radius - width / 2 - 4;
    // The ring's slot, cut into the well.
    canvas.drawCircle(
      pie.centre,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    final at = lit;
    for (final (i, s) in pie.slices.indexed) {
      // A key's gap at each end, so neighbouring shares stay apart.
      final sign = s.sweepAngle.isNegative ? -1.0 : 1.0;
      final sweep = math.max(0.0, s.sweepAngle.abs() - 0.06);
      if (sweep == 0) continue;
      // Each share a curved key: its walls a rim round its top; the share
      // read out stands a step out of the ring.
      final cap = caps[i % caps.length];
      final r = at == i ? radius + 3 : radius;
      final rect = Rect.fromCircle(center: pie.centre, radius: r);
      final from = s.startAngle + 0.03 * sign;
      if (at == i) {
        paintSoftShadow(
          canvas,
          RRect.fromRectAndRadius(rect.inflate(width / 2 + 1), Radius.zero),
          shape: _SliceShape(from, sweep * sign, width + 2),
          color: keycapSeriesGlow(cap),
          sigma: 7,
        );
      }
      canvas
        ..drawArc(
          rect,
          from,
          sweep * sign,
          false,
          Paint()
            ..color = cap.front
            ..style = PaintingStyle.stroke
            ..strokeWidth = width,
        )
        ..drawArc(
          rect,
          from + 0.012 * sign,
          math.max(0.0, sweep - 0.024) * sign,
          false,
          Paint()
            ..color = cap.top
            ..style = PaintingStyle.stroke
            ..strokeWidth = width - 5,
        );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

/// A small line without labels, to show a trend beside a text or a number. A
/// dot marks the last value.
///
/// ```dart
/// const KeycapSparkline(values: [3, 5, 4, 7, 6, 9], semanticLabel: 'Notes this week, rising')
/// ```
class KeycapSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const KeycapSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 72,
    this.height = 24,
    this.style,
  });

  /// The values, the oldest first.
  final List<double> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// The style; it overrides [KeycapThemeData.chartStyle]. `foregroundColor` is
  /// for the line. Uses only `foregroundColor`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.fromSize(
          size: keycapControlSize(look, Size(width, height)),
          child: CustomPaint(
            painter: _SparkPainter(
              values: values,
              line: look.foregroundColor ?? theme.colors.textMuted,
              cap: theme.colors.accent,
              corner: theme.radius(RawCorner.extraSmall),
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
    required this.cap,
    required this.corner,
    required this.rtl,
  });

  // The theme's smallest corner.
  final double corner;
  final List<double> values;
  final Color line;

  // The last value's key.
  final KeycapCapColors cap;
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
      final x = 4 + (size.width - 8) * (rtl ? 1 - f : f);
      final y = 4 + (size.height - 9) * (1 - (values[i] - lo) / span);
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
      // Where it stands now: a small accent key, its front wall under it.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: p(n - 1) + const Offset(0, 1),
            width: 8,
            height: 9,
          ),
          Radius.circular(math.min(corner, 2)),
        ),
        Paint()..color = cap.front,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: p(n - 1) - const Offset(0, 0.5),
            width: 6,
            height: 5,
          ),
          Radius.circular(math.min(corner, 1.5)),
        ),
        Paint()..color = cap.top,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.cap != cap ||
      old.corner != corner ||
      old.rtl != rtl;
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
