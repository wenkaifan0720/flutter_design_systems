/// Keycap's charts: figures to read, so each sits sunk in a well (the
/// sunk-is-read rule), its marks printed in the case's colours, the scale
/// printed faint behind them. A point picked by pointer or arrow keys gets a
/// small readout laid over the well as a flat panel.
///
/// [KeycapLineChart], [KeycapAreaChart], [KeycapBarChart] over
/// [KeycapChartSeries]; [KeycapDonutChart] over labelled shares;
/// [KeycapSparkline] for a figure's trend in a row.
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
import 'theme.dart';

/// One series of a chart: its [label] and a value per label of the chart.
@immutable
class KeycapChartSeries {
  /// A series reading [label].
  const KeycapChartSeries(this.label, this.values, {this.color});

  /// Its name, for the legend and a screen reader.
  final String label;

  /// Its values, one per label of the chart.
  final List<double> values;

  /// Its colour; the case's next series colour when null.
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

/// The series' printing colours in order, each the colourway's own and clear
/// on the well: the accent's text, the legends' ink, then the muted ink and the
/// two signal inks.
List<Color> _inks(KeycapColors c) => [
  c.accentText,
  c.text,
  c.textMuted,
  c.success,
  c.dangerText,
];

/// The cap a series' marks are moulded in: the first series an accent key,
/// the rest (or a series given its own colour) moulded in their ink (the
/// legends' ink a black key by day and a white one by night), each clear on
/// the well.
KeycapCapColors _capOf(KeycapColors c, int index, Color? given) {
  if (given == null && index == 0) return c.accent;
  final ink = given ?? _inks(c)[index % _inks(c).length];
  return KeycapCapColors.moulded(ink, legend: c.background, shade: c.shadow);
}

/// A key of [cap] in [theme]: at rest, or latched part way down when it is
/// the point read out, lit from under by the theme's backlight.
KeycapCapDecoration _keyFace(
  KeycapThemeData theme,
  KeycapCapColors cap, {
  required bool picked,
}) {
  final face = keycapKeyDecoration(
    theme,
    KeycapKind.accent,
    const {},
    latched: picked,
    corner: RawCorner.extraSmall,
  );
  return face.copyWith(
    top: cap.top,
    wall: cap.wall,
    front: cap.front,
    back: cap.back,
    // The key read out is lit from under in its own plastic's light, by day
    // as by night; the rest stand unlit.
    backlight: picked ? _glowOf(cap) : face.backlight.withValues(alpha: 0),
    glow: KeycapGlow.halo,
  );
}

/// The light a key of [cap] spills round its foot when it is read out.
Color _glowOf(KeycapCapColors cap) => cap.top.withValues(alpha: 0.7);

/// The walls of a key standing in [rect]: a key's at the size of its
/// shorter side, no taller than a control's.
KeycapWalls _wallsFor(KeycapThemeData theme, Rect rect) =>
    theme.profile.walls(math.min(36, rect.shortestSide));

/// How a chart writes its figures when the app gives no text for them: in
/// the reader's digits (Arabic's Arabic-Indic, German's decimal comma), a
/// scale's ticks at its decimals.
const _figures = RawChartValueFormat();

/// [v] as [_figures] writes it.
String _plain(BuildContext context, double v) =>
    _figures.format(v, RawWidgetsLocalizations.of(context));

/// The size [s] takes in [style] at the reader's text size.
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

/// The scale's small figures.
TextStyle _scaleStyle(KeycapThemeData theme) => theme.textTheme.figure.copyWith(
  fontSize: 12,
  height: 16 / 12,
  color: theme.colors.textMuted,
);

/// The well a chart sits in. While the keys are on the chart, light spills
/// from under the well's foot (Keycap's backlight), deepest along the front,
/// and the key read out is latched and lit from under: no line round the
/// well or the key.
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

