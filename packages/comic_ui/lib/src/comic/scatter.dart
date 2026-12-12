/// Comic's scatter: [ComicScatter], points as the line chart's marks.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'knobs.dart' show ComicSpace;
import 'press.dart' show ComicHighlight;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance), inked
/// as Comic's line chart marks its points: each a small mark in its series'
/// colour, a series' marks a square, a diamond or a dot in turn so colour is
/// never the only channel, a colour that reads better against the ink than
/// on the page rimmed in ink. Faint dashed guides cross the plot over a
/// 2-pixel ink baseline. The x scale is rounded out so no mark sits on the
/// edge; the y scale fits the data (it need not reach zero). A legend names
/// the series when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked mark pops off its print, flat in the primary colour
/// with a heavier outline, and a plate reads it. The keyboard (one tab
/// stop): Left and Right step along x, Up and Down to the next series, Home
/// and End, Escape lets go; with the keys on it the whole chart pops, as
/// Comic's focus does. A screen reader hears [semanticLabel] and the data in
/// a sentence, or the picked point; "Show data table" calls [onShowTable].
///
/// Each series' points go in x order.
///
/// ```dart
/// ComicScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class ComicScatter extends StatelessWidget {
  /// A scatter of [series].
  const ComicScatter({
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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = t.type.small.copyWith(color: c.textSecondary);
    final palette = [
      for (var i = 0; i < series.length; i++) c.series[i % c.series.length],
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = ComicSpace.tight;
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
        motion: // Comic cuts from panel to panel: the mark lands at once.
            RawMotion.none,
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            ComicSpace.close,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + ComicSpace.close,
          inset + ComicSpace.near,
          inset + ComicSpace.near,
          inset + lineHeight + ComicSpace.gap,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return ComicHighlight(
            states: {
              if (d.states.contains(WidgetState.focused)) WidgetState.focused,
            },
            shape: t.shapes.small,
            tint: false,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox.fromSize(
                  size: d.size,
                  child: CustomPaint(
                    painter: _ScatterPainter(
                      details: d,
                      colors: c,
                      palette: palette,
                      labels: labels,
                      scaler: scaler,
                      lift: 2 * t.depth,
                    ),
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
                const SizedBox(height: ComicSpace.near),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: ComicSpace.gap,
                    runSpacing: ComicSpace.close,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ComicSpace.close,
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
                                style: t.type.small.copyWith(
                                  color: c.textSecondary,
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
      : math.max(1, ((tallest + ComicSpace.tight) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + ComicSpace.close
        : plot.left - ComicSpace.close - words.width;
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
  ], gap: ComicSpace.close);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(canvas, Offset(lefts[i], plot.bottom + ComicSpace.close));
    }
    xWords[i].dispose();
  }
}

// A guide in dashes of 4 with gaps of 4.
void _dashed(Canvas canvas, Offset from, Offset to, Paint paint) {
  final length = (to - from).distance;
  if (length == 0) return;
  final step = (to - from) / length;
  for (var at = 0.0; at < length; at += 8) {
    canvas.drawLine(
      from + step * at,
      from + step * math.min(at + 4, length),
      paint,
    );
  }
}

// Whether [color] reads better against the ink than on the page or a panel
// (the yellow on cream): then its marks are rimmed in ink.
bool _faint(Color color, ComicColors c) =>
    math.max(
      RawPalette.contrastRatio(color, c.background),
      RawPalette.contrastRatio(color, c.card),
    ) <
    RawPalette.contrastRatio(color, c.text);

// The [shape]th series' mark about [at], [r] its half: a square, a diamond,
// a dot, in turn; [rim] an ink line round it.
void _paintMark(
  Canvas canvas,
  Offset at,
  double r,
  int shape,
  Color color, {
  Color? rim,
  double rimWidth = 1.25,
}) {
  final path = switch (shape % 3) {
    0 => Path()..addRect(Rect.fromCircle(center: at, radius: r)),
    1 =>
      Path()
        ..moveTo(at.dx, at.dy - r * 1.3)
        ..lineTo(at.dx + r * 1.3, at.dy)
        ..lineTo(at.dx, at.dy + r * 1.3)
        ..lineTo(at.dx - r * 1.3, at.dy)
        ..close(),
    _ => Path()..addOval(Rect.fromCircle(center: at, radius: r * 1.1)),
  };
  canvas.drawPath(path, Paint()..color = color);
  if (rim != null) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..color = rim,
    );
  }
}

// The guides, the baseline, the axes' words, the marks and the picked one
// off its print.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
    required this.lift,
  });

  final RawChartDetails details;
  final ComicColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final guide = Paint()
      ..color = c.divider
      ..strokeWidth = 1;
    _paintAxes(
      canvas,
      d,
      labels,
      scaler,
      (from, to, across) => _dashed(canvas, from, to, guide),
    );
    canvas.drawLine(
      plot.bottomLeft,
      plot.bottomRight,
      Paint()
        ..color = c.text
        ..strokeWidth = 2,
    );
    for (final (i, s) in d.series.indexed) {
      final rim = _faint(palette[i], c) ? c.text : null;
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == d.active) continue;
        _paintMark(canvas, d.positionOf(ref), 3.5, i, palette[i], rim: rim);
      }
    }
    if (d.active case final a?) {
      final at = d.positionOf(a);
      final rtl = d.textDirection == TextDirection.rtl;
      _paintMark(
        canvas,
        at + Offset(rtl ? -lift : lift, lift),
        6,
        a.series,
        c.nightLine,
      );
      _paintMark(
        canvas,
        at + Offset(rtl ? lift : -lift, -lift),
        6,
        a.series,
        c.primary,
        rim: c.outline,
        rimWidth: 2,
      );
    }
  }

  @override
  bool shouldRepaint(_ScatterPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.palette, palette) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.lift != lift;
}

// A legend's mark: the series' own.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final ComicColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => _paintMark(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 - 2,
    shape,
    color,
    rim: _faint(color, colors) ? colors.text : null,
  );

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

// Comic's plate: the panel's card in an ink line.
ShapeDecoration _plate(ComicThemeData t) => ShapeDecoration(
  color: t.colors.card,
  shape: t.shapes.medium.copyWith(
    side: BorderSide(color: t.colors.nightLine, width: t.borderWidth(2)),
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

/// The picked point in words, on Comic's plate: the x value in bold, then
/// the series' mark, its name and the y value.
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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final words = t.type.small.copyWith(color: c.text);
    return DecoratedBox(
      decoration: _plate(t),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: words.copyWith(fontWeight: FontWeight.w700)),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ComicSpace.tight,
              children: [
                SizedBox.square(
                  dimension: 12,
                  child: CustomPaint(
                    painter: _DotPainter(
                      colors: c,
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
