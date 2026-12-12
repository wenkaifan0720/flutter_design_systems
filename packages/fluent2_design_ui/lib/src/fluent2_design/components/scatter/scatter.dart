/// Fluent 2's scatter: [Fluent2Scatter], points as markers in the data hues.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/key_focus.dart';
import '../../theme.dart';
import '../charts/charts.dart' show Fluent2ChartHue;

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance), as
/// Fluent's scatter chart draws them: each a marker in its series' data hue
/// (the brand for one series, else cornflower, pumpkin, magenta, forest,
/// lavender) ringed in the surface, each series also its own shape (a
/// circle, a square, a diamond) so colour is never the only channel, over
/// the recessive grid. The x scale is rounded out so no marker sits on the
/// edge; the y scale fits the data (it need not reach zero). A legend names
/// the series when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked marker grows and a card reads it. The keyboard
/// (one tab stop): Left and Right step along x, Up and Down to the next
/// series, Home and End, Escape lets go; its focus is Fluent's focus ring,
/// after a key only. A screen reader hears [semanticLabel] and the data in
/// a sentence, or the picked point; "Show data table" calls [onShowTable].
///
/// Each series' points go in x order.
///
/// ```dart
/// Fluent2Scatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class Fluent2Scatter extends StatelessWidget {
  /// A scatter of [series].
  const Fluent2Scatter({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.formatX,
    this.formatY,
    this.valueFormat,
    this.semanticSummary,
    this.height = 240,
    this.onActivePointChanged,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
  });

  /// The data: each series' points in order along x.
  final List<RawChartSeries> series;

  /// Its name, said first ("Steps by sleep").
  final String semanticLabel;

  /// How an x value is written on the axis and in the readout.
  final String Function(double value)? formatX;

  /// How a y value is written on the axis and in the readout.
  final String Function(double value)? formatY;

  /// How a value is written for a screen reader and the readout, in place
  /// of [formatY].
  final RawChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader.
  final String? semanticSummary;

  /// The plot's height, its axes' words included.
  final double height;

  /// Called with the point picked, or null when none is.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Which touches and clicks pick a point.
  final RawChartInteraction interaction;

  /// Shows the values as a table ("Show data table"); null: not offered.
  final VoidCallback? onShowTable;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = t.caption1.figuresIn(t).c(t.textSecondary);
    final palette = [
      for (var i = 0; i < series.length; i++)
        series.length == 1
            ? Fluent2ChartHue.brand.of(t)
            : Fluent2ChartHue
                  .categorical[i % Fluent2ChartHue.categorical.length]
                  .of(t),
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = 0.0;
    final chart = SizedBox(
      height: height,
      child: RawChart(
        series: series,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        picking: RawChartPicking.nearest,
        yIncludesZero: false,
        formatX: formatX,
        formatY: formatY,
        valueFormat: valueFormat,
        onActivePointChanged: onActivePointChanged,
        interaction: interaction,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            Fluent2Spacing.s,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + Fluent2Spacing.s,
          inset + Fluent2Spacing.m,
          inset + Fluent2Spacing.m,
          inset + lineHeight + Fluent2Spacing.l,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return Fluent2KeyRing(
            focused: d.states.contains(WidgetState.focused),
            radius: t.radiusMedium,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: d.size,
                  painter: _ScatterPainter(
                    details: d,
                    colors: t,
                    palette: palette,
                    labels: labels,
                    scaler: scaler,
                  ),
                ),
                if (a != null && at != null)
                  Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _ReadoutLayout(
                        at,
                        d.activeBy == PointerDeviceKind.touch ? 40 : 14,
                      ),
                      child: _Readout(
                        title: writtenX(d.series[a.series].points[a.index].x),
                        color: palette[a.series],
                        shape: a.series,
                        name: d.series[a.series].label,
                        value: writtenY(d.series[a.series].points[a.index].y!),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    return RawChartBounds(
      plotHeight: height,
      child: series.length < 2
          ? chart
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(child: chart),
                const SizedBox(height: Fluent2Spacing.m),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: Fluent2Spacing.l,
                    runSpacing: Fluent2Spacing.s,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: Fluent2Spacing.s,
                          children: [
                            SizedBox.square(
                              dimension: 14,
                              child: CustomPaint(
                                painter: _DotPainter(
                                  colors: t,
                                  color: palette[i],
                                  shape: i,
                                  mirrored: direction == TextDirection.rtl,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                s.label,
                                style: t.caption1.c(t.textSecondary),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawChartSeries>('series', series))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<String Function(double)>.has('formatX', formatX))
      ..add(ObjectFlagProperty<String Function(double)>.has('formatY', formatY))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawChartPointRef?>>.has(
          'onActivePointChanged',
          onActivePointChanged,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: 240.0))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

TextPainter _label(
  String text,
  TextStyle style,
  TextDirection direction, [
  TextScaler scaler = TextScaler.noScaling,
]) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: direction,
  textScaler: scaler,
  maxLines: 1,
)..layout();

// The axes' words: the y ticks' at the reading start, the x ticks' under
// the plot (thinned to those that fit). [rule] draws a tick's line.
void _paintAxes(
  Canvas canvas,
  RawChartDetails d,
  TextStyle labels,
  TextScaler scaler,
  void Function(Offset from, Offset to, bool across) rule,
) {
  final plot = d.plotArea;
  final rtl = d.textDirection == TextDirection.rtl;
  // The y ticks' words: every one, or every other, every third..., so no
  // two touch (at large text).
  final yWords = [
    for (final tick in d.yTicks)
      _label(tick.label, labels, d.textDirection, scaler),
  ];
  final pitch = d.yTicks.length < 2
      ? 0.0
      : (d.yTicks[1].position - d.yTicks[0].position).abs();
  final tallest = yWords.fold(0.0, (h, w) => math.max(h, w.height));
  final every = pitch <= 0
      ? 1
      : math.max(1, ((tallest + Fluent2Spacing.xs) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + Fluent2Spacing.s
        : plot.left - Fluent2Spacing.s - words.width;
    words.paint(canvas, Offset(x, y - words.height / 2));
  }
  for (final words in yWords) {
    words.dispose();
  }
  // The x words: every tick's, or every second's, every third's..., the least
  // even step at which no two touch.
  final xWords = [
    for (final tick in d.xTicks)
      _label(tick.label, labels, d.textDirection, scaler),
  ];
  final lefts = [
    for (final (i, tick) in d.xTicks.indexed)
      (tick.position - xWords[i].width / 2)
          .clamp(0.0, math.max(0.0, d.size.width - xWords[i].width))
          .toDouble(),
  ];
  final step = RawScaleTick.labelStep([
    for (final (i, left) in lefts.indexed) (left, left + xWords[i].width),
  ], gap: Fluent2Spacing.s);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(canvas, Offset(lefts[i], plot.bottom + Fluent2Spacing.s));
    }
    xWords[i].dispose();
  }
}

// The [shape]th series' marker about [at], [r] across its half: a circle,
// a square with 2 corners, a diamond, in turn.
Path _marker(Offset at, double r, int shape) {
  final path = Path();
  switch (shape % 3) {
    case 0:
      path.addOval(Rect.fromCircle(center: at, radius: r));
    case 1:
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: at, radius: r * 0.9),
          const Radius.circular(2),
        ),
      );
    default:
      final k = r * 1.25;
      path
        ..moveTo(at.dx, at.dy - k)
        ..lineTo(at.dx + k, at.dy)
        ..lineTo(at.dx, at.dy + k)
        ..lineTo(at.dx - k, at.dy)
        ..close();
  }
  return path;
}

// A marker of [color] ringed [ring] wide in [ground].
void _paintMarker(
  Canvas canvas,
  Offset at,
  double r,
  int shape,
  Color color,
  Color ground,
  double ring,
) {
  canvas
    ..drawPath(
      _marker(at, r, shape),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring * 2
        ..strokeJoin = StrokeJoin.round
        ..color = ground,
    )
    ..drawPath(_marker(at, r, shape), Paint()..color = color);
}

// The recessive grid, the axes' words and the markers.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
  });

  final RawChartDetails details;
  final Fluent2ThemeData colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    final grid = Paint()
      ..color = t.colors.neutralStroke2
      ..strokeWidth = 1;
    // Fluent's grid runs across only: the value lines.
    _paintAxes(canvas, d, labels, scaler, (from, to, across) {
      if (across) canvas.drawLine(from, to, grid);
    });
    for (final (i, s) in d.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == d.active) continue;
        _paintMarker(
          canvas,
          d.positionOf(ref),
          4,
          i,
          palette[i],
          t.surface,
          1.5,
        );
      }
    }
    if (d.active case final a?) {
      // The picked marker grows, ringed in the surface and then the
      // foreground.
      final at = d.positionOf(a);
      canvas.drawPath(
        _marker(at, 7, a.series),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = t.colors.neutralForeground1,
      );
      _paintMarker(canvas, at, 6, a.series, palette[a.series], t.surface, 1);
    }
  }

  @override
  bool shouldRepaint(_ScatterPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.palette, palette) ||
      old.labels != labels ||
      old.scaler != scaler;
}

