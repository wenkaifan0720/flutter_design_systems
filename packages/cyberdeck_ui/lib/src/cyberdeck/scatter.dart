/// Cyberdeck's scatter: [CyberdeckScatter], points as the line chart's nodes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart' show paintCyberdeckDiamond;
import 'hud_marks.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance) on a
/// HUD panel: each a node in its series' ink, as the line chart marks its
/// points, each series also its own shape (a square, a diamond, a hollow
/// square) so colour is never the only channel, over the HUD's dashed rules
/// with solid axes and the plot's corners bracketed. The x scale is rounded
/// out so no node sits on the edge; the y scale fits the data (it need not
/// reach zero). A legend names the series when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked node lights in the focus colour, bracketed, and a block of it
/// reads the point. The keyboard (one tab stop): Left and Right step along
/// x, Up and Down to the next series, Home and End, Escape lets go; the
/// deck's focus brackets close round the node the keys are on (the first,
/// before an arrow). A screen reader hears [semanticLabel] and the data in
/// a sentence, or the picked point; "Show data table" calls [onShowTable].
///
/// Each series' points go in x order.
///
/// ```dart
/// CyberdeckScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class CyberdeckScatter extends StatelessWidget {
  /// A scatter of [series].
  const CyberdeckScatter({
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = cyberdeckChartLabels(theme);
    final palette = [
      for (var i = 0; i < series.length; i++)
        cyberdeckSeriesInks(c)[i % cyberdeckSeriesInks(c).length],
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = CyberdeckSpacing.small;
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
        // The deck's short, linear travel.
        motion: theme.motion.travel,
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            CyberdeckSpacing.small,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + CyberdeckSpacing.small,
          inset + CyberdeckSpacing.medium,
          inset + CyberdeckSpacing.medium,
          inset + lineHeight + CyberdeckSpacing.regular,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(decoration: cyberdeckChartPanel(theme)),
              ),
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
                const SizedBox(height: CyberdeckSpacing.medium),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: CyberdeckSpacing.regular,
                    runSpacing: CyberdeckSpacing.small,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: CyberdeckSpacing.small,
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
                                cyberdeckLettered(
                                  theme,
                                  s.label,
                                  Localizations.maybeLocaleOf(context),
                                ),
                                style: theme.textTheme.label.copyWith(
                                  color: c.textMuted,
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
      : math.max(1, ((tallest + CyberdeckSpacing.tight) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + CyberdeckSpacing.small
        : plot.left - CyberdeckSpacing.small - words.width;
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
  ], gap: CyberdeckSpacing.small);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(
        canvas,
        Offset(lefts[i], plot.bottom + CyberdeckSpacing.small),
      );
    }
    xWords[i].dispose();
  }
}

// The [shape]th series' node about [at], [r] across its half: a square, a
// diamond, a hollow square, in turn.
void _paintNode(
  Canvas canvas,
  Offset at,
  double r,
  int shape,
  Color color,
  Color ground,
) {
  final fill = Paint()..color = color;
  switch (shape % 3) {
    case 0:
      canvas.drawRect(Rect.fromCircle(center: at, radius: r * 0.85), fill);
    case 1:
      paintCyberdeckDiamond(canvas, at, r * 1.15, fill);
    default:
      final box = Rect.fromCircle(center: at, radius: r * 0.85);
      canvas
        ..drawRect(box, Paint()..color = ground)
        ..drawRect(
          box.deflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = color,
        );
  }
}

// The dashed rules, the solid axes, the plot's bracketed corners, the
// axes' words and the nodes.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
  });

  final RawChartDetails details;
  final CyberdeckColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final rtl = d.textDirection == TextDirection.rtl;
    final rule = Paint()
      ..color = c.rule
      ..strokeWidth = 1;
    final axis = Paint()
      ..color = c.edge
      ..strokeWidth = 1.5;
    _paintAxes(
      canvas,
      d,
      labels,
      scaler,
      (from, to, across) => paintCyberdeckDashed(canvas, from, to, rule),
    );
    // The axes solid at the foot and the reading start; the far corners
    // bracketed, as the deck frames a readout.
    final axisX = rtl ? plot.right : plot.left;
    final farX = rtl ? plot.left : plot.right;
    final inward = rtl ? 8.0 : -8.0;
    canvas
      ..drawLine(plot.bottomLeft, plot.bottomRight, axis)
      ..drawLine(Offset(axisX, plot.top), Offset(axisX, plot.bottom), axis)
      ..drawLine(Offset(farX, plot.top), Offset(farX + inward, plot.top), axis)
      ..drawLine(Offset(farX, plot.top), Offset(farX, plot.top + 8), axis)
      ..drawLine(
        Offset(axisX, plot.top),
        Offset(axisX - inward, plot.top),
        axis,
      )
      ..drawLine(
        Offset(farX, plot.bottom),
        Offset(farX, plot.bottom - 8),
        axis,
      );
    for (final (i, s) in d.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == d.active) continue;
        _paintNode(canvas, d.positionOf(ref), 4, i, palette[i], c.surface);
      }
    }
    if (d.active case final a?) {
      _paintNode(canvas, d.positionOf(a), 6, a.series, c.focus, c.surface);
    }
    // The node bracketed: the picked one, else (before an arrow) the first
    // while the keys hold the focus.
    final at =
        d.active ??
        (d.states.contains(WidgetState.focused) && d.series.isNotEmpty
            ? const RawChartPointRef(0, 0)
            : null);
    if (at != null &&
        at.index < d.series[at.series].points.length &&
        d.series[at.series].points[at.index].y != null) {
      paintCyberdeckBrackets(
        canvas,
        Rect.fromCircle(center: d.positionOf(at), radius: 10),
        c.focusMark,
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

// A legend's mark: the series' node.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final CyberdeckColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => _paintNode(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 - 1,
    shape,
    color,
    colors.surface,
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

/// The picked point in words, on a block of the focus colour.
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
  Widget build(BuildContext context) =>
      CyberdeckReadoutBlock(lines: [title, '$name  $value']);
}
