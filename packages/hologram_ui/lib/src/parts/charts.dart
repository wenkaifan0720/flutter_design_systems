import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/oklch.dart';
import '../theme/theme.dart';
import 'light_paint.dart';

/// How a chart takes touches and clicks: a tap that picks, a drag that
/// scrubs, or neither (a chart in a list that scrolls, on a card that
/// opens).
///
/// {@category Data display}
typedef HologramChartInteraction = RawChartInteraction;

/// How a chart writes its values: a prefix, a suffix, the decimals.
///
/// {@category Data display}
typedef HologramChartValueFormat = RawChartValueFormat;

/// A point of a chart, by its series and its place in it.
///
/// {@category Data display}
typedef HologramChartPoint = RawChartPointRef;

/// Which way a [HologramStat]'s figure moved.
///
/// {@category Data display}
typedef HologramStatTrend = RawStatTrend;

/// One series of a chart: its name and its values, one for each label (a
/// null value is a gap).
///
/// {@category Data display}
@immutable
class HologramChartSeries {
  /// A series named [label] of [values].
  const HologramChartSeries(this.label, this.values, {this.color});

  /// Its name, in the legend and the readout.
  final String label;

  /// Its values, in the labels' order; null, a gap.
  final List<double?> values;

  /// Its light; the theme's series colours in turn when null.
  final Color? color;
}

/// One series of a [HologramScatterChart]: its name and its points.
///
/// {@category Data display}
@immutable
class HologramScatterSeries {
  /// A series named [label] of [points].
  const HologramScatterSeries(this.label, this.points, {this.color});

  /// Its name, in the legend and the readout.
  final String label;

  /// Its points: an x and a y each.
  final List<(double x, double y)> points;

  /// Its light; the theme's series colours in turn when null.
  final Color? color;
}

/// One share of a [HologramDonutChart].
///
/// {@category Data display}
@immutable
class HologramChartSlice {
  /// A share named [label] of [value].
  const HologramChartSlice(this.label, this.value, {this.color});

  /// Its name.
  final String label;

  /// Its size; the chart draws it as a share of the total.
  final double value;

  /// Its light; the theme's series colours in turn when null.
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

/// A light swatch: a short line of a series' light, as the legend shows
/// it.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.dot = false});

  final Color color;

  /// A dot, for a series of points, in place of the line.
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

  /// One entry under another, in place of a flowing line.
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

/// The picked point's words on a small raised pane of light over the plot.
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
        radius: 8,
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
      : hologramCoreOf(color, night: theme.isNight);
  final day = !theme.isNight;
  // By day a bar is a mark to read on a lit page: a denser body, and a rim
  // that holds 3:1 against it.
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
// the densest light (by day, the vivid body).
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
  if (theme.isNight) {
    return light.copyWith(
      fill: light.fill * const [0.45, 0.95, 1.6, 2.4][i],
      edge: light.edge * edge,
      bloom: light.bloom * const [0.5, 0.8, 1.1, 1.5][i],
    );
  }
  // By day the steps deepen from a pale film to a deep body of the light,
  // so the least and the most stand apart from the page (3:1 and more).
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
        : hologramCoreOf(color, night: theme.isNight),
    fill: track.fill * 0.45,
    ink: track.ink * 0.45,
    edge: track.edge * 0.8,
  );
}