  /// The chart's focus: the light under the well shows while it does.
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

/// Keyboard focus on a chart: Keycap's backlight under the well's foot, in
/// the colourway's focus colour.
Color _focusLight(KeycapColors c) =>
    keycapFocusLight(c).withValues(alpha: 0.75);

/// The well's outline as [KeycapWell] draws it with [style].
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

/// What a well says while its chart loads or has nothing to show.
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

/// A square of each series' colour and its name.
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
                    borderRadius: BorderRadius.circular(2),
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
    final inks = _inks(c);
    final caps = [
      for (final (i, s) in widget.series.indexed)
        widget.mark == _Mark.bar
            ? _capOf(c, i, s.color)
            : KeycapCapColors.moulded(
                s.color ?? inks[i % inks.length],
                legend: c.background,
                shade: c.shadow,
              ),
    ];
    // A bar is a key, said by its top's plastic; a line is printed in its ink.
    final colours = [
      for (final (i, s) in widget.series.indexed)
        widget.mark == _Mark.bar
            ? caps[i].top
            : s.color ?? inks[i % inks.length],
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
    final line = _measure(context, '0', axis).height;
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
                    decoration: _keyFace(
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

/// [child] at the plot's top, on the far side from point [at], so the
/// point and its neighbours stay in view.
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

/// The picked point's label and each series' value, on a flat panel laid
/// over the well.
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
                        borderRadius: BorderRadius.circular(2),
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

/// Where each bar's key stands, series by series in each slot (from the
/// right when the page reads so), as wide as a key at most; a zero is an
/// empty slot at the foot.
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
    // The labels under it: every one that fits.
    final every = math.max(
      1,
      (count * labelSpacing / math.max(plot.width, 1)).ceil(),
    );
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
      for (final k in _barRects(chart, count)) {
        if (!k.zero) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(k.rect, const Radius.circular(1.5)),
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
          canvas.drawRRect(
            RRect.fromRectAndRadius(foot.inflate(1), const Radius.circular(3)),
            Paint()
              ..color = _glowOf(cap)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
        }
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(foot.inflate(1), const Radius.circular(3)),
            Paint()..color = floor,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(foot, const Radius.circular(2.5)),
            Paint()..color = cap.front,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(top, const Radius.circular(2)),
            Paint()..color = colours[si],
          );
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) => true;
}

/// A line chart: each series a line printed across the well, the scale
/// faint behind it, a legend under the well when there is more than one.
/// Arrow keys walk the points; the picked point's values show on a small
/// panel.
///
/// ```dart
/// KeycapLineChart(semanticLabel: 'Words written by week', labels: const ['W1', 'W2', 'W3'], series: const [KeycapChartSeries('Words', [1200, 1800, 1500])])
/// ```
class KeycapLineChart extends StatelessWidget {
  /// A line chart of [series] over [labels].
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

  /// The labels along the foot, one per value.
  final List<String> labels;

  /// The series.
  final List<KeycapChartSeries> series;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its height, the labels included.
  final double height;

  /// How a value reads, with its unit ("4 h", "€12"); plain figures in the
  /// reader's digits when null.
  final String Function(double value)? valueText;

  /// Whether its values are on their way (a spinner in the well).
  final bool loading;

  /// What the well says with nothing to show; Keycap's "No results" when
  /// null.
  final Widget? empty;

  /// Overrides, over [KeycapThemeData.chartStyle]: fill (the well's background)
  /// and padding.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// An area chart: a [KeycapLineChart] with each series' area shaded
/// under its line, for a total over time.
///
/// ```dart
/// KeycapAreaChart(semanticLabel: 'Notes by month', labels: const ['Jan', 'Feb', 'Mar'], series: const [KeycapChartSeries('Notes', [12, 19, 24])])
/// ```
class KeycapAreaChart extends StatelessWidget {
  /// An area chart of [series] over [labels].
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

  /// The labels along the foot, one per value.
  final List<String> labels;

  /// The series.
  final List<KeycapChartSeries> series;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its height, the labels included.
  final double height;

  /// How a value reads, with its unit ("4 h", "€12"); plain figures in the
  /// reader's digits when null.
  final String Function(double value)? valueText;

