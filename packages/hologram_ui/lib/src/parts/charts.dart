import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/oklch.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';

/// How a chart reacts to the pointer and to touch: to taps and drags, to taps
/// only, or only to the pointer above it.
///
/// {@category Data display}
typedef HologramChartInteraction = RawChartInteraction;

/// How a chart writes its values: what is before and after them, and the
/// decimal places.
///
/// {@category Data display}
typedef HologramChartValueFormat = RawChartValueFormat;

/// A point of a chart, by the index of its series and its own.
///
/// {@category Data display}
typedef HologramChartPoint = RawChartPointRef;

/// Whether the number of a [HologramStat] went up, down or stayed.
///
/// {@category Data display}
typedef HologramStatTrend = RawStatTrend;

/// Shows the numbers of several [HologramStat]s beside each other in one size,
/// the smallest that any of them needs.
///
/// ```dart
/// HologramStatGroup(
///   child: Row(
///     children: [Expanded(child: hours), Expanded(child: visits)],
///   ),
/// )
/// ```
///
/// {@category Data display}
typedef HologramStatGroup = RawStatGroup;

/// A series of values in a chart, with a name.
///
/// {@category Data display}
@immutable
class HologramChartSeries {
  /// A series with a [label] and [values].
  const HologramChartSeries(this.label, this.values, {this.color});

  /// The name.
  final String label;

  /// The values, one for each label; null leaves a gap.
  final List<double?> values;

  /// The colour; null uses the next one of the theme.
  final Color? color;
}

/// A series of points in a [HologramScatterChart], with a name.
///
/// {@category Data display}
@immutable
class HologramScatterSeries {
  /// A series with a [label] and [points].
  const HologramScatterSeries(this.label, this.points, {this.color});

  /// The name.
  final String label;

  /// The points, each with its x and y.
  final List<(double x, double y)> points;

  /// The colour; null uses the next one of the theme.
  final Color? color;
}

/// A slice of a [HologramDonutChart].
///
/// {@category Data display}
@immutable
class HologramChartSlice {
  /// A slice with a [label] and a [value].
  const HologramChartSlice(this.label, this.value, {this.color});

  /// The name.
  final String label;

  /// The value, which is drawn as a share of the total.
  final double value;

  /// The colour; null uses the next one of the theme.
  final Color? color;
}

// The axis words: the caption in figures of one width.
TextStyle _axisStyle(HologramThemeData theme, RawStyleOf look) {
  final base = theme.textTheme.caption.merge(look.textStyle);
  return base.copyWith(
    color: look.foregroundColor ?? theme.colors.inkMuted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

Size _measure(
  BuildContext context,
  String text,
  TextStyle style, {
  bool scaled = true,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: scaled
        ? MediaQuery.textScalerOf(context)
        : TextScaler.noScaling,
    maxLines: 1,
  )..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}

Widget _words(
  String text,
  TextStyle style, {
  TextAlign align = TextAlign.center,
}) => Text(
  text,
  style: style,
  maxLines: 1,
  softWrap: false,
  overflow: TextOverflow.visible,
  textAlign: align,
);

/// The colour of a series in the legend, as a short line.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.dot = false});

  final Color color;

  /// Whether it is a dot instead of a line.
  final bool dot;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 16,
    height: 10,
    child: HologramLightPaint(
      painter: (canvas, rect, pen) => dot
          ? pen.dot(canvas, rect.center, color, radius: 3.5)
          : pen.line(
              canvas,
              Path()
                ..moveTo(rect.left + 2, rect.center.dy)
                ..lineTo(rect.right - 2, rect.center.dy),
              color,
              width: 2.5,
            ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(
    this.entries,
    this.style, {
    this.dots = false,
    this.column = false,
  });

  final List<(String label, Color color)> entries;
  final TextStyle style;
  final bool dots;

  /// Whether the entries are below each other.
  final bool column;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final (label, color) in entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Swatch(color, dot: dots),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: style)),
          ],
        ),
    ];
    if (column) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            item,
          ],
        ],
      );
    }
    return Wrap(
      spacing: math.max(16, 1.4 * MediaQuery.textScalerOf(context).scale(12)),
      runSpacing: 6,
      children: items,
    );
  }
}

/// The values of the highlighted point, on a small surface over the chart.
class _Readout extends StatelessWidget {
  const _Readout(this.title, this.lines);

