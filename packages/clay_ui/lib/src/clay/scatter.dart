/// A chart of points by two values.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show ClayChartSeries, claySeriesColor;
import 'fonts.dart';
import 'shared/sprites.dart';
import 'shared/volume.dart';
import 'surface.dart';
import 'shared/focus_glow.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartPointRef, RawChartValueFormat;

/// A chart of points by two values, such as weight by height. Each series has
/// its own colour and shape, and with two or more their names are below the
/// chart. The y axis needn't begin at zero.
///
/// The pointer, a finger or the arrow keys pick a point and show its values.
///
/// ```dart
/// ClayScatter(semanticLabel: 'Steps by sleep', formatX: (h) => '$h h', series: const [ClayChartSeries(label: 'Days', points: [ClayChartPoint(6, 4200), ClayChartPoint(7.5, 8100), ClayChartPoint(8, 9600)])])
/// ```
class ClayScatter extends StatelessWidget {
  /// A chart of [series].
  const ClayScatter({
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

  /// The series, each with its points in the order of x.
  final List<ClayChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes an x value; null writes the number in the user's language.
  final String Function(double value)? formatX;

  /// Writes a y value; null writes the number in the user's language.
  final String Function(double value)? formatY;

  /// How a y value is written beside a picked point and for a screen reader, in
  /// place of [formatY].
  final RawChartValueFormat? valueFormat;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// The height, with the labels of the axes.
  final double height;

  /// Called with the picked point, or null when there is none.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// What a press does. On a card that can be pressed, use
  /// [RawChartInteraction.hoverOnly], so that the card gets the press.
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
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = theme.textTheme.caption.copyWith(
      color: c.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final palette = [
      for (var i = 0; i < series.length; i++) claySeriesColor(c, i),
    ];
    String writtenX(double v) => formatX?.call(v) ?? l.formatFigure(v);
    String writtenY(double v) =>
        valueFormat?.format(v, l) ?? formatY?.call(v) ?? l.formatFigure(v);
    final line = _label(l.formatFigure(0), labels, direction, scaler);
    final lineHeight = line.height;
    line.dispose();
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
            ClaySpacing.small,
        padding: EdgeInsetsDirectional.fromSTEB(
          ClaySpacing.small,
          ClaySpacing.medium,
          ClaySpacing.medium,
          lineHeight + ClaySpacing.regular,
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return Stack(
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
                  corner: theme.shapeScheme.corners.medium,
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
                const SizedBox(height: ClaySpacing.medium),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: ClaySpacing.regular,
                    runSpacing: ClaySpacing.small,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ClaySpacing.small,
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
                                style: theme.textTheme.secondary,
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
      ..add(IterableProperty<ClayChartSeries>('series', series))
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

// The [shape]th series' mark at [at], [r] across its half: a ball, a
// pillow, a diamond, in turn.
Path _mark(Offset at, double r, int shape) {
  final path = Path();
  switch (shape % 3) {
    case 0:
      path.addOval(Rect.fromCircle(center: at, radius: r));
    case 1:
      clayAddShape(path, Rect.fromCircle(center: at, radius: r * 0.9), r / 2);
    default:
      final k = r * 1.2;
      path
        ..moveTo(at.dx, at.dy - k)
        ..lineTo(at.dx + k, at.dy)
        ..lineTo(at.dx, at.dy + k)
        ..lineTo(at.dx - k, at.dy)
        ..close();
  }
  return path;
}

// The grid as soft grooves pressed across the plot, the axes' words, the
// points and the focus rim.
class _ScatterPainter extends CustomPainter {
  _ScatterPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.labels,
    required this.scaler,
    required this.corner,
  });

  final RawChartDetails details;
  final ClayColors colors;
  final List<Color> palette;
  final TextStyle labels;
  final TextScaler scaler;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final rtl = d.textDirection == TextDirection.rtl;
    final dark = c.shadeOf(c.clay).withValues(alpha: 0.16);
    final lit = c.light.withValues(
      alpha: c.brightness == Brightness.dark ? 0.08 : 0.7,
    );
    void groove(Offset from, Offset to, Offset step) => canvas
      ..drawLine(
        from,
        to,
        Paint()
          ..color = dark
          ..strokeWidth = 1,
      )
      ..drawLine(
        from + step,
        to + step,
        Paint()
          ..color = lit
          ..strokeWidth = 1,
      );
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
        : math.max(1, ((tallest + ClaySpacing.tight) / pitch).ceil());
    for (final (i, tick) in d.yTicks.indexed) {
      final y = tick.position.roundToDouble() + 0.5;
      groove(Offset(plot.left, y), Offset(plot.right, y), const Offset(0, 1));
      if (i % every != 0) continue;
      final words = yWords[i];
      final x = rtl
          ? plot.right + ClaySpacing.small
          : plot.left - ClaySpacing.small - words.width;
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
    ], gap: ClaySpacing.small);
    for (final (i, tick) in d.xTicks.indexed) {
      final x = tick.position.roundToDouble() + 0.5;
      groove(Offset(x, plot.top), Offset(x, plot.bottom), const Offset(1, 0));
      if (i % step == 0) {
        xWords[i].paint(
          canvas,
          Offset(lefts[i], plot.bottom + ClaySpacing.small),
        );
      }
      xWords[i].dispose();
    }
    // The ball the keys are on: the pick, or before their first arrow the
    // first ball. Clay's keyboard focus is that ball rising, its rim
    // catching the focus glow; nothing is drawn round the plot.
    final focused = d.states.contains(WidgetState.focused);
    final keys = d.active ?? (focused ? _firstBall(d) : null);
    for (final (i, s) in d.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y == null) continue;
        final ref = RawChartPointRef(i, j);
        if (ref == keys) continue;
        clayPaintVolume(
          canvas,
          _mark(d.positionOf(ref), 5, i),
          colors: c,
          color: palette[i],
          side: 10,
          mirrored: rtl,
        );
      }
    }
    if (keys case final a?) {
      // The picked ball rises: larger, its shadow deeper.
      final at = d.positionOf(a);
      if (focused) {
        clayPaintFocusGlow(
          canvas,
          Rect.fromCircle(center: at, radius: 8),
          8,
          null,
          c.focus,
          1,
          inside: false,
        );
      }
      clayPaintVolume(
        canvas,
        _mark(at, 8, a.series),
        colors: c,
        color: palette[a.series],
        side: 16,
        mirrored: rtl,
        depth: 1.6,
      );
    }
  }

