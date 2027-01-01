/// A chart of points.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/chart_look.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// A chart of points with two numbers each, such as weight and height.
///
/// A pointer, a finger or the arrow keys show one point. With several series,
/// their names are under the chart.
///
/// ```dart
/// CivicScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class CivicScatter extends StatelessWidget {
  /// A chart of [series].
  const CivicScatter({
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

  /// The series. Their points must be in the order of x.
  final List<RawChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value of x; a plain number when null.
  final String Function(double value)? formatX;

  /// Writes a value of y; a plain number when null.
  final String Function(double value)? formatY;

  /// How a value of y is written, instead of [formatY].
  final RawChartValueFormat? valueFormat;

  /// A sentence about the points, for a screen reader.
  final String? semanticSummary;

  /// The height, with the labels but without the names of the series.
  final double height;

  /// Called with the picked point, and with null when none is picked.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Which gestures pick a point. In a card that can be pressed, use
  /// [RawChartInteraction.dragOnly].
  final RawChartInteraction interaction;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final c = t;
    final type = context.civicText;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = type.bodySmall.copyWith(
      color: t.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final palette = [
      for (var i = 0; i < series.length; i++) CivicSeriesLook.of(t, i).color,
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatFigure(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatFigure(v);
    final line = _label(l.formatFigure(0), labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = CivicSpacing.s4;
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
        motion: t.motion.state,
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            CivicSpacing.s8,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + CivicSpacing.s8,
          inset + CivicSpacing.s12,
          inset + CivicSpacing.s12,
          inset + lineHeight + CivicSpacing.s16,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return CivicChartFocus(
            focused: d.states.contains(WidgetState.focused),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: d.size,
                  painter: _ScatterPainter(
                    details: d,
                    colors: c,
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
                const SizedBox(height: CivicSpacing.s12),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: CivicSpacing.s16,
                    runSpacing: CivicSpacing.s8,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: CivicSpacing.s8,
                          children: [
                            SizedBox.square(
                              dimension: 14,
                              child: CustomPaint(
                                painter: _DotPainter(
                                  colors: c,
                                  color: palette[i],
                                  shape: i,
                                  mirrored: direction == TextDirection.rtl,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                s.label,
                                style: type.body.copyWith(color: t.textPrimary),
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
      : math.max(1, ((tallest + CivicSpacing.s4) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + CivicSpacing.s8
        : plot.left - CivicSpacing.s8 - words.width;
    words.paint(canvas, Offset(x, y - words.height / 2));
  }
  for (final words in yWords) {
    words.dispose();
  }
  // The x words stand under the lowest y word's lower half.
  final drop = math.max(CivicSpacing.s8, tallest / 2);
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
  ], gap: CivicSpacing.s8);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(canvas, Offset(lefts[i], plot.bottom + drop));
    }
    xWords[i].dispose();
  }
}

// The grid, the rule, the axes' words, the marks and the picked one's ring.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
  });

  final RawChartDetails details;
  final CivicThemeData colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    final plot = d.plotArea;
    final grid = Paint()
      ..color = t.rule
      ..strokeWidth = 1;
    CivicPlacedMark mark(RawChartPointRef ref, double radius) =>
        CivicPlacedMark(
          d.positionOf(ref),
          radius,
          CivicSeriesLook.of(t, ref.series).mark,
          palette[ref.series],
        );
    final active = d.active;
    final marks = [
      for (final (i, s) in d.series.indexed)
        for (final (j, p) in s.points.indexed)
          if (p.y != null && RawChartPointRef(i, j) != active)
            mark(RawChartPointRef(i, j), 4),
      if (active != null) mark(active, 6),
    ];
    // Each stands clear of the grid, on a ground of any colour.
    canvas.save();
    clipOut(canvas, (Offset.zero & size).inflate(16), [
      for (final mark in marks) mark.room,
    ]);
    _paintAxes(
      canvas,
      d,
      labels,
      scaler,
      (from, to, across) => canvas.drawLine(from, to, grid),
    );
    canvas.drawLine(
      plot.bottomLeft,
      plot.bottomRight,
      Paint()
        ..color = t.textPrimary
        ..strokeWidth = 2,
    );
    canvas.restore();
    for (final (i, mark) in marks.indexed) {
      if (active != null && i == marks.length - 1) {
        canvas.drawCircle(
          mark.centre,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = t.textPrimary,
        );
      }
      mark.paint(canvas, marks.skip(i + 1));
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

// A legend's mark: the series' own.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final CivicThemeData colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => civicMark(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 - 2,
    CivicSeriesLook.of(colors, shape).mark,
    color,
  );

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

// Civic's readout card: the page's white, a small corner and a soft shadow,
// as its charts' readout.
ShapeDecoration _card(CivicThemeData t) => RawShapeDecoration(
  color: t.background,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(t.shapeScheme.corners.small),
  ),
  shadows: [
    BoxShadow(
      color: const Color(0x40000000),
      blurRadius: t.isDark ? 6 : 4,
      offset: const Offset(0, 2),
    ),
  ],
);

/// Places the box with the values near its point.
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

/// The box with the values of the picked point.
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
    final t = context.civicTheme;
    final words = context.civicText.bodySmall.copyWith(color: t.textPrimary);
    return DecoratedBox(
      decoration: _card(t),
      child: Padding(
        padding: const EdgeInsets.all(CivicSpacing.s12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CivicSpacing.s4,
          children: [
            Text(title, style: words.copyWith(fontWeight: FontWeight.w700)),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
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
                Flexible(child: Text('$name: $value', style: words)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