  final String title;
  final List<(String label, Color? color)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final t = theme.textTheme;
    final c = theme.colors;
    return IgnorePointer(
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        radius: hologramCorner(theme, 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty)
                Text(title, style: t.labelSmall.copyWith(color: c.ink)),
              for (final (label, color) in lines)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (color != null) ...[
                      _Swatch(color),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: t.caption.copyWith(
                          color: c.ink,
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

enum _Mark { line, area, bar, scatter }

// The light of a bar or a cell: the indicator's, in [color], lit while
// picked; the keyboard's pick locks the emitter on (the focus beam).
HologramLight _barLight(
  HologramThemeData theme,
  Color color, {
  bool picked = false,
  bool keyboard = false,
  double radius = 3,
  double strength = 1,
}) {
  final light = HologramLight.of(
    HologramSurfaceKind.indicator,
    {
      if (picked) ...{WidgetState.hovered, WidgetState.selected},
      if (picked && keyboard) WidgetState.focused,
    },
    colors: theme.colors,
    effects: theme.effects,
    radius: radius,
  );
  final core = color == theme.colors.light
      ? theme.colors.core
      : hologramCoreOf(color, night: theme.isDark);
  final day = !theme.isDark;
  // In light mode a bar is a mark to read on a lit page: a denser body, and a
  // rim that holds 3:1 against it.
  final body = day ? math.min(1.0, light.ink * 1.7) : light.ink;
  final rim = day ? math.min(1.25, light.edge * 1.45) : light.edge;
  if (strength >= 1) {
    return light.copyWith(light: color, core: core, ink: body, edge: rim);
  }
  return light.copyWith(
    light: color,
    core: core,
    fill: light.fill * strength,
    ink: body * strength,
    edge: rim * (0.45 + 0.55 * strength),
    bloom: light.bloom * strength,
  );
}

// A heatmap cell of [step] 1 to 4: the bars' light, from a faint plane to
// the densest light (in light mode, the vivid body).
HologramLight _heatLight(
  HologramThemeData theme,
  Color color, {
  required int step,
  bool picked = false,
  bool keyboard = false,
}) {
  final i = step.clamp(1, 4) - 1;
  final light = _barLight(
    theme,
    color,
    picked: picked,
    keyboard: keyboard,
    radius: 3,
  );
  final edge = const [0.6, 0.75, 0.9, 1.0][i];
  if (theme.isDark) {
    return light.copyWith(
      fill: light.fill * const [0.45, 0.95, 1.6, 2.4][i],
      edge: light.edge * edge,
      bloom: light.bloom * const [0.5, 0.8, 1.1, 1.5][i],
    );
  }
  // In light mode the steps deepen from a pale film to a deep body of the
  // light, so the least and the most stand apart from the page (3:1 and more).
  final (_, chroma, hue) = hologramOklchOf(color);
  return light.copyWith(
    core: hologramOklch(
      const [0.93, 0.85, 0.75, 0.64][i],
      (chroma - 0.005).clamp(0.02, 0.13),
      hue,
    ),
    ink: math.max(light.ink, const [0.55, 0.8, 1.0, 1.0][i]),
    edge: math.max(light.edge, 0.8) * edge,
    bloom: light.bloom * const [0.5, 0.8, 1.1, 1.4][i],
  );
}

// An empty heatmap cell: the track's light, fainter than any step.
HologramLight _emptyCell(HologramThemeData theme, Color color) {
  final track = HologramLight.of(
    HologramSurfaceKind.track,
    const {},
    colors: theme.colors,
    effects: theme.effects,
    radius: 3,
  );
  return track.copyWith(
    light: color,
    core: color == theme.colors.light
        ? theme.colors.core
        : hologramCoreOf(color, night: theme.isDark),
    fill: track.fill * 0.45,
    ink: track.ink * 0.45,
    edge: track.edge * 0.8,
  );
}

/// The light of a heatmap cell without a value: only a faint border.
HologramLight _missingCell(HologramThemeData theme, Color color) {
  final empty = _emptyCell(theme, color);
  return empty.copyWith(fill: 0, ink: 0, edge: empty.edge * 0.6);
}

class _Plot extends StatelessWidget {
  const _Plot({
    required this.mark,
    required this.series,
    required this.colors,
    required this.semanticLabel,
    required this.height,
    this.labels,
    this.horizontal = false,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.valueFormat,
    this.formatX,
    this.semanticSummary,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  final _Mark mark;
  final List<RawChartSeries> series;
  final List<Color?> colors;
  final String semanticLabel;
  final double height;
  final List<String>? labels;
  final bool horizontal;
  final RawChartInteraction interaction;
  final RawChartValueFormat? valueFormat;
  final String Function(double value)? formatX;
  final String? semanticSummary;
  final String? emptyLabel;
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.chartStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final axis = _axisStyle(theme, look);
    final defaults = hologramSeriesColors(c, count: series.length);
    final inks = [
      for (var i = 0; i < series.length; i++) colors[i] ?? defaults[i],
    ];
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final direction = Directionality.of(context);

    if (series.every((s) => s.points.every((p) => p.y == null))) {
      final words = emptyLabel ?? l.noResultsLabel;
      return Semantics(
        container: true,
        label: [semanticLabel, words].join(l.listSeparator),
        child: ExcludeSemantics(
          child: SizedBox(
            height: height,
            child: Center(
              child: Text(words, textAlign: TextAlign.center, style: axis),
            ),
          ),
        ),
      );
    }

    final names = labels;
    final count = names?.length ?? 0;
    final line = _measure(
      context,
      RawWidgetsLocalizations.of(context).formatDecimal(0),
      axis,
    ).height;
    // Bars as rows: their names stand in a column at the reading start,
    // seven ems at most whatever the text size.
    final nameWidth = horizontal && names != null
        ? math.min(
            7 * MediaQuery.textScalerOf(context).scale(axis.fontSize ?? 12),
            names.fold<double>(
              0,
              (w, s) => math.max(w, _measure(context, s, axis).width),
            ),
          )
        : 0.0;
    final padding = horizontal
        ? EdgeInsetsDirectional.only(
            start: nameWidth + 10,
            top: 6,
            end: 14,
            bottom: line + 10,
          )
        : EdgeInsetsDirectional.only(
            top: line / 2 + 6,
            end: 10,
            bottom: line + 12,
          );
    // Bars as rows grow to keep every name: a row is never thinner than its
    // words.
    final tall = horizontal && names != null
        ? math.max(height, count * (line + 8) + 6 + line + 10)
        // Larger text takes its labels' room from the plot: the chart grows
        // by it instead, so the plot keeps its height.
        : height +
              2 *
                  (line -
                      _measure(
                        context,
                        RawWidgetsLocalizations.of(context).formatDecimal(0),
                        axis,
                        scaled: false,
                      ).height);

    final chart = RawChart(
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      series: series,
      xAxis: mark == _Mark.bar ? RawChartXAxis.band : RawChartXAxis.linear,
      categories: mark == _Mark.bar ? names : null,
      direction: horizontal ? Axis.vertical : Axis.horizontal,
      picking: mark == _Mark.scatter
          ? RawChartPicking.nearest
          : RawChartPicking.alongX,
      yIncludesZero: mark != _Mark.scatter,
      interaction: interaction,
      formatX: names == null
          ? formatX
          : (x) {
              final i = x.round();
              return i >= 0 && i < count ? names[i] : '';
            },
      valueFormat: valueFormat,
      tickCount: 4,
      yLabelGutter: horizontal
          ? null
          : (ticks) =>
                RawScaleTick.widestLabel(
                  ticks,
                  style: axis,
                  textScaler: MediaQuery.textScalerOf(context),
                  textDirection: direction,
                ) +
                10,
      padding: padding,
      focusNode: focusNode,
      autofocus: autofocus,
      onActivePointChanged: onActivePointChanged,
      motion: theme.motion.travel,
      builder: (context, d) => _body(context, d, theme, axis, inks, written),
    );

    return RawChartBounds(
      plotHeight: tall,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: SizedBox(height: tall, child: chart),
          ),
          if (series.length > 1) ...[
            const SizedBox(height: 10),
            _Legend(
              [for (final (i, s) in series.indexed) (s.label, inks[i])],
              axis,
              dots: mark == _Mark.scatter,
            ),
          ],
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    RawChartDetails d,
    HologramThemeData theme,
    TextStyle axis,
    List<Color> inks,
    String Function(double) written,
  ) {
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final rtl = d.textDirection == TextDirection.rtl;
    final plot = d.plotArea;
    final focused = d.states.contains(WidgetState.focused);
    // The keys' place before their first arrow is the first reading.
    final active =
        d.active ??
        (focused && d.series.isNotEmpty && d.series.first.points.isNotEmpty
            ? const RawChartPointRef(0, 0)
            : null);
    final keyboard = focused && d.activeBy == null;
    final zero = d.y.map(0.0.clamp(d.y.min, d.y.max));
    final names = labels;
    final count = names?.length ?? 0;
    bool picked(int si, int i) =>
        active != null &&
        active.index == i &&
        (active.series == si || mark == _Mark.line || mark == _Mark.area);

    final children = <Widget>[];
    final stubs = <(Rect, Color)>[];
    // Where the marks stand, for the readout to keep off them.
    final bars = <(Rect, bool)>[];

    // Bars: each a column of the indicator's light, risen from the axis (a
    // negative one hangs from it, projected downward).
    if (mark == _Mark.bar) {
      final band = d.x as RawBandScale;
      final n = d.series.length;
      const gap = 3.0;
      final room = band.bandwidth.abs() * 0.74;
      final each = ((room - gap * (n - 1)) / n).clamp(2.0, 30.0);
      final group = each * n + gap * (n - 1);
      for (final (si, s) in d.series.indexed) {
        for (final (i, p) in s.points.indexed) {
          final v = p.y;
          if (v == null) continue;
          final slot = rtl && !horizontal ? n - 1 - si : si;
          final at = d.x.map(p.x) - group / 2 + slot * (each + gap);
          final end = d.y.map(v);
          final length = (end - zero).abs();
          if (length < 2) {
            // Nothing: a 2 px stub on the axis in the series' light.
            stubs.add((
              horizontal
                  ? Rect.fromLTWH(rtl ? zero - 2 : zero, at, 2, each)
                  : Rect.fromLTWH(at, zero - 2, each, 2),
              inks[si],
            ));
            continue;
          }
          final negative = v < 0;
          final Rect rect;
          if (horizontal) {
            final from = math.min(end, zero);
            rect = Rect.fromLTWH(from, at, length, each);
          } else {
            rect = Rect.fromLTWH(at, math.min(end, zero), each, length);
          }
          final lit = picked(si, i);
          bars.add((rect, lit));
          children.add(
            Positioned.fromRect(
              rect: rect,
              child: HologramSurface(
                light: _barLight(
                  theme,
                  inks[si],
                  picked: lit,
                  keyboard: keyboard,
                  radius: math.min(3, each / 2),
                ),
                buildDown: !horizontal && negative,
              ),
            ),
          );
        }
      }
    }

    void paint(Canvas canvas, Rect rect, HologramPen pen) {
      final o = rect.topLeft;
      final p = plot.shift(o);
      final z = zero + o.dy;
      final zx = zero + o.dx;
      final rule = Paint()
        ..color = c.rule.withValues(alpha: c.rule.a * 0.55)
        ..strokeWidth = 1;
      // The scale's rules, faint; the axis an emitter line.
      for (final tick in d.yTicks) {
        if ((tick.position - zero).abs() < 0.5) continue;
        if (horizontal) {
          final x = tick.position + o.dx;
          canvas.drawLine(Offset(x, p.top), Offset(x, p.bottom), rule);
        } else {
          final y = (tick.position + o.dy).roundToDouble() + 0.5;
          canvas.drawLine(Offset(p.left, y), Offset(p.right, y), rule);
        }
      }
      if (horizontal) {
        pen.emitter(
          canvas,
          Offset(zx, p.top),
          Offset(zx, p.bottom),
          c.light,
          lit: focused,
        );
      } else {
        pen.emitter(
          canvas,
          Offset(p.left, z),
          Offset(p.right, z),
          c.light,
          lit: focused,
        );
      }
      for (final (r, color) in stubs) {
        canvas.drawRect(r.shift(o), Paint()..color = color);
      }
      if (mark == _Mark.bar) return;

      final cursor = active != null && mark != _Mark.scatter
          ? d.positionOf(active)
          : null;
      if (cursor != null) {
        // The picked reading's beam, down to the emitter.
        pen.line(
          canvas,
          Path()
            ..moveTo(cursor.dx + o.dx, p.top)
            ..lineTo(cursor.dx + o.dx, z),
          c.light,
          width: 1,
          strength: 0.38,
          cap: StrokeCap.butt,
        );
      }
      final dots = <(Offset, Color, bool, int)>[];
      final spaced =
          d.series.isEmpty ||
          d.series.first.points.length < 2 ||
          plot.width / (d.series.first.points.length - 1) >= 14;
      for (final (si, s) in d.series.indexed) {
        final ink = inks[si];
        final runs = <List<Offset>>[];
        var run = <Offset>[];
        for (final pt in s.points) {
          if (pt.y == null) {
            if (run.isNotEmpty) runs.add(run);
            run = <Offset>[];
            continue;
          }
          run.add(Offset(d.x.map(pt.x), d.y.map(pt.y!)) + o);
        }
        if (run.isNotEmpty) runs.add(run);
        if (mark == _Mark.area) {
          for (final r in runs) {
            if (r.length < 2) continue;
            final shape = Path()..moveTo(r.first.dx, z);
            for (final q in r) {
              shape.lineTo(q.dx, q.dy);
            }
            shape
              ..lineTo(r.last.dx, z)
              ..close();
            final top = r.fold<double>(z, (t, q) => math.min(t, q.dy));
            pen.plane(
              canvas,
              shape,
              ink,
              emitterY: z,
              farY: math.min(top, z - 1),
              fill: theme.isDark ? 0.16 : 0.6,
              body: 0.5,
            );
          }
        }
        if (mark != _Mark.scatter) {
          for (final r in runs) {
            if (r.length < 2) continue;
            final path = Path()..moveTo(r.first.dx, r.first.dy);
            for (final q in r.skip(1)) {
              path.lineTo(q.dx, q.dy);
            }
            pen.line(canvas, path, ink);
          }
        }
        for (final (i, pt) in s.points.indexed) {
          final y = pt.y;
          if (y == null) continue;
          final at = Offset(d.x.map(pt.x), d.y.map(y)) + o;
          final hot = picked(si, i);
          final lone =
              (i == 0 || s.points[i - 1].y == null) &&
              (i == s.points.length - 1 || s.points[i + 1].y == null);
          if (hot || mark == _Mark.scatter || spaced || lone) {
            dots.add((at, ink, hot, si));
          }
        }
      }
      // The dots over every line, the picked ones over the rest and the
      // picked series' over the others', so no line hides a reading.
      int rank((Offset, Color, bool, int) e) =>
          !e.$3 ? 0 : (e.$4 == active?.series ? 2 : 1);
      dots.sort((a, b) => rank(a).compareTo(rank(b)));
      for (final (at, ink, hot, _) in dots) {
        pen.dot(
          canvas,
          at,
          ink,
          radius: mark == _Mark.scatter ? 3.5 : 2.6,
          hot: hot,
        );
      }
    }

    children.insert(
      0,
      Positioned.fill(child: HologramLightPaint(painter: paint)),
    );

    Widget at(
      double left,
      double top,
      double width,
      double height,
      Widget child,
    ) => Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: child,
    );
    final lineH = _measure(
      context,
      RawWidgetsLocalizations.of(context).formatDecimal(0),
      axis,
    ).height;
    // The value scale's figures, every second or third where they would
    // touch.
    if (horizontal) {
      final widths = [
        for (final t in d.yTicks) _measure(context, t.label, axis).width,
      ];
      final step = RawScaleTick.labelStep([
        for (final (i, t) in d.yTicks.indexed)
          (t.position - widths[i] / 2, t.position + widths[i] / 2),
      ], gap: 8);
      for (var i = 0; i < d.yTicks.length; i += step) {
        final t = d.yTicks[i];
        final w = widths[i] + 2;
        children.add(
          at(
            (t.position - w / 2).clamp(0.0, math.max(0.0, d.size.width - w)),
            plot.bottom + 6,
            w,
            lineH,
            _words(t.label, axis),
          ),
        );
      }
      if (names != null) {
        final step = (d.x as RawBandScale).step.abs();
        final every = math.max(1, ((lineH + 2) / math.max(1, step)).ceil());
        final room = math.max(
          0.0,
          (rtl ? d.size.width - plot.right : plot.left) - 10,
        );
        for (var i = 0; i < count; i += every) {
          children.add(
            at(
              rtl ? plot.right + 10 : 0,
              d.x.map(i.toDouble()) - lineH / 2,
              room,
              lineH,
              _words(names[i], axis, align: TextAlign.end),
            ),
          );
        }
      }
    } else {
      final gutter = math.max(
        0.0,
        (rtl ? d.size.width - plot.right : plot.left) - 10,
      );
      final gap = d.yTicks.length < 2
          ? double.infinity
          : (d.yTicks[1].position - d.yTicks[0].position).abs();
      final every = math.max(1, (lineH / gap).ceil());
      for (var i = 0; i < d.yTicks.length; i += every) {
        final t = d.yTicks[i];
        children.add(
          at(
            rtl ? plot.right + 10 : 0,
            t.position - lineH / 2,
            gutter,
            lineH,
            _words(t.label, axis, align: TextAlign.end),
          ),
        );
      }
      final entries = names != null
          ? [for (var i = 0; i < count; i++) (names[i], d.x.map(i.toDouble()))]
          : [for (final t in d.xTicks) (t.label, t.position)];
      final widths = [
        for (final e in entries) _measure(context, e.$1, axis).width + 2,
      ];
      final lefts = [
        for (final (i, e) in entries.indexed)
          (e.$2 - widths[i] / 2)
              .clamp(0.0, math.max(0.0, d.size.width - widths[i]))
              .toDouble(),
      ];
      final step = RawScaleTick.labelStep([
        for (final (i, left) in lefts.indexed) (left, left + widths[i]),
      ], gap: 8);
      for (var i = 0; i < entries.length; i += step) {
        children.add(
          at(
            lefts[i],
            plot.bottom + 8,
            widths[i],
            lineH,
            _words(entries[i].$1, axis),
          ),
        );
      }
    }

    // The picked reading on a pane beside it, off the other marks.
    final where =
        d.activePosition ?? (active == null ? null : d.positionOf(active));
    if (active != null && where != null) {
      final String title;
      final List<(String, Color?)> lines;
      if (mark == _Mark.scatter) {
        final p = d.series[active.series].points[active.index];
        title = d.series[active.series].label;
        lines = [
          (
            [
              formatX?.call(p.x) ?? l.formatDecimal(p.x),
              written(p.y ?? 0),
            ].join(l.listSeparator),
            null,
          ),
        ];
      } else {
        final one = d.series.length == 1;
        title = names != null && active.index < count
            ? names[active.index]
            : '';
        lines = [
          for (final (si, s) in d.series.indexed)
            if (active.index < s.points.length &&
                s.points[active.index].y != null &&
                (mark != _Mark.bar || one || si == active.series))
              (
                one
                    ? written(s.points[active.index].y!)
                    : '${s.label} ${written(s.points[active.index].y!)}',
                one ? null : inks[si],
              ),
        ];
      }
      if (lines.isNotEmpty || title.isNotEmpty) {
        final t = theme.textTheme;
        final caption = t.caption.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final head = title.isEmpty
            ? Size.zero
            : _measure(context, title, t.labelSmall);
        var width = head.width;
        var height = head.height;
        for (final (label, color) in lines) {
          final m = _measure(context, label, caption);
          width = math.max(width, m.width + (color == null ? 0 : 20));
          height += m.height;
        }
        final box = Size(width + 22, height + 14);
        // The marks it should not cover, as points along them; the picked
        // ones it must not.
        final marks = <Offset>[];
        final held = <Offset>[];
        for (final (r, lit) in bars) {
          for (var y = r.top; y <= r.bottom; y += 6) {
            for (var x = r.left; x <= r.right; x += 6) {
              (lit ? held : marks).add(Offset(x, y));
            }
          }
        }
        if (mark != _Mark.bar) {
          for (final (si, s) in d.series.indexed) {
            Offset? last;
            for (final (i, pt) in s.points.indexed) {
              final y = pt.y;
              if (y == null) {
                last = null;
                continue;
              }
              final q = Offset(d.x.map(pt.x), d.y.map(y));
              (picked(si, i) ? held : marks).add(q);
              if (last != null && mark != _Mark.scatter) {
                final n = ((q - last).distance / 4).ceil();
                for (var k = 1; k < n; k++) {
                  marks.add(Offset.lerp(last, q, k / n)!);
                }
              }
              last = q;
            }
          }
        }
        final spot = _readoutSpot(
          box: box,
          pick: where,
          plot: plot,
          chart: d.size,
          alongY: horizontal,
          marks: marks,
          held: held,
        );
        children.add(
          Positioned(
            left: spot.dx,
            top: spot.dy,
            child: _Readout(title, lines),
          ),
        );
      }
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }
}

// Where a readout of [box] stands: beside the picked reading at [pick], on
// the side and at the height where it covers the fewest [marks] (points
// along every line and over every bar) and none of [held] (the picked
// marks), the nearest such place to the pick. Beside it means across the
// reading's beam: left or right of it, over or under it, or over the plot;
// above or below a bar laid as a row ([alongY]).
Offset _readoutSpot({
  required Size box,
  required Offset pick,
  required Rect plot,
  required Size chart,
  required bool alongY,
  required List<Offset> marks,
  required List<Offset> held,
}) {
  const near = 10.0;
  double fit(double v, double lo, double hi) =>
      hi < lo ? lo : v.clamp(lo, hi).toDouble();
  // Each place it may stand, with what standing there costs before the
  // marks it covers.
  final spots = <(Offset, double)>[];
  if (alongY) {
    for (final y in [pick.dy + near, pick.dy - near - box.height]) {
      final top = fit(y, 0, chart.height - box.height);
      for (var x = plot.left; x <= plot.right - box.width + 0.5; x += 4) {
        spots.add((Offset(x, top), 0));
      }
      spots.add((
        Offset(fit(pick.dx - box.width / 2, 0, chart.width - box.width), top),
        0,
      ));
    }
  } else {
    // Off the scale's figures: inside the plot's width where it fits.
    final within = box.width <= plot.width;
    final lo = within ? plot.left : 0.0;
    final hi = within ? plot.right - box.width : chart.width - box.width;
    for (final x in [pick.dx + near, pick.dx - near - box.width]) {
      final left = fit(x, lo, hi);
      for (var y = plot.top; y <= plot.bottom - box.height + 0.5; y += 4) {
        spots.add((Offset(left, y), 0));
      }
      spots.add((Offset(left, fit(plot.top, 0, chart.height - box.height)), 0));
    }
    // Over the reading, or under it.
    final left = fit(pick.dx - box.width / 2, lo, hi);
    spots
      ..add((
        Offset(
          left,
          fit(pick.dy - near - box.height, 0, chart.height - box.height),
        ),
        0,
      ))
      ..add((Offset(left, fit(pick.dy + near, 0, plot.bottom - box.height)), 0))
      // Over the plot, clear of every mark: where bars stand close, the
      // one place that covers none, at a small cost so a free place inside
      // comes first.
      ..add((Offset(left, plot.top - box.height - 4), 3));
  }
  Offset? best;
  var bestCost = double.infinity;
  var bestDistance = double.infinity;
  for (final (at, base) in spots) {
    final r = (at & box).inflate(3);
    var cost = base;
    for (final q in held) {
      if (r.contains(q)) cost += 1000;
    }
    for (final q in marks) {
      if (r.contains(q)) cost += 1;
    }
    final distance = (r.center - pick).distance;
    if (cost < bestCost || (cost == bestCost && distance < bestDistance)) {
      best = at;
      bestCost = cost;
      bestDistance = distance;
    }
  }
  return best ?? plot.topLeft;
}

abstract class _SeriesChart extends StatelessWidget {
  const _SeriesChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueFormat,
    this.semanticSummary,
    this.interaction = HologramChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The labels at the bottom, one for each value.
  final List<String> labels;

  /// The series. With more than one there is a legend below.
  final List<HologramChartSeries> series;

  /// The name for a screen reader, such as "Hours of each day".
  final String semanticLabel;

  /// The height, with the labels.
  final double height;

  /// How the values are written; null writes only the number, as in the user's
  /// language.
  final HologramChartValueFormat? valueFormat;

  /// What a screen reader says about the values; null describes them.
  final String? semanticSummary;

  /// How it reacts to the pointer and to touch. Use
  /// [HologramChartInteraction.tapOnly] in a list that scrolls and
  /// [HologramChartInteraction.hoverOnly] on a card that opens with a tap.
  final HologramChartInteraction interaction;

  /// The text when there are no values; null uses "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the highlighted point, or with null when there is none.
  final ValueChanged<HologramChartPoint?>? onActivePointChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.chartStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the labels.
  final RawStyle? style;

  _Mark get _mark;

  bool get _horizontal => false;

  @override
  Widget build(BuildContext context) => _Plot(
    mark: _mark,
    labels: labels,
    horizontal: _horizontal,
    series: [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, v) in s.values.take(labels.length).indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ],
    colors: [for (final s in series) s.color],
    semanticLabel: semanticLabel,
    semanticSummary: semanticSummary,
    height: height,
    valueFormat: valueFormat,
    interaction: interaction,
    emptyLabel: emptyLabel,
    onActivePointChanged: onActivePointChanged,
    focusNode: focusNode,
    autofocus: autofocus,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(DoubleProperty('height', height, defaultValue: 200));
  }
}

/// A line chart.
///
/// The pointer, a finger or the arrow keys highlight a point and show its
/// values.
///
/// ```dart
/// HologramLineChart(semanticLabel: 'Hours by week', labels: const ['W1', 'W2', 'W3'], series: const [HologramChartSeries('Hours', [31, 36, 28])])
/// ```
///
/// {@category Data display}
class HologramLineChart extends _SeriesChart {
  /// A line chart of [series].
  const HologramLineChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  @override
  _Mark get _mark => _Mark.line;
}

/// An area chart: a [HologramLineChart] with the area below each line filled.
///
/// The pointer, a finger or the arrow keys highlight a point and show its
/// values.
///
/// ```dart
/// HologramAreaChart(semanticLabel: 'Visits by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [HologramChartSeries('Visits', [40, 65, 52])])
/// ```
///
/// {@category Data display}
class HologramAreaChart extends _SeriesChart {
  /// An area chart of [series].
  const HologramAreaChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  @override
  _Mark get _mark => _Mark.area;
}

/// A bar chart, with upright bars or with [horizontal] ones.
///
/// Negative values go the other way, and a value that is null has no bar. The
/// pointer, a finger or the arrow keys highlight a bar and show its values.
///
/// ```dart
/// HologramBarChart(semanticLabel: 'Hours by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [HologramChartSeries('Hours', [4, 6.5, 0])])
/// ```
///
/// {@category Data display}
class HologramBarChart extends _SeriesChart {
  /// A bar chart of [series].
  const HologramBarChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    this.horizontal = false,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// Whether the bars are horizontal, for long labels or many of them.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  bool get _horizontal => horizontal;
}

/// A scatter chart.
///
/// The pointer, a finger or the arrow keys highlight a point and show its
/// values.
///
/// ```dart
/// HologramScatterChart(semanticLabel: 'Hours by tasks', series: const [HologramScatterSeries('Days', [(2, 1.5), (5, 4.2), (9, 6.8)])])
/// ```
///
/// {@category Data display}
class HologramScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const HologramScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 200,
    this.valueFormat,
    this.formatX,
    this.semanticSummary,
    this.interaction = HologramChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series. With more than one there is a legend below.
  final List<HologramScatterSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height, with the labels.
  final double height;

  /// How the y values are written.
  final HologramChartValueFormat? valueFormat;

  /// The text for an x value; null writes the number as in the user's language.
  final String Function(double x)? formatX;

  /// What a screen reader says about the values; null describes them.
  final String? semanticSummary;

  /// How it reacts to the pointer and to touch.
  final HologramChartInteraction interaction;

  /// The text when there are no values; null uses "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the highlighted point, or with null when there is none.
  final ValueChanged<HologramChartPoint?>? onActivePointChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.chartStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the labels.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => _Plot(
    mark: _Mark.scatter,
    series: [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (x, y) in [
              ...s.points,
            ]..sort((a, b) => a.$1.compareTo(b.$1)))
              RawChartPoint(x, y),
          ],
        ),
    ],
    colors: [for (final s in series) s.color],
    semanticLabel: semanticLabel,
    semanticSummary: semanticSummary,
    height: height,
    valueFormat: valueFormat,
    formatX: formatX,
    interaction: interaction,
    emptyLabel: emptyLabel,
    onActivePointChanged: onActivePointChanged,
    focusNode: focusNode,
    autofocus: autofocus,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length));
  }
}