  // The first ball drawn, where the keys start.
  static RawChartPointRef? _firstBall(RawChartDetails d) {
    for (final (i, s) in d.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y != null) return RawChartPointRef(i, j);
      }
    }
    return null;
  }

  @override
  bool shouldRepaint(_ScatterPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.palette, palette) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.corner != corner;
}

// A legend's mark: the series' shape in its clay.
class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.colors,
    required this.color,
    required this.shape,
    required this.mirrored,
  });

  final ClayColors colors;
  final Color color;
  final int shape;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => clayPaintVolume(
    canvas,
    _mark(size.center(Offset.zero), size.shortestSide / 2 - 1, shape),
    colors: colors,
    color: color,
    side: size.shortestSide,
    mirrored: mirrored,
  );

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.shape != shape ||
      old.mirrored != mirrored;
}

/// Places the value above the picked cell, or below when there is no room, and
/// away from the finger.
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

/// Shows the picked values above the chart. A screen reader gets them from the
/// chart itself.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.title,
    required this.color,
    required this.name,
    required this.value,
  });

  final String title;
  final Color color;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final text = theme.textTheme.caption.copyWith(
      color: c.onColor(c.inverse),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: ClaySurface(
          decoration: ClaySurfaceDecoration.raised(
            c,
            color: c.inverse,
            radius: theme.shapeScheme.corners.small + 3,
          ).copyWith(elevation: 0.8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.medium,
              vertical: ClaySpacing.small,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.copyWith(
                    fontWeight: FontWeight.w600,
                    fontVariations: clayWeight(FontWeight.w600),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ClaySpacing.small,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: ShapeDecoration(
                        shape: const CircleBorder(),
                        color: color,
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