// A legend's mark: the series' marker.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final Fluent2ThemeData colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    _marker(size.center(Offset.zero), size.shortestSide / 2 - 2, shape),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

/// Places the readout above the point it reads (below when there is no
/// room), clear of a finger, inside the chart.
class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.gap);

  final Offset anchor;
  final double gap;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (anchor.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    var y = anchor.dy - gap - child.height;
    if (y < 0) y = anchor.dy + gap;
    return Offset(
      x,
      y.clamp(0.0, math.max(0.0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.gap != gap;
}

/// The picked point in words, on Fluent's card.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.title,
    required this.color,
    required this.shape,
    required this.name,
    required this.value,
  });

  final String title;
  final Color color;
  final int shape;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: Container(
          padding: const EdgeInsets.all(Fluent2Spacing.s),
          decoration: BoxDecoration(
            color: t.colors.neutralBackground1,
            borderRadius: BorderRadius.circular(t.radiusMedium),
            border: Border.all(
              color: t.isDark
                  ? t.colors.neutralStroke2
                  : t.colors.transparentStroke,
            ),
            boxShadow: t.shadows.shadow8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Fluent2Spacing.xxs,
            children: [
              Text(title, style: t.caption1Strong.figuresIn(t)),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Fluent2Spacing.xs,
                children: [
                  SizedBox.square(
                    dimension: 12,
                    child: CustomPaint(
                      painter: _DotPainter(
                        colors: t,
                        color: color,
                        shape: shape,
                        mirrored: false,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Fluent2Spacing.xs,
                      children: [
                        Text(name, style: t.caption1.c(t.textSecondary)),
                        Text(value, style: t.caption1.figuresIn(t)),
                      ],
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