/// A small line without axes, to show a trend beside a number, with a dot at
/// its last value.
///
/// ```dart
/// const HologramSparkline(values: [3, 5, 4, 8, 7], semanticLabel: 'Up over five days')
/// ```
///
/// {@category Data display}
class HologramSparkline extends StatelessWidget {
  /// A line of [values], [width] by [height].
  const HologramSparkline({
    super.key,
    required this.values,
    this.width = 80,
    this.height = 24,
    this.color,
    this.area = false,
    this.semanticLabel,
    this.style,
  });

  /// The values, the oldest first.
  final List<double> values;

  /// The width.
  final double width;

  /// The height with a normal text size. It grows with the text.
  final double height;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// Whether the area below the line is filled.
  final bool area;

  /// What a screen reader says for it; null says nothing.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.chartStyle].
  ///
  /// Uses only effects ([HologramEffects.asStyle]); [color] is the colour.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.chartStyle], build);
    if (own != null) return own;
    final ink = color ?? theme.colors.light;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final picture = SizedBox(
      width: width,
      height: height * _grown(context),
      child: HologramLightPaint(
        painter: (canvas, rect, pen) {
          if (values.isEmpty) return;
          final lo = values.reduce(math.min);
          final hi = values.reduce(math.max);
          final span = hi - lo;
          // Room for the dot and the line's bloom inside the box.
          final r = rect.deflate(4);
          Offset at(int i) {
            final f = values.length == 1 ? 1.0 : i / (values.length - 1);
            final x = rtl ? r.right - f * r.width : r.left + f * r.width;
            final y = span == 0
                ? r.center.dy
                : r.bottom - (values[i] - lo) / span * r.height;
            return Offset(x, y);
          }

          final path = Path()..moveTo(at(0).dx, at(0).dy);
          for (var i = 1; i < values.length; i++) {
            path.lineTo(at(i).dx, at(i).dy);
          }
          if (area && values.length > 1) {
            final shape = Path.from(path)
              ..lineTo(at(values.length - 1).dx, rect.bottom)
              ..lineTo(at(0).dx, rect.bottom)
              ..close();
            pen.plane(
              canvas,
              shape,
              ink,
              emitterY: rect.bottom,
              farY: r.top,
              fill: theme.isDark ? 0.16 : 0.6,
              body: 0.5,
            );
          }
          if (values.length > 1) pen.line(canvas, path, ink, width: 1.5);
          pen.dot(canvas, at(values.length - 1), ink, radius: 2.2);
        },
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: picture);
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: ExcludeSemantics(child: picture),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// How much larger the reader's text is than its usual size, up to twice: a
// ring and a sparkline grow by it with the words they stand among.
double _grown(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.0);

// An annular sector of a ring centred on [c], from radius [inner] to
// [outer], over [sweep] radians from [start].
Path _sector(Offset c, double inner, double outer, double start, double sweep) {
  final o = Rect.fromCircle(center: c, radius: outer);
  final i = Rect.fromCircle(center: c, radius: inner);
  return Path()
    ..arcTo(o, start, sweep, true)
    ..arcTo(i, start + sweep, -sweep, false)
    ..close();
}

/// A donut chart, with the total in the middle and a legend beside or below it.
///
/// The pointer, a finger or the arrow keys highlight a slice and show its value
/// in the middle.
///
/// ```dart
/// HologramDonutChart(semanticLabel: 'Hours by project', slices: const [HologramChartSlice('Studio', 14), HologramChartSlice('Website', 9)])
/// ```
///
/// {@category Data display}
class HologramDonutChart extends StatelessWidget {
  /// A donut chart of [slices].
  const HologramDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 168,
    this.thickness = 18,
    this.centerLabel,
    this.valueFormat,
    this.semanticSummary,
    this.interaction = HologramChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.legend = true,
    this.onActiveSliceChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices.
  final List<HologramChartSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width and height with a normal text size. It grows with the text.
  final double size;

  /// The width of the ring.
  final double thickness;

  /// The text below the total in the middle, such as "Hours".
  final String? centerLabel;

  /// How the values are written.
  final HologramChartValueFormat? valueFormat;

  /// What a screen reader says about the values; null describes them.
  final String? semanticSummary;

  /// How it reacts to the pointer and to touch.
  final HologramChartInteraction interaction;

  /// The text in the middle when there are no values; null uses "No results" in
  /// the user's language.
  final String? emptyLabel;

  /// Whether there is a legend, beside the ring or below it when there is no
  /// room.
  final bool legend;

  /// Called with the index of the highlighted slice, or with null when there is
  /// none.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.donutChartStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the legend and the text below
  /// the total.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [
      style,
      theme.donutChartStyle,
    ], build);
    if (own != null) return own;
    return LayoutBuilder(
      // No wider than the room it is given.
      builder: (context, box) => _build(context, box.maxWidth),
    );
  }

  Widget _build(BuildContext context, double room) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.donutChartStyle], const {});
    final axis = _axisStyle(theme, look);
    final defaults = hologramSeriesColors(c, count: slices.length);
    final inks = [for (final (i, s) in slices.indexed) s.color ?? defaults[i]];
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final total = slices.fold<double>(0, (a, s) => a + math.max(0, s.value));
    final size = math.min(this.size * _grown(context), room);
    final hole = ((size / 2 - thickness) / (size / 2)).clamp(0.0, 0.95);

    Widget middle(String figure, String? words, {Color? color}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          figure,
          maxLines: 1,
          style: t.title.copyWith(
            color: color ?? c.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (words != null)
          Text(words, maxLines: 2, textAlign: TextAlign.center, style: axis),
      ],
    );

    if (total <= 0) {
      final words = emptyLabel ?? l.noResultsLabel;
      return Semantics(
        container: true,
        label: [semanticLabel, words].join(l.listSeparator),
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: HologramLightPaint(
                    painter: (canvas, rect, pen) {
                      final r = rect.shortestSide / 2;
                      pen.plane(
                        canvas,
                        _sector(
                          rect.center,
                          r - thickness,
                          r - 1,
                          0,
                          2 * math.pi - 0.0001,
                        ),
                        c.light,
                        emitterY: rect.bottom,
                        farY: rect.top,
                        fill: theme.isDark ? 0.05 : 0.3,
                        edge: 0.3,
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(thickness + 6),
                  child: Text(words, textAlign: TextAlign.center, style: axis),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ring = RawPieChart(
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      slices: [
        for (final s in slices)
          RawPieSlice(label: s.label, value: math.max(0, s.value)),
      ],
      holeRadius: hole,
      valueFormat: valueFormat,
      interaction: interaction,
      onActiveSliceChanged: onActiveSliceChanged,
      focusNode: focusNode,
      autofocus: autofocus,
      motion: theme.motion.travel,
      builder: (context, d) {
        final focused = d.states.contains(WidgetState.focused);
        final active = d.active ?? (focused ? 0 : null);
        final keyboard = focused && d.activeBy == null;
        final picked = active == null ? null : d.slices[active];
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: HologramLightPaint(
                painter: (canvas, rect, pen) {
                  final centre = d.centre + rect.topLeft;
                  final outer = d.radius - 1;
                  final inner = d.holeRadius;
                  // A gap of about 2 px between shares, at the ring's middle.
                  final mid = (outer + inner) / 2;
                  final gap = 2.2 / math.max(mid, 1);
                  for (final (i, s) in d.slices.indexed) {
                    if (s.sweepAngle.abs() < 1e-4) continue;
                    final lit = i == active;
                    final sign = s.sweepAngle.sign;
                    final room = s.sweepAngle.abs() > gap * 2 ? gap : 0.0;
                    final shape = _sector(
                      centre,
                      inner + (lit ? 0 : 1),
                      outer - (lit ? 0 : 1),
                      s.startAngle + sign * room / 2,
                      s.sweepAngle - sign * room,
                    );
                    pen.plane(
                      canvas,
                      shape,
                      inks[i],
                      emitterY: centre.dy + outer,
                      farY: centre.dy - outer,
                      fill: theme.isDark
                          ? (lit ? 0.46 : 0.3)
                          : (lit ? 0.5 : 0.55),
                      body: theme.isDark ? (lit ? 0.9 : 0.55) : (lit ? 1 : 0.6),
                      edge: lit ? 1 : 0.85,
                      bloom: lit ? 1.4 : 0.6,
                    );
                    if (lit && keyboard) {
                      // The keyboard's pick: the share's rim burns hot.
                      pen.line(
                        canvas,
                        Path()..addArc(
                          Rect.fromCircle(center: centre, radius: outer + 3),
                          s.startAngle + sign * room / 2,
                          s.sweepAngle - sign * room,
                        ),
                        inks[i],
                        width: 1.5,
                        hot: true,
                      );
                    }
                  }
                },
              ),
            ),
            // The words keep to the square inside the hole, a little in
            // from the ring.
            Padding(
              padding: EdgeInsets.all(
                math.max(0, d.size.shortestSide / 2 - d.holeRadius * 0.68),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: picked == null
                    ? middle(written(total), centerLabel)
                    : middle(
                        written(picked.value),
                        '${picked.label} · ${l.formatDecimal(picked.share * 100, fractionDigits: 0)}%',
                      ),
              ),
            ),
          ],
        );
      },
    );

    final ringBox = SizedBox.square(dimension: size, child: ring);
    if (!legend) return ringBox;
    final entries = [for (final (i, s) in slices.indexed) (s.label, inks[i])];
    // The shares listed beside the ring where the room holds them, under it
    // where it does not.
    final widest = slices.fold<double>(
      0,
      (w, s) => math.max(w, _measure(context, s.label, axis).width),
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= size + 24 + 22 + widest) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ringBox,
              const SizedBox(width: 24),
              Flexible(child: _Legend(entries, axis, column: true)),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ringBox,
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.max(size * 1.6, 240)),
              child: _Legend(entries, axis),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length));
  }
}

