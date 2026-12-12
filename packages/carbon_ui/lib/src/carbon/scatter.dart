/// Carbon's scatter: [CarbonScatter], points on two scales, as Carbon Charts' scatter.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show CarbonChartSeries;
import 'parts/chart_inks.dart';
import 'parts/menu.dart' show CarbonPanel;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance), as
/// Carbon Charts draws its scatter: each a filled dot in its series' colour
/// from Carbon's categorical palette, on the hairline grid with the axis
/// lines in the strong border. The x scale is rounded out so no dot sits
/// on the edge; the y scale fits the data (it need not reach zero). A
/// legend names the series when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked dot grows with a ruler down to the x axis, the
/// other series fade, and Carbon's tooltip reads it. The keyboard (one tab
/// stop): Left and Right step along x, Up and Down to the next series, Home
/// and End, Escape lets go; Carbon's 2-pixel focus line stands round the
/// chart while the keys are on it. A screen reader hears [semanticLabel]
/// and the data in a sentence, or the picked point; "Show data table" calls
/// [onShowTable].
///
/// {@category Charts}
///
/// Each series' points go in x order.
///
/// ```dart
/// CarbonScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [CarbonChartSeries(label: 'Days', points: [CarbonChartPoint(6, 4200), CarbonChartPoint(7.5, 8100), CarbonChartPoint(8, 9600)])])
/// ```
class CarbonScatter extends StatelessWidget {
  /// A scatter of [series].
  const CarbonScatter({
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
  final List<CarbonChartSeries> series;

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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = type.helperText01.copyWith(
      color: c.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final palette = [
      for (var i = 0; i < series.length; i++) carbonSeriesColor(c, i),
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = CarbonSpacing.spacing02;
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
        motion: RawMotion.spring(
          dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
          stiffness: CarbonMotion.of(context).panelSpring.stiffness,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            CarbonSpacing.spacing03,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + CarbonSpacing.spacing03,
          inset + CarbonSpacing.spacing04,
          inset + CarbonSpacing.spacing04,
          inset + lineHeight + CarbonSpacing.spacing05,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return DecoratedBox(
            // Carbon's focus: a 2-pixel line in the focus colour, inside.
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: d.states.contains(WidgetState.focused)
                  ? Border.all(color: c.focus, width: 2)
                  : const Border(),
            ),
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
                const SizedBox(height: CarbonSpacing.spacing04),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: CarbonSpacing.spacing05,
                    runSpacing: CarbonSpacing.spacing03,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: CarbonSpacing.spacing03,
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
                                style: type.helperText01.copyWith(
                                  color: c.textPrimary,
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
      ..add(IterableProperty<CarbonChartSeries>('series', series))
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
      : math.max(1, ((tallest + CarbonSpacing.spacing02) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + CarbonSpacing.spacing03
        : plot.left - CarbonSpacing.spacing03 - words.width;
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
  ], gap: CarbonSpacing.spacing03);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(
        canvas,
        Offset(lefts[i], plot.bottom + CarbonSpacing.spacing03),
      );
    }
    xWords[i].dispose();
  }
}

// The grid, the axes, the dots; the picked one grown on its ruler, the
// other series faded.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
  });

  final RawChartDetails details;
  final CarbonColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final rtl = d.textDirection == TextDirection.rtl;
    final grid = Paint()
      ..color = c.borderSubtle01
      ..strokeWidth = 1;
    _paintAxes(
      canvas,
      d,
      labels,
      scaler,
      (from, to, across) => canvas.drawLine(from, to, grid),
    );
    final axis = Paint()
      ..color = c.borderStrong01
      ..strokeWidth = 1;
    final start = rtl ? plot.right : plot.left;
    canvas
      ..drawLine(plot.bottomLeft, plot.bottomRight, axis)
      ..drawLine(Offset(start, plot.top), Offset(start, plot.bottom), axis);
    final a = d.active;
    if (a != null) {
      // The ruler: a dashed hairline from the picked dot down to the x axis.
      final at = d.positionOf(a);
      for (var y = at.dy; y < plot.bottom; y += 4) {
        canvas.drawLine(
          Offset(at.dx, y),
          Offset(at.dx, math.min(y + 2, plot.bottom)),
          axis,
        );
      }
    }
    for (final (i, s) in d.series.indexed) {
      final faded = a != null && a.series != i;
      final dot = Paint()
        ..color = palette[i].withValues(alpha: faded ? 0.3 : 1);
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == a) continue;
        canvas.drawCircle(d.positionOf(ref), 4, dot);
      }
    }
    if (a != null) {
      final at = d.positionOf(a);
      canvas
        ..drawCircle(at, 6, Paint()..color = palette[a.series])
        ..drawCircle(
          at,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = c.layer01,
        );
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

// A legend's swatch: Carbon's square of the series' colour.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final CarbonColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.shortestSide - 2,
      height: size.shortestSide - 2,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

// Carbon's tooltip: the popover's panel.
Widget _tip(CarbonThemeData theme, Widget child) => IgnorePointer(
  child: CarbonPanel(
    style: RawStyleOf([theme.popoverStyle], const {}),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    child: child,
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

/// The picked point in Carbon's tooltip: the x value over the series'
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return _tip(
      theme,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.helperText01.copyWith(
              color: c.textSecondary,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(dimension: 10, child: ColoredBox(color: color)),
              const SizedBox(width: 6),
              Flexible(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CarbonSpacing.spacing03,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.helperText01.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      value,
                      style: theme.textTheme.headingCompact01.copyWith(
                        color: c.textPrimary,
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