/// A heatmap's cell without a value: the track's rim, fainter, and no fill.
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
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final axis = _axisStyle(theme, look);
    final defaults = hologramSeriesColors(c);
    final inks = [
      for (var i = 0; i < series.length; i++)
        colors[i] ?? defaults[i % defaults.length],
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
    final line = _measure(context, '0', axis).height;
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
              2 * (line - _measure(context, '0', axis, scaled: false).height);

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
              fill: theme.isNight ? 0.16 : 0.6,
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
    final lineH = _measure(context, '0', axis).height;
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

  /// The labels along the foot, one for each value.
  final List<String> labels;

  /// The series; with more than one, a legend stands under the plot.
  final List<HologramChartSeries> series;

  /// What it shows, said first by a screen reader ("Hours by day").
  final String semanticLabel;

  /// Its height, the labels included.
  final double height;

  /// How its values are written, with their unit; the reader's numbers
  /// alone when null.
  final HologramChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do: [HologramChartInteraction.tapOnly] in a
  /// list that scrolls, [HologramChartInteraction.hoverOnly] on a card that
  /// opens.
  final HologramChartInteraction interaction;

  /// What the plot says with nothing to show; "No results" in the reader's
  /// language when null.
  final String? emptyLabel;

  /// Called when the picked point changes; null, none.
  final ValueChanged<HologramChartPoint?>? onActivePointChanged;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its style: `foregroundColor` (the scale's words) and `textStyle`.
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

/// A line chart: each series a line of light across the plot, a dot of
/// light at each point while they are spaced apart, the axis an emitter
/// line under them. A pointer, a finger or the arrow keys pick a reading:
/// its dot burns hot, a faint beam drops from it to the axis, and its
/// values show on a small raised pane.
///
/// ```dart
/// HologramLineChart(semanticLabel: 'Hours by week', labels: const ['W1', 'W2', 'W3'], series: const [HologramChartSeries('Hours', [31, 36, 28])])
/// ```
///
/// {@category Data display}
class HologramLineChart extends _SeriesChart {
  /// A line chart of [series] over [labels].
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

/// An area chart: a [HologramLineChart] with a plane of light under each
/// line, rising from the axis as every surface rises from its emitter and
/// crossed by the scan raster.
///
/// ```dart
/// HologramAreaChart(semanticLabel: 'Visits by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [HologramChartSeries('Visits', [40, 65, 52])])
/// ```
///
/// {@category Data display}
class HologramAreaChart extends _SeriesChart {
  /// An area chart of [series] over [labels].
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

/// A bar chart: each value a column of light projected up from the axis,
/// its four corners alike; a negative one hangs from the axis. A zero is a
/// 2 px stub on the axis, a missing value nothing. The picked bar lights as
/// a hovered control does and, picked by the keys, its emitter locks on
/// under it. [horizontal] lays the bars as rows, their names at the reading
/// start.
///
/// ```dart
/// HologramBarChart(semanticLabel: 'Hours by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [HologramChartSeries('Hours', [4, 6.5, 0])])
/// ```
///
/// {@category Data display}
class HologramBarChart extends _SeriesChart {
  /// A bar chart of [series] over [labels].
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

  /// Whether the bars lie as rows, the values running across from the
  /// reading start: for long names, or many of them.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  bool get _horizontal => horizontal;
}

/// A scatter chart: each point a dot of light in its series' colour, both
/// scales from the data. A pointer picks the nearest point; the arrow keys
/// walk them.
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

  /// The series; with more than one, a legend stands under the plot.
  final List<HologramScatterSeries> series;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// Its height, the labels included.
  final double height;

  /// How its y values are written, with their unit.
  final HologramChartValueFormat? valueFormat;

  /// How its x values are written; the reader's numbers when null.
  final String Function(double x)? formatX;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final HologramChartInteraction interaction;

  /// What the plot says with nothing to show.
  final String? emptyLabel;

  /// Called when the picked point changes; null, none.
  final ValueChanged<HologramChartPoint?>? onActivePointChanged;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its style: `foregroundColor` (the scale's words) and `textStyle`.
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

/// A sparkline: a small line of light with no scale, for a trend beside a
/// figure; its last point a dot. It says [semanticLabel], or nothing.
///
/// ```dart
/// const HologramSparkline(values: [3, 5, 4, 8, 7], semanticLabel: 'Up over five days')
/// ```
///
/// {@category Data display}
class HologramSparkline extends StatelessWidget {
  /// A sparkline of [values], [width] by [height].
  const HologramSparkline({
    super.key,
    required this.values,
    this.width = 80,
    this.height = 24,
    this.color,
    this.area = false,
    this.semanticLabel,
  });

  /// Its values, oldest first.
  final List<double> values;

  /// Its width.
  final double width;

  /// Its height at the reader's usual text size; larger text grows it, as
  /// it grows the words beside it.
  final double height;

  /// Its light; the theme's when null.
  final Color? color;

  /// Whether a plane of light fills under the line.
  final bool area;

  /// What a screen reader says for it; nothing when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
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
              fill: theme.isNight ? 0.16 : 0.6,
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

/// A donut chart: a ring of planes of light, one for each share in its
/// colour, parted by thin gaps, the total (or the picked share) in its
/// middle, the shares listed beside it (under it where the room is
/// narrow). The picked share lights as a hovered control does; picked by the
/// keys, its edge burns.
///
/// ```dart
/// HologramDonutChart(semanticLabel: 'Hours by project', slices: const [HologramChartSlice('Studio', 14), HologramChartSlice('Website', 9)])
/// ```
///
/// {@category Data display}
class HologramDonutChart extends StatelessWidget {
  /// A donut of [slices], [size] across.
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

  /// The shares.
  final List<HologramChartSlice> slices;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// The ring's width and height at the reader's usual text size; larger
  /// text grows it, as it grows the words in its middle.
  final double size;

  /// The ring's thickness.
  final double thickness;

  /// The words under the total in its middle ("Hours").
  final String? centerLabel;

  /// How its values are written, with their unit.
  final HologramChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final HologramChartInteraction interaction;

  /// What its middle says with nothing to show.
  final String? emptyLabel;

  /// Whether the shares are listed: beside the ring where the room holds
  /// them, under it where it does not.
  final bool legend;

  /// Called when the picked share changes; null, none.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its style: `foregroundColor` (its words) and `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // No wider than the room it is given.
    builder: (context, box) => _build(context, box.maxWidth),
  );

  Widget _build(BuildContext context, double room) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.donutChartStyle], const {});
    final axis = _axisStyle(theme, look);
    final defaults = hologramSeriesColors(c);
    final inks = [
      for (final (i, s) in slices.indexed)
        s.color ?? defaults[i % defaults.length],
    ];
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
                        fill: theme.isNight ? 0.05 : 0.3,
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
                      fill: theme.isNight
                          ? (lit ? 0.46 : 0.3)
                          : (lit ? 0.5 : 0.55),
                      body: theme.isNight
                          ? (lit ? 0.9 : 0.55)
                          : (lit ? 1 : 0.6),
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

/// A gauge: a reading on an arc. The track is a faint band of light, the
/// run up to [value] a lit band rising from the arc's start, the figure in
/// its middle. With [low] and [high] the run speaks in the tone of how good
/// the value is, as a meter's does. It mirrors right to left.
///
/// ```dart
/// HologramGauge(value: 72, max: 100, label: 'Focus', semanticLabel: 'Focus score')
/// ```
///
/// {@category Data display}
class HologramGauge extends StatelessWidget {
  /// A gauge at [value] between [min] and [max], [size] across.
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

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Below this the value is in the low band.
  final double? low;

  /// Above this the value is in the high band.
  final double? high;

  /// The best value: its band is the good one.
  final double? optimum;

  /// Its width at the reader's usual text size; larger text grows it, as it
  /// grows the words in its middle.
  final double size;

  /// The arc's thickness.
  final double thickness;

  /// The words under its figure ("Focus").
  final String? label;

  /// How its value is written, with its unit.
  final HologramChartValueFormat? valueFormat;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// Its value as said, in place of the written one.
  final String? semanticValue;

  /// Its style: `sideColor` (the run's light), `foregroundColor` (its
  /// words) and `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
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
                          fill: theme.isNight ? 0.08 : 0.5,
                          edge: theme.isNight ? 0.36 : 0.45,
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
                            fill: theme.isNight ? 0.3 : 0.3,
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

/// A heatmap: a grid of cells of the bars' light, each a step of one
/// colour by its value (an empty track, three steps, the full light), a
/// missing value no cell at all. Rows and columns carry their labels; the
/// picked cell lights as a hovered control does (the keys' pick locks its
/// emitter on) and its value is written under the grid, so colour is never
/// the only way to read it.
///
/// ```dart
/// HologramHeatmap(semanticLabel: 'Focus hours', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['9', '10', '11'], values: const [[1, 0, 4], [2, 6, null]])
/// ```
///
/// {@category Data display}
class HologramHeatmap extends StatelessWidget {
  /// A heatmap of [values], a row for each of [rowLabels].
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

  /// The values, row by row; null, no value.
  final List<List<double?>> values;

  /// The rows' names.
  final List<String> rowLabels;

  /// The columns' names.
  final List<String> columnLabels;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// The value drawn as the empty track; the least value when null.
  final double? min;

  /// The value drawn in the full light; the greatest when null.
  final double? max;

  /// A cell's side, its gap included; smaller when the room is narrower.
  final double cell;

  /// Its light; the theme's when null.
  final Color? color;

  /// How its values are written, with their unit.
  final HologramChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final HologramChartInteraction interaction;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its style: `foregroundColor` (its words) and `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final look = RawStyleOf([style, theme.heatmapStyle], const {});
    final axis = _axisStyle(theme, look);
    final ink = color ?? c.light;
    final line = _measure(context, '0', axis).height;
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

/// A stat tile: the figure a dashboard leads with, on a plane of light. Its
/// label above, the figure large, then how it moved: an arrow and the
/// change in the tone of good or bad news, what it is compared with, and a
/// sparkline of its [history].
///
/// ```dart
/// const HologramStat(label: 'Focus time', value: '31 h 20 m', change: '8%', trend: HologramStatTrend.up, comparison: 'vs last week')
/// ```
///
/// {@category Data display}
class HologramStat extends StatelessWidget {
  /// A tile reading [value] under [label].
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

  /// What the figure measures.
  final String label;

  /// The figure, as written.
  final String value;

  /// How far it moved ("8%"), with [trend].
  final String? change;

  /// Which way it moved; needed with [change].
  final HologramStatTrend? trend;

  /// Whether a rise is good news; false for costs and errors.
  final bool increaseIsPositive;

  /// What the change is against ("vs last week").
  final String? comparison;

  /// Small print under it.
  final String? footnote;

  /// Its past values, oldest first, drawn as a sparkline.
  final List<double>? history;

  /// The history in words, for a screen reader ("rising for five days").
  final String? historySummary;

  /// Called on a tap: the tile opens what it sums up. Null, not a target.
  final VoidCallback? onPressed;

  /// Its style: `sideColor` (its light), `foregroundColor` (the figure),
  /// `textStyle` (the figure) and `padding`.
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
          // The arrow says which way; the change stays whole in its own
          // direction, whatever the words round it.
          final moved = d.change == null ? null : '\u2068${d.change}\u2069';
          final arrow = switch (d.trend) {
            RawStatTrend.up => '↑',
            RawStatTrend.down => '↓',
            _ => '→',
          };
          return HologramSurface(
            kind: HologramSurfaceKind.plane,
            states: states,
            color: look.sideColor,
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
                    child: Text(
                      d.value,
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
                          Text(
                            '$arrow $moved',
                            style: t.labelSmall.copyWith(
                              color: tone == null
                                  ? c.inkMuted
                                  : c.toneLight(tone),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        if (d.comparison != null)
                          Text(d.comparison!, style: t.caption),
                      ],
                    ),
                  ],
                  if (d.history.length > 1) ...[
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, box) => HologramSparkline(
                        values: d.history,
                        width: box.maxWidth.isFinite ? box.maxWidth : 160,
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