/// A value on an arc, with the number in the middle.
///
/// With [low], [high] and [optimum] it is green when the value is good, amber
/// when it is less good, and red when it is bad.
///
/// ```dart
/// HologramGauge(value: 72, max: 100, label: 'Focus', semanticLabel: 'Focus score')
/// ```
///
/// {@category Data display}
class HologramGauge extends StatelessWidget {
  /// A gauge for a [value] between [min] and [max].
  const HologramGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.size = 148,
    this.thickness = 10,
    this.label,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  });

  /// The value.
  final double value;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Values below this are low.
  final double? low;

  /// Values above this are high.
  final double? high;

  /// The best value.
  final double? optimum;

  /// The width with a normal text size. It grows with the text.
  final double size;

  /// The width of the arc.
  final double thickness;

  /// The text below the number, such as "Focus".
  final String? label;

  /// How the value is written.
  final HologramChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for the value; null uses the one that is shown.
  final String? semanticValue;

  /// Its style, over [HologramThemeData.gaugeStyle].
  ///
  /// Uses `sideColor` for the arc instead of green, amber or red, and
  /// `foregroundColor` and `textStyle` for the texts.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.gaugeStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final t = theme.textTheme;
    final look = RawStyleOf([style, theme.gaugeStyle], const {});
    final axis = _axisStyle(theme, look);
    final zoned = low != null || high != null;
    return RawGauge(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel,
      semanticValue: semanticValue,
      builder: (context, d) {
        final tone = !zoned
            ? null
            : switch (d.zone) {
                RawMeterZone.optimum => HologramTone.success,
                RawMeterZone.suboptimal => HologramTone.warning,
                RawMeterZone.critical => HologramTone.danger,
              };
        final run = look.sideColor ?? c.toneLight(tone);
        final figure = t.title.copyWith(
          color: look.foregroundColor ?? c.ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        // The words stand in the ring's middle; larger text grows the gauge,
        // so their corners stay inside the ring's hole.
        final value = _measure(context, d.valueLabel, figure);
        final name = label == null
            ? Size.zero
            : _measure(context, label!, axis);
        final words = Size(
          math.max(value.width, name.width) + 8,
          value.height + name.height,
        );
        final want = math.max(
          size * _grown(context),
          2 * (words.center(Offset.zero).distance + thickness + 10),
        );
        // No wider than the room it is given: its words shrink to the hole
        // there.
        return LayoutBuilder(
          builder: (context, box) {
            final size = math.min(want, box.maxWidth);
            // A 270° arc is about 0.85 of its width tall.
            return SizedBox(
              width: size,
              height: size * 0.86,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        final r = size / 2 - thickness / 2 - 3;
                        final centre = Offset(
                          rect.center.dx,
                          rect.top + size / 2,
                        );
                        // The track: a faint band of light with a dim edge, as a
                        // slider's.
                        pen.plane(
                          canvas,
                          _sector(
                            centre,
                            r - thickness / 2,
                            r + thickness / 2,
                            d.startAngle,
                            d.sweepAngle,
                          ),
                          run,
                          emitterY: centre.dy + r,
                          farY: centre.dy - r,
                          fill: theme.isDark ? 0.08 : 0.5,
                          edge: theme.isDark ? 0.36 : 0.45,
                        );
                        final sweep = d.valueAngle - d.startAngle;
                        if (sweep.abs() > 0.002) {
                          pen.plane(
                            canvas,
                            _sector(
                              centre,
                              r - thickness / 2,
                              r + thickness / 2,
                              d.startAngle,
                              sweep,
                            ),
                            run,
                            emitterY: centre.dy + r,
                            farY: centre.dy - r,
                            fill: theme.isDark ? 0.3 : 0.3,
                            body: 1,
                            edge: 0.95,
                            bloom: 1,
                          );
                        }
                        // The low and high marks: short ticks across the arc.
                        for (final f in [
                          if (low != null) d.lowFraction,
                          if (high != null) d.highFraction,
                        ]) {
                          final a = d.startAngle + d.sweepAngle * f;
                          final from =
                              centre +
                              RawGaugeDetails.offsetOf(
                                a,
                                r - thickness / 2 - 3,
                              );
                          final to =
                              centre +
                              RawGaugeDetails.offsetOf(
                                a,
                                r + thickness / 2 + 3,
                              );
                          pen.line(
                            canvas,
                            Path()
                              ..moveTo(from.dx, from.dy)
                              ..lineTo(to.dx, to.dy),
                            c.light,
                            width: 1.5,
                            cap: StrokeCap.butt,
                          );
                        }
                      },
                    ),
                  ),
                  Positioned(
                    left: thickness + 8,
                    right: thickness + 8,
                    top: 0,
                    height: size,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(d.valueLabel, maxLines: 1, style: figure),
                            if (label != null)
                              Text(label!, maxLines: 1, style: axis),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}

/// Values in a grid, such as hours for each weekday: the larger a value, the
/// stronger the colour, in five steps.
///
/// A cell without a value has only a faint border. The pointer, a finger or the
/// arrow keys highlight a cell, and its value is shown below the grid.
///
/// ```dart
/// HologramHeatmap(semanticLabel: 'Focus hours', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['9', '10', '11'], values: const [[1, 0, 4], [2, 6, null]])
/// ```
///
/// {@category Data display}
class HologramHeatmap extends StatelessWidget {
  /// A heatmap of [values].
  const HologramHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.cell = 22,
    this.color,
    this.valueFormat,
    this.semanticSummary,
    this.interaction = HologramChartInteraction.tapAndDrag,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values, row by row; null for a cell without one.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the weakest colour; null uses the smallest one.
  final double? min;

  /// The value of the strongest colour; null uses the largest one.
  final double? max;

  /// The size of a cell with the gap beside it. It is smaller where there is no
  /// room.
  final double cell;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// How the values are written.
  final HologramChartValueFormat? valueFormat;

  /// What a screen reader says about the values; null describes them.
  final String? semanticSummary;

  /// How it reacts to the pointer and to touch.
  final HologramChartInteraction interaction;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.heatmapStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the labels.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.heatmapStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.heatmapStyle], const {});
    final axis = _axisStyle(theme, look);
    final ink = color ?? c.light;
    final line = _measure(
      context,
      RawWidgetsLocalizations.of(context).formatDecimal(0),
      axis,
    ).height;
    final rowsWidth = math.min(
      6 * MediaQuery.textScalerOf(context).scale(axis.fontSize ?? 12),
      rowLabels.fold<double>(
        0,
        (w, s) => math.max(w, _measure(context, s, axis).width),
      ),
    );
    final columns = values.fold<int>(0, (n, r) => math.max(n, r.length));
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    return LayoutBuilder(
      builder: (context, box) {
        final start = rowsWidth + 8;
        final room = box.maxWidth.isFinite
            ? box.maxWidth - start - 4
            : columns * cell;
        // Cells grow with the reader's text, as their names do.
        final want = MediaQuery.textScalerOf(context).scale(cell);
        final each = columns == 0 ? want : math.min(want, room / columns);
        final width = start + each * columns + 4;
        // A row is never thinner than its name, so larger text spaces the
        // rows out; a cell stays square in it.
        final row = math.max(each, line + 2);
        final gridHeight = row * values.length;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return RawHeatmap(
          values: values,
          rowLabels: rowLabels,
          columnLabels: columnLabels,
          semanticLabel: semanticLabel,
          semanticSummary: semanticSummary,
          min: min,
          max: max,
          valueFormat: valueFormat,
          interaction: interaction,
          focusNode: focusNode,
          autofocus: autofocus,
          padding: EdgeInsetsDirectional.only(
            start: start,
            top: line + 6,
            end: 4,
            bottom: line + 10,
          ),
          builder: (context, d) {
            final focused = d.states.contains(WidgetState.focused);
            final keyboard = focused && d.activeBy == null;
            // The keys' place before their first arrow is the first cell.
            RawHeatmapCell? first() {
              for (var r = 0; r < d.rows; r++) {
                for (var col = 0; col < d.values[r].length; col++) {
                  if (d.values[r][col] != null) return RawHeatmapCell(r, col);
                }
              }
              return null;
            }

            final active = d.active ?? (focused ? first() : null);
            final children = <Widget>[];
            const gap = 3.0;
            for (var r = 0; r < d.rows; r++) {
              for (var col = 0; col < d.columns; col++) {
                final v = col < d.values[r].length ? d.values[r][col] : null;
                final at = RawHeatmapCell(r, col);
                final box = d.cellRect(at);
                final rect = Rect.fromCenter(
                  center: box.center,
                  width: box.width - gap,
                  height: math.min(box.width, box.height) - gap,
                );
                if (v == null) {
                  // No data: its place kept, a faint rim and no light, so
                  // it reads apart from a zero.
                  children.add(
                    Positioned.fromRect(
                      rect: rect,
                      child: HologramSurface(light: _missingCell(theme, ink)),
                    ),
                  );
                  continue;
                }
                final f = d.fractionOf(v);
                // Steps: the empty track, three steps of light, the full
                // light.
                final step = f <= 0
                    ? 0
                    : (f >= 1 ? 4 : (f * 3).ceil().clamp(1, 3));
                final lit = at == active;
                children.add(
                  Positioned.fromRect(
                    rect: rect,
                    child: HologramSurface(
                      light: step == 0 && !lit
                          ? _emptyCell(theme, ink)
                          : _heatLight(
                              theme,
                              ink,
                              step: math.max(1, step),
                              picked: lit,
                              keyboard: keyboard,
                            ),
                    ),
                  ),
                );
              }
            }
            // The rows' and the columns' names, every column whose name fits.
            for (var r = 0; r < d.rows && r < rowLabels.length; r++) {
              final rect = d.cellRect(RawHeatmapCell(r, 0));
              children.add(
                Positioned(
                  left: rtl ? null : 0,
                  right: rtl ? 0 : null,
                  width: rowsWidth,
                  top: rect.center.dy - line / 2,
                  height: line,
                  child: _words(rowLabels[r], axis, align: TextAlign.end),
                ),
              );
            }
            final widths = [
              for (final s in columnLabels)
                _measure(context, s, axis).width + 2,
            ];
            final spans = [
              for (
                var col = 0;
                col < columnLabels.length && col < d.columns;
                col++
              )
                (
                  d.cellRect(RawHeatmapCell(0, col)).center.dx -
                      widths[col] / 2,
                  d.cellRect(RawHeatmapCell(0, col)).center.dx +
                      widths[col] / 2,
                ),
            ];
            final step = spans.isEmpty
                ? 1
                : RawScaleTick.labelStep(spans, gap: 6);
            for (var col = 0; col < spans.length; col += step) {
              children.add(
                Positioned(
                  left: spans[col].$1,
                  width: widths[col],
                  top: 0,
                  height: line,
                  child: _words(columnLabels[col], axis),
                ),
              );
            }
            // The picked cell in words under the grid; at rest, the scale.
            if (active != null) {
              final v = d.valueAt(active);
              final words = [
                if (active.row < rowLabels.length) rowLabels[active.row],
                if (active.column < columnLabels.length)
                  columnLabels[active.column],
              ].join(l.listSeparator);
              children.add(
                Positioned(
                  left: rtl ? null : start,
                  right: rtl ? start : null,
                  top: d.grid.bottom + 6,
                  height: line,
                  child: Text(
                    v == null ? words : '$words: ${written(v)}',
                    maxLines: 1,
                    style: axis.copyWith(color: c.ink),
                  ),
                ),
              );
            } else {
              // At rest, the scale in its place: the least value, the steps
              // of light, the most.
              children.add(
                Positioned(
                  left: rtl ? null : start,
                  right: rtl ? start : null,
                  top: d.grid.bottom + 6,
                  height: line,
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        Text(written(d.min), maxLines: 1, style: axis),
                        const SizedBox(width: 3),
                        for (var step = 0; step <= 4; step++)
                          SizedBox(
                            // As tall as about two thirds of a line of its
                            // words, so it grows with them.
                            width: (line * 0.62).roundToDouble() * 1.4,
                            height: (line * 0.62).roundToDouble(),
                            child: HologramSurface(
                              light: step == 0
                                  ? _emptyCell(theme, ink)
                                  : _heatLight(
                                      theme,
                                      ink,
                                      step: step,
                                      picked: false,
                                      keyboard: false,
                                    ),
                            ),
                          ),
                        const SizedBox(width: 3),
                        Text(written(d.max), maxLines: 1, style: axis),
                      ],
                    ),
                  ),
                ),
              );
            }
            return Stack(clipBehavior: Clip.none, children: children);
          },
        ).sized(width, line + 6 + gridHeight + line + 10);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('rows', values.length));
  }
}

