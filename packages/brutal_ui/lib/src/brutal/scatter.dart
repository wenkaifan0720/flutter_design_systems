/// Brutal's scatter: [BrutalScatter], points on two scales as ruled square blocks.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/chart_marks.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance), drawn
/// as Brutal draws a line chart's markers: each a square block in its
/// series' colour (blue, pink, violet, the lead block's), ruled in the text
/// colour, over a dashed muted grid with heavy text-colour axes at the
/// theme's rule width. The x scale is rounded out so no block sits on the
/// edge; the y scale fits the data (it need not reach zero). A legend names
/// the series when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked block turns to the signal and lifts on its hard
/// shadow over a dashed guide down to the x axis, and a ruled block reads
/// it. The keyboard (one tab stop): Left and Right step along x, Up and
/// Down to the next series, Home and End, Escape lets go; Brutal's focus
/// mark stands on the chart while the keys are on it. A screen reader
/// hears [semanticLabel] and the data in a sentence, or the picked point;
/// "Show data table" calls [onShowTable].
///
/// {@category Charts}
///
/// Each series' points go in x order.
///
/// ```dart
/// BrutalScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class BrutalScatter extends StatelessWidget {
  /// A scatter of [series].
  const BrutalScatter({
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
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = type.caption.copyWith(
      color: c.textMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final palette = [
      for (var i = 0; i < series.length; i++) brutalSeriesColor(c, i),
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = BrutalSpacing.tight;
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
        motion: theme.motion.move,
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            BrutalSpacing.small,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + BrutalSpacing.small,
          inset + BrutalSpacing.medium,
          inset + BrutalSpacing.medium,
          inset + lineHeight + BrutalSpacing.regular,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return CustomPaint(
            // Brutal's focus mark: the theme's bar along the lower edge, or its
            // outline, while the keys are on the chart.
            foregroundPainter: d.states.contains(WidgetState.focused)
                ? BrutalChartFocusPainter(theme.focusStyle, theme.focusColor)
                : null,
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
                    theme: theme,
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
                const SizedBox(height: BrutalSpacing.medium),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: BrutalSpacing.regular,
                    runSpacing: BrutalSpacing.small,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: BrutalSpacing.small,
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
                                style: type.secondary.copyWith(
                                  color: c.foreground,
                                ),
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
      : math.max(1, ((tallest + BrutalSpacing.tight) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + BrutalSpacing.small
        : plot.left - BrutalSpacing.small - words.width;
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
  ], gap: BrutalSpacing.small);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(
        canvas,
        Offset(lefts[i], plot.bottom + BrutalSpacing.small),
      );
    }
    xWords[i].dispose();
  }
}

// The grid, the axes, the blocks; the picked one in the signal, lifted on
// its shadow over a guide down to the x axis.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
    required this.theme,
  });

  final RawChartDetails details;
  final BrutalColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;
  final BrutalThemeData theme;

  void _dashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    final length = (to - from).distance;
    if (length == 0) return;
    final along = (to - from) / length;
    for (var at = 0.0; at < length; at += 8) {
      canvas.drawLine(
        from + along * at,
        from + along * math.min(at + 4, length),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final rtl = d.textDirection == TextDirection.rtl;
    final rule = theme.borderWidth;
    final grid = Paint()
      ..color = c.textMuted.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    _paintAxes(
      canvas,
      d,
      labels,
      scaler,
      (from, to, across) => _dashed(canvas, from, to, grid),
    );
    final a = d.active;
    if (a != null) {
      final at = d.positionOf(a);
      _dashed(
        canvas,
        at,
        Offset(at.dx, plot.bottom),
        Paint()
          ..color = c.foreground
          ..strokeWidth = 2,
      );
    }
    if (rule > 0) {
      final axis = Paint()
        ..color = theme.ruleColor
        ..strokeWidth = rule;
      final start = rtl ? plot.right : plot.left;
      canvas
        ..drawLine(plot.bottomLeft, plot.bottomRight, axis)
        ..drawLine(Offset(start, plot.top), Offset(start, plot.bottom), axis);
    }
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.min(2, math.max(1, rule))
      ..color = theme.ruleColor;
    for (final (i, s) in d.series.indexed) {
      final fill = Paint()..color = palette[i];
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == a) continue;
        final box = Rect.fromCenter(
          center: d.positionOf(ref),
          width: 10,
          height: 10,
        );
        canvas
          ..drawRect(box, fill)
          ..drawRect(box.deflate(edge.strokeWidth / 2), edge);
      }
    }
    if (a != null) {
      final box = Rect.fromCenter(
        center: d.positionOf(a),
        width: 16,
        height: 16,
      );
      paintBrutalShadow(canvas, Path()..addRect(box), theme, d.textDirection);
      canvas
        ..drawRect(box, Paint()..color = c.signal)
        ..drawRect(box.deflate(edge.strokeWidth / 2), edge);
    }
  }

  @override
  bool shouldRepaint(_ScatterPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.palette, palette) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.theme != theme;
}

// A legend's swatch: a ruled square block of the series' colour.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final BrutalColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.shortestSide,
      height: size.shortestSide,
    );
    canvas
      ..drawRect(box, Paint()..color = color)
      ..drawRect(
        box.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = colors.foreground,
      );
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

// Brutal's readout: a block on the surface, ruled, on its hard shadow.
Widget _block(BrutalThemeData theme, Widget child) => IgnorePointer(
  child: BrutalSurface(
    decoration: BrutalSurfaceDecoration(
      fill: theme.colors.surface,
      border: theme.ruleColor,
      foreground: theme.colors.foreground,
      shadow: theme.shadow.color ?? theme.colors.foreground,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BrutalSpacing.medium,
        vertical: BrutalSpacing.small,
      ),
      child: child,
    ),
  ),
);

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

/// The picked point in a ruled block: the x value over the series'
/// swatch, its name and the y value.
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
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    return _block(
      theme,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: type.caption.copyWith(
              color: c.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size.square(12),
                painter: _DotPainter(
                  colors: c,
                  color: color,
                  shape: shape,
                  mirrored: false,
                ),
              ),
              const SizedBox(width: BrutalSpacing.small),
              Flexible(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: BrutalSpacing.small,
                  children: [
                    Text(
                      name,
                      style: type.secondary.copyWith(color: c.foreground),
                    ),
                    Text(
                      value,
                      style: type.label.copyWith(
                        color: c.foreground,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
