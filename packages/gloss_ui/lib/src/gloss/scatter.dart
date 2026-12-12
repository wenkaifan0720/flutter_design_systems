/// Gloss's scatter: [GlossScatter], points as beads of gel.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chart_gels.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat;

/// Points on two number scales (weight by height, time by distance): each
/// a small bead of gel in its series' colour (jade, lagoon, amber, plum)
/// over engraved grid lines in a shallow well, each series also its own
/// shape (round, square, a tall capsule) so colour is never the only
/// channel. The x scale is rounded out so no bead sits on the edge; the y
/// scale fits the data (it need not reach zero). A legend names the series
/// when there are two or more.
///
/// A mouse picks the nearest point in both directions, a finger scrubs, a
/// tap holds; the picked bead swells, lit by the jade glow, and the
/// tooltip's smoke capsule reads it. The keyboard (one tab stop): Left and
/// Right step along x, Up and Down to the next series, Home and End, Escape
/// lets go; while it is on the chart the well is edged in the focus jade
/// and lit from its foot. A screen reader hears [semanticLabel] and the
/// data in a sentence, or the picked point; "Show data table" calls
/// [onShowTable].
///
/// Each series' points go in x order.
///
/// ```dart
/// GlossScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [RawChartSeries(label: 'Days', points: [RawChartPoint(6, 4200), RawChartPoint(7.5, 8100), RawChartPoint(8, 9600)])])
/// ```
class GlossScatter extends StatelessWidget {
  /// A scatter of [series].
  const GlossScatter({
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
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = type.caption.copyWith(
      color: c.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final palette = [
      for (var i = 0; i < series.length; i++)
        glossSeriesGels(c)[i % glossSeriesGels(c).length],
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatDecimal(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatDecimal(v);
    final line = _label('0', labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
    const inset = GlossSpacing.small;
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
          dampingRatio: 1,
          stiffness: theme.motion.panelSpring.stiffness,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textScaler: scaler,
              textDirection: direction,
            ) +
            GlossSpacing.small,
        padding: EdgeInsetsDirectional.fromSTEB(
          inset + GlossSpacing.small,
          inset + GlossSpacing.medium,
          inset + GlossSpacing.medium,
          inset + lineHeight + GlossSpacing.regular,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GlossSurface(
                  decoration: glossChartTray(theme, d.states),
                ),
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
                const SizedBox(height: GlossSpacing.medium),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: GlossSpacing.regular,
                    runSpacing: GlossSpacing.small,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: GlossSpacing.small,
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
                            Flexible(child: Text(s.label, style: type.caption)),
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
      : math.max(1, ((tallest + GlossSpacing.tight) / pitch).ceil());
  for (final (i, tick) in d.yTicks.indexed) {
    final y = tick.position.roundToDouble() + 0.5;
    rule(Offset(plot.left, y), Offset(plot.right, y), true);
    if (i % every != 0) continue;
    final words = yWords[i];
    final x = rtl
        ? plot.right + GlossSpacing.small
        : plot.left - GlossSpacing.small - words.width;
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
  ], gap: GlossSpacing.small);
  for (final (i, tick) in d.xTicks.indexed) {
    final x = tick.position.roundToDouble() + 0.5;
    rule(Offset(x, plot.top), Offset(x, plot.bottom), false);
    if (i % step == 0) {
      xWords[i].paint(
        canvas,
        Offset(lefts[i], plot.bottom + GlossSpacing.small),
      );
    }
    xWords[i].dispose();
  }
}

// The [shape]th series' bead about [at], [r] across its half: round,
// square, a tall capsule, in turn; and its corners (null: a capsule's).
(Rect, double?) _bead(Offset at, double r, int shape) => switch (shape % 3) {
  0 => (Rect.fromCircle(center: at, radius: r), null),
  1 => (Rect.fromCircle(center: at, radius: r * 0.9), r * 0.35),
  _ => (Rect.fromCenter(center: at, width: r * 1.3, height: r * 2.3), null),
};

void _paintBead(
  Canvas canvas,
  Offset at,
  double r,
  int shape,
  Color color,
  GlossColors c,
  TextDirection direction, {
  bool lit = false,
}) {
  final (rect, corner) = _bead(at, r, shape);
  paintGlossSurface(
    canvas,
    rect,
    glossGelOf(color, radius: corner),
    brightness: c.brightness,
    textDirection: direction,
  );
  if (lit) {
    paintGlossHalo(
      canvas,
      glossOutline(rect, corner),
      c.jadeGlow,
      brightness: c.brightness,
    );
  }
}

// The engraved grid, the axes' words and the beads.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
  });

  final RawChartDetails details;
  final GlossColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    // An engraved line: a dark cut, light on its lower (or far) lip.
    _paintAxes(canvas, d, labels, scaler, (from, to, across) {
      final step = across ? const Offset(0, 1) : const Offset(1, 0);
      canvas
        ..drawLine(
          from,
          to,
          Paint()
            ..color = c.hairline
            ..strokeWidth = 1,
        )
        ..drawLine(
          from + step,
          to + step,
          Paint()
            ..color = c.lip.withValues(alpha: c.lip.a * 0.6)
            ..strokeWidth = 1,
        );
    });
    for (final (i, s) in d.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == d.active) continue;
        _paintBead(
          canvas,
          d.positionOf(ref),
          5,
          i,
          palette[i],
          c,
          d.textDirection,
        );
      }
    }
    if (d.active case final a?) {
      // The picked bead swells, lit by the jade glow.
      _paintBead(
        canvas,
        d.positionOf(a),
        7.5,
        a.series,
        palette[a.series],
        c,
        d.textDirection,
        lit: true,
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

// A legend's mark: the series' bead.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final GlossColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => _paintBead(
    canvas,
    size.center(Offset.zero),
    size.shortestSide / 2 - 1.5,
    shape,
    color,
    colors,
    mirrored ? TextDirection.rtl : TextDirection.ltr,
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

/// The picked point in words, on the tooltip's smoke capsule.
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
    final theme = GlossTheme.of(context);
    final smoke = glossReadoutSmoke(theme);
    final text = theme.textTheme.caption.copyWith(
      color: smoke.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: GlossSurface(
          decoration: smoke,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossSpacing.medium,
              vertical: GlossSpacing.small - 2,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.copyWith(fontWeight: FontWeight.w600)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: GlossSpacing.small,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: CustomPaint(
                        painter: _DotPainter(
                          colors: theme.colors,
                          color: color,
                          shape: shape,
                          mirrored:
                              Directionality.of(context) == TextDirection.rtl,
                        ),
                      ),
                    ),
                    Flexible(child: Text('$name  $value', style: text)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