extension on Widget {
  Widget sized(double width, double height) =>
      SizedBox(width: width, height: height, child: this);
}

/// A number with a label, such as the most important one on a dashboard.
///
/// It can also show how much it changed, compared with what, and a small line
/// of its [history].
///
/// Put several beside each other into a [HologramStatGroup], so that their
/// numbers have the same size.
///
/// ```dart
/// const HologramStat(label: 'Focus time', value: '31 h 20 m', change: '8%', trend: HologramStatTrend.up, comparison: 'vs last week')
/// ```
///
/// {@category Data display}
class HologramStat extends StatelessWidget {
  /// A [value] with a [label].
  const HologramStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.onPressed,
    this.style,
  });

  /// What the number is.
  final String label;

  /// The number, as text.
  final String value;

  /// How much it changed, such as "8%". It needs a [trend].
  final String? change;

  /// Whether it went up or down.
  final HologramStatTrend? trend;

  /// Whether going up is good, in green; use false for costs or errors.
  final bool increaseIsPositive;

  /// What the change is compared with, such as "vs last week".
  final String? comparison;

  /// A small text below.
  final String? footnote;

  /// The earlier values, the oldest first, shown as a small line.
  final List<double>? history;

  /// What a screen reader says for the [history], such as "rising for five
  /// days".
  final String? historySummary;

  /// Called on a tap; null for one that can't be tapped.
  final VoidCallback? onPressed;

  /// Its style, over [HologramThemeData.statStyle].
  ///
  /// Uses `sideColor` for the surface, `foregroundColor` and `textStyle` for
  /// the number, and `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    return RawStat(
      label: label,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: (context, d) {
        Widget face(Set<WidgetState> states) {
          final look = RawStyleOf([style, theme.statStyle], states);
          final tone = switch (d.sentiment) {
            RawStatSentiment.positive => HologramTone.success,
            RawStatSentiment.negative => HologramTone.danger,
            RawStatSentiment.neutral => null,
          };
          final ink = tone == null ? c.inkMuted : c.toneLight(tone);
          // The arrow says which way; the change stays whole in its own
          // direction, whatever the words round it.
          final moved = d.change == null ? null : '\u2068${d.change}\u2069';
          // Drawn, not written: the look's typeface has no arrows.
          final arrow = switch (d.trend) {
            RawStatTrend.up => LucideIcons.arrowUp,
            RawStatTrend.down => LucideIcons.arrowDown,
            _ => LucideIcons.arrowRight,
          };
          return HologramSurface(
            kind: HologramSurfaceKind.plane,
            states: states,
            color: look.sideColor,
            effects: look.effects,
            radius: theme.panelRadius,
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.label, style: t.secondary),
                  const SizedBox(height: 4),
                  RawStatValue(
                    fit: true,
                    child: Text(
                      d.value,
                      maxLines: 1,
                      style: t.figure
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor ?? c.ink),
                    ),
                  ),
                  if (moved != null || d.comparison != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (moved != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 3,
                            children: [
                              Icon(
                                arrow,
                                size: hologramGlyphSize(context, 13),
                                color: ink,
                              ),
                              Flexible(
                                child: Text(
                                  moved,
                                  style: t.labelSmall.copyWith(
                                    color: ink,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (d.comparison != null)
                          Text(d.comparison!, style: t.caption),
                      ],
                    ),
                  ],
                  if (d.history.length > 1) ...[
                    const SizedBox(height: 10),
                    // As wide as the tile, and no LayoutBuilder, which can't
                    // tell an IntrinsicHeight how tall the tile is.
                    LimitedBox(
                      maxWidth: 160,
                      child: HologramSparkline(
                        values: d.history,
                        width: double.infinity,
                        height: 28,
                        area: true,
                        color: look.sideColor,
                      ),
                    ),
                  ],
                  if (d.footnote != null) ...[
                    const SizedBox(height: 8),
                    Text(d.footnote!, style: t.caption),
                  ],
                ],
              ),
            ),
          );
        }

        final press = onPressed;
        if (press == null) {
          return Semantics(
            container: true,
            label: d.label,
            value: d.semanticsValue,
            child: ExcludeSemantics(child: face(const {})),
          );
        }
        return RawButton(
          onPressed: press,
          semanticLabel: '${d.label}, ${d.semanticsValue}',
          mouseCursor: SystemMouseCursors.click,
          builder: (context, states, _) =>
              ExcludeSemantics(child: face(states)),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value));
  }
}