  /// Whether its values are on their way.
  final bool loading;

  /// What the well says with nothing to show.
  final Widget? empty;

  /// Overrides, over [KeycapThemeData.chartStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// A bar chart: a bar per label for each series, printed flat in the
/// well (they are read, not pressed); the picked label's bars stay full
/// colour, the rest fade.
///
/// ```dart
/// KeycapBarChart(semanticLabel: 'Notes by folder', labels: const ['Work', 'Home', 'Ideas'], series: const [KeycapChartSeries('Notes', [14, 9, 21])])
/// ```
class KeycapBarChart extends StatelessWidget {
  /// A bar chart of [series] over [labels].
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

  /// The labels along the foot, one per bar group.
  final List<String> labels;

  /// The series.
  final List<KeycapChartSeries> series;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its height, the labels included.
  final double height;

  /// How a value reads, with its unit ("4 h", "€12"); plain figures in the
  /// reader's digits when null.
  final String Function(double value)? valueText;

  /// Whether its values are on their way.
  final bool loading;

  /// What the well says with nothing to show.
  final Widget? empty;

  /// Overrides, over [KeycapThemeData.chartStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// A donut chart: each share an arc printed on a ring sunk in the well,
/// the total (or the picked share) in its middle, the shares listed beside
/// it.
///
/// ```dart
/// KeycapDonutChart(semanticLabel: 'Notes by folder', slices: const [('Work', 14), ('Home', 9), ('Ideas', 21)])
/// ```
class KeycapDonutChart extends StatefulWidget {
  /// A donut of [slices].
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

  /// The shares: a label and a value each.
  final List<(String label, double value)> slices;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// The well's side.
  final double size;

  /// The text under the total in its middle ("Notes", "Total").
  final String? centerLabel;

  /// How a value reads, with its unit ("4 h", "€12"); plain figures in the
  /// reader's digits when null.
  final String Function(double value)? valueText;

  /// Whether its values are on their way.
  final bool loading;

  /// What the well says with nothing to show.
  final Widget? empty;

  /// Overrides, over [KeycapThemeData.chartStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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
      for (var i = 0; i < widget.slices.length; i++) _capOf(c, i, null),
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
                                  borderRadius: BorderRadius.circular(2),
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

/// The words in a ring's hole: drawn smaller, whole, where the text size or
/// a small chart would carry them onto the ring.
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

/// A chart and, on request, its values as a table under it: a screen
/// reader's "Show data table" opens it, and with [toggle] a disclosure under
/// the chart opens and closes it for anyone. Once open, the disclosure stays
/// to close it.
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

/// A cell of a chart's table, as [KeycapTable] sets one: the headings in the
/// legend's small capitals, the rows on hairlines, figures at the end in
/// tabular widths.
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
        canvas.drawArc(
          rect,
          from,
          sweep * sign,
          false,
          Paint()
            ..color = _glowOf(cap)
            ..style = PaintingStyle.stroke
            ..strokeWidth = width + 2
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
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

/// A sparkline: a small line printed in muted colour, its last value an
/// accent dot; for a figure's trend in a row. Not a well of its own: it
/// sits beside the figure it explains.
///
/// ```dart
/// const KeycapSparkline(values: [3, 5, 4, 7, 6, 9], semanticLabel: 'Notes this week, rising')
/// ```
class KeycapSparkline extends StatelessWidget {
  /// A line of [values].
  const KeycapSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 72,
    this.height = 24,
    this.style,
  });

  /// The values, oldest first.
  final List<double> values;

  /// What it shows and which way it goes, for a screen reader.
  final String semanticLabel;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// Overrides, over [KeycapThemeData.chartStyle]: foreground (the line).
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize` and `fixedSize`.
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
    required this.rtl,
  });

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
          const Radius.circular(2),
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
          const Radius.circular(1.5),
        ),
        Paint()..color = cap.top,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.cap != cap ||
      old.rtl != rtl;
}
