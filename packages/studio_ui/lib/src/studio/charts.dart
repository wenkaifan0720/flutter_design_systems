/// Charts on a display: [StudioLineChart], [StudioAreaChart],
/// [StudioBarChart], [StudioPieChart] and [StudioSparkline]. A screen reader
/// reads their values.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'display.dart' show StudioDisclosure;
import 'parts/fonts.dart';
import 'parts/label_stride.dart';
import 'surface.dart';
import 'theme.dart';

/// A series of values in a chart, with a name.
///
/// ```dart
/// StudioSeries('Plays', [120, 180, 150])
/// ```
@immutable
class StudioSeries {
  /// The series [values], called [label].
  const StudioSeries(this.label, this.values, {this.color});

  /// The name in the legend.
  final String label;

  /// A value for each step.
  final List<double> values;

  /// The colour; null uses the theme's, by the place in the list.
  final Color? color;
}

Color _lightOf(StudioColors c, int i, Color? own) =>
    own ??
    RawPalette.seriesColor(
      [c.readoutLit, c.onReadout, c.readoutDim, c.onReadoutMuted],
      i,
      on: [c.readout],
      ratio: 3,
    );

// The room kept between two labels side by side: a word's space.
const double _labelGap = StudioSpacing.small;

// A figure in the reader's digits: whole, or to one place.
String _figure(RawWidgetsLocalizations words, double v) =>
    v == v.roundToDouble()
    ? words.formatDecimal(v.toInt())
    : words.formatDecimal(v, fractionDigits: 1);

// The glass's room round what is drawn on it: least beside the scale, at the
// reading start.
const _glassPadding = EdgeInsetsDirectional.fromSTEB(
  StudioSpacing.small,
  StudioSpacing.medium,
  StudioSpacing.medium,
  StudioSpacing.small,
);

/// Draws the light of the keyboard focus round what [paint] draws, outside of
/// it only.
void _paintEdgeLight(Color light, void Function(Paint) paint) {
  paint(
    Paint()
      ..color = light
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 2),
  );
  paint(
    Paint()
      ..color = light.withValues(alpha: 0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5),
  );
}

// A chart's frame: the scope window, and the legend under it. [chart] is
// ui_core's chart, given [glass] to frame its drawing: the window. The keys'
// focus is the mark they are on, its own edge glowing in the focus light,
// never the window.
class _Scope extends StatelessWidget {
  const _Scope({
    required this.layered,
    required this.legend,
    required this.height,
    required this.chart,
  });

  // The chart's style, for its scope's relief and corners.
  final RawStyleOf layered;
  final List<(String, Color)> legend;
  final double height;
  final Widget Function(Widget Function(Widget drawing) glass) chart;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    Widget glass(Widget drawing) => StudioSurface(
      decoration: layered.reliefOn(
        c.readoutDecoration.copyWith(radius: theme.radiusDisplay),
      ),
      child: Padding(
        padding: _glassPadding,
        child: RepaintBoundary(child: drawing),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SizedBox(height: height, child: chart(glass)),
        ),
        if (legend.length > 1) ...[
          const SizedBox(height: StudioSpacing.small),
          ExcludeSemantics(
            child: Wrap(
              spacing: StudioSpacing.regular,
              runSpacing: StudioSpacing.tight,
              children: [
                for (final (label, light) in legend)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StudioLamp(on: true, color: light, size: 8),
                      const SizedBox(width: StudioSpacing.small),
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.caption.copyWith(
                            color: c.legend,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.colors,
    required this.text,
    required this.labels,
    required this.series,
    required this.direction,
    this.at,
  }) : super(repaint: PaintingBinding.instance.systemFonts);

  /// The step the keyboard focus is on; the first until an arrow key is
  /// pressed. Set it before painting.
  int? focusAt;

  /// The colour of the light of the keyboard focus.
  Color? focus;

  /// The step that is lit: the picked one, or the one with the focus.
  int? get lit => at ?? focusAt;

  /// Draws the light of the keyboard focus round [mark].
  void paintFocus(Canvas canvas, Path mark) {
    final light = focus;
    if (light == null) return;
    _paintEdgeLight(light, (p) => canvas.drawPath(mark, p));
  }

  final StudioColors colors;
  final TextStyle text;
  final List<String> labels;
  final List<StudioSeries> series;
  final TextDirection direction;

  /// The picked step. Its label is lit and its values stand above their marks.
  final int? at;

  /// Whether the steps stand inside the ends of the plot, as bars do, or on
  /// them, as the points of a line.
  bool get between;

  // Lit figures glow on a dark glass only: in light mode the glass is light.
  bool get _glows => colors.brightness == Brightness.dark;

  /// The space for the scale and the labels round the plot.
  EdgeInsets insets() {
    const room = Size(100000, 100000);
    final r = plot(room, between: between);
    return EdgeInsets.fromLTRB(
      r.left,
      r.top,
      room.width - r.right,
      room.height - r.bottom,
    );
  }

  /// Draws the values of the picked step above their marks at [x] and [y].
  void paintReading(
    Canvas canvas,
    Size size,
    double Function(int series) x,
    double Function(int series) y, {
    bool beside = false,
  }) {
    final i = at;
    if (i == null) return;
    for (final (si, s) in series.indexed) {
      if (i >= s.values.length) continue;
      final p = _words(_figure(words, s.values[i]), color: colors.onReadout);
      // Over its mark; [beside] a rule, past it (before it at the far end).
      var left = x(si) - p.width / 2;
      if (beside) {
        final past = x(si) + StudioSpacing.tight;
        left = past + p.width <= size.width
            ? past
            : x(si) - StudioSpacing.tight - p.width;
      }
      left = left.clamp(0.0, math.max(0.0, size.width - p.width)).toDouble();
      final top = math.max(0.0, y(si) - p.height - StudioSpacing.tight);
      p.paint(canvas, Offset(left, top));
      p.dispose();
    }
  }

  /// The texts and digits in the user's language, set before painting.
  late final RawWidgetsLocalizations words;

  /// Whether the scale begins at 0, as for bars and areas. For a line it begins
  /// near the least value.
  bool get fromZero => true;

  /// The scale, in round steps, as 0, 1, 2, 3.
  late final RawLinearScale _scale = () {
    final all = [for (final s in series) ...s.values];
    final most = all.fold<double>(0, math.max);
    final least = all.isEmpty ? 0.0 : all.reduce(math.min);
    final low = fromZero ? 0.0 : least;
    return RawLinearScale.nice(
      // An empty or all-zero chart still climbs to 1.
      min: low,
      max: most > low ? most : low + 1,
      start: 0,
      end: 1,
      includeZero: fromZero,
    );
  }();

  /// The largest value of the scale.
  late final double top = _scale.max;

  /// The least value of the scale.
  late final double bottom = _scale.min;

  /// The steps of the scale, with their numbers in the user's digits.
  late final List<RawScaleTick> _ticks = _scale.ticks(words);

  // These resolved family names may come from different packages. Inherit
  // the rest of the caption style from the enclosing span.
  late final _families = TextStyle(
    fontFamily: text.fontFamily,
    fontFamilyFallback: [
      ...?text.fontFamilyFallback,
      studioRegisteredFamily('NotoSansArabic'),
    ],
  );

  TextPainter _words(String s, {Color? color}) => TextPainter(
    text: TextSpan(
      style: text.copyWith(color: color),
      children: [TextSpan(text: s, style: _families)],
    ),
    textDirection: direction,
    locale: text.locale,
    maxLines: 1,
  )..layout();

  /// The space of the plot, without the scale and the labels. For a line, half
  /// the width of a label is left free at both ends.
  Rect plot(Size size, {bool between = true}) {
    var gutter = 0.0;
    var labelHeight = 0.0;
    for (final tick in _ticks) {
      final p = _words(tick.label);
      gutter = math.max(gutter, p.width);
      labelHeight = math.max(labelHeight, p.height);
      p.dispose();
    }
    var half = 0.0;
    var dayHeight = labels.isEmpty ? labelHeight : 0.0;
    for (final label in labels) {
      final day = _words(label);
      dayHeight = math.max(dayHeight, day.height);
      if (!between) half = math.max(half, day.width / 2);
      day.dispose();
    }
    // The steps' labels stand clear under the base figure ("0"), which is
    // centred on the base line.
    final under = labelHeight / 2 + StudioSpacing.tight + dayHeight;
    final start = math.min(size.width, gutter + StudioSpacing.small);
    half = math.min(half, math.max(0.0, (size.width - start) / 2 - 1));
    final plotTop = math.min(size.height, labelHeight / 2);
    final foot = math.max(plotTop, size.height - under);
    return direction == TextDirection.rtl
        ? Rect.fromLTRB(half, plotTop, size.width - start - half, foot)
        : Rect.fromLTRB(start + half, plotTop, size.width - half, foot);
  }

  void paintGrid(Canvas canvas, Size size, Rect r, {required bool between}) {
    final c = colors;
    final line = Paint()
      ..color = c.onReadout.withValues(alpha: 0.10)
      ..strokeWidth = 1;
    final dash = Paint()
      ..color = c.onReadout.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    // The scale's figures, every one that keeps clear of the next, or
    // every other, every third...: evenly, from 0 up.
    final figures = [
      for (final tick in _ticks) _words(tick.label, color: c.onReadoutMuted),
    ];
    double yAt(int i) => r.bottom - r.height * _ticks[i].position;
    // Each stands against the plot, at its reading start.
    double besidePlot(TextPainter p) => direction == TextDirection.rtl
        ? r.right + StudioSpacing.small
        : r.left - StudioSpacing.small - p.width;
    for (var i = 0; i < _ticks.length; i++) {
      canvas.drawLine(Offset(r.left, yAt(i)), Offset(r.right, yAt(i)), line);
    }
    final rows = studioLabelStride(figures.length, (every) {
      var floor = size.height;
      for (var i = 0; i < figures.length; i += every) {
        final p = figures[i];
        final above = yAt(i) - p.height / 2;
        if (besidePlot(p) < 0 ||
            besidePlot(p) + p.width > size.width ||
            above < 0 ||
            above + p.height > floor) {
          return false;
        }
        floor = above - StudioSpacing.tight;
      }
      return true;
    });
    if (rows != null) {
      for (var i = 0; i < figures.length; i += rows) {
        final p = figures[i];
        p.paint(canvas, Offset(besidePlot(p), yAt(i) - p.height / 2));
      }
    }
    for (final p in figures) {
      p.dispose();
    }
    // The steps' labels: every one, or every other, every third...,
    // evenly, so no two kept stand closer than a word's space.
    final n = labels.length;
    final names = [
      for (final (i, l) in labels.indexed)
        _words(l, color: i == lit ? c.onReadout : c.onReadoutMuted),
    ];
    double leftOf(int i) => (xOf(r, i, between: between) - names[i].width / 2)
        .clamp(0.0, math.max(0.0, size.width - names[i].width))
        .toDouble();
    for (var i = 0; i < n; i++) {
      final x = xOf(r, i, between: between);
      canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), dash);
    }
    final steps = studioLabelStride(n, (every) {
      final kept = [for (var i = 0; i < n; i += every) i]
        ..sort((a, b) => leftOf(a).compareTo(leftOf(b)));
      var end = double.negativeInfinity;
      for (final i in kept) {
        if (names[i].height > size.height - r.bottom ||
            names[i].width > size.width ||
            leftOf(i) < end) {
          return false;
        }
        end = leftOf(i) + names[i].width + _labelGap;
      }
      return true;
    });
    if (steps != null) {
      for (var i = 0; i < n; i += steps) {
        names[i].paint(
          canvas,
          Offset(leftOf(i), size.height - names[i].height),
        );
      }
    }
    for (final p in names) {
      p.dispose();
    }
  }

  double xOf(Rect r, int i, {required bool between}) {
    final n = labels.length;
    final rtl = direction == TextDirection.rtl;
    final f = between
        ? (i + 0.5) / n
        : n == 1
        ? 0.5
        : i / (n - 1);
    return rtl ? r.right - r.width * f : r.left + r.width * f;
  }

  double yOf(Rect r, double v) =>
      r.bottom - r.height * ((v - bottom) / (top - bottom)).clamp(0, 1);

  // The picked step's peak lamp: the indicator where it shows on the glass
  // (a dark glass), else the readout's own ink.
  Color get _peak => _glows ? colors.indicator : colors.onReadout;

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.colors != colors ||
      old.text != text ||
      !listEquals(old.labels, labels) ||
      old.series != series ||
      old.direction != direction ||
      old.words != words ||
      old.at != at ||
      old.focusAt != focusAt ||
      old.focus != focus;
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.colors,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    super.at,
    required this.area,
  });

  final bool area;

  @override
  bool get between => false;

  @override
  bool get fromZero => area;

  @override
  void paint(Canvas canvas, Size size) {
    final r = plot(size, between: false);
    paintGrid(canvas, size, r, between: false);
    if (at case final int i when i < labels.length) {
      final x = xOf(r, i, between: false);
      canvas.drawLine(
        Offset(x, r.top),
        Offset(x, r.bottom),
        Paint()
          ..color = colors.onReadout.withValues(alpha: 0.3)
          ..strokeWidth = 1,
      );
    }
    for (final (si, s) in series.indexed) {
      final light = _lightOf(colors, si, s.color);
      final path = Path();
      for (final (i, v) in s.values.indexed) {
        final p = Offset(xOf(r, i, between: false), yOf(r, v));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      if (area && s.values.isNotEmpty) {
        final fill = Path.from(path)
          ..lineTo(xOf(r, s.values.length - 1, between: false), r.bottom)
          ..lineTo(xOf(r, 0, between: false), r.bottom)
          ..close();
        // A low wash of the light, flat, as the glass under a trace lights.
        canvas.drawPath(fill, Paint()..color = light.withValues(alpha: 0.16));
      }
      // The trace's glow (on a dark glass), then the trace.
      if (_glows) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeJoin = StrokeJoin.round
            ..color = light.withValues(alpha: 0.28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = light,
      );
      for (final (i, v) in s.values.indexed) {
        final p = Offset(xOf(r, i, between: false), yOf(r, v));
        if (i == lit) {
          // The picked step's point a lamp in the indicator; the keys' one
          // backlit in the focus light, as a focused lamp glows.
          final backlight = i == focusAt ? focus : null;
          if (backlight != null) {
            paintSoftShadow(
              canvas,
              RRect.fromRectXY(Rect.fromCircle(center: p, radius: 7), 7, 7),
              color: backlight,
              sigma: 3,
            );
          } else if (_glows) {
            paintSoftShadow(
              canvas,
              RRect.fromRectXY(Rect.fromCircle(center: p, radius: 6), 6, 6),
              color: _peak.withValues(alpha: 0.35),
              sigma: 3,
            );
          }
          canvas.drawCircle(p, 4, Paint()..color = _peak);
        } else {
          canvas.drawCircle(p, 2.5, Paint()..color = light);
        }
      }
    }
    // The lines' values one under another at the top of the glass, beside
    // the picked step's rule (they would stand on each other at the point).
    final line = text.fontSize! * 1.3;
    paintReading(
      canvas,
      size,
      (_) => xOf(r, at!, between: false),
      (si) => r.top + line * (si + 1) + StudioSpacing.tight,
      beside: true,
    );
  }
}

class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.colors,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    super.at,
  });

  @override
  bool get between => true;

  @override
  void paint(Canvas canvas, Size size) {
    final r = plot(size);
    paintGrid(canvas, size, r, between: true);
    final n = labels.length;
    if (n == 0) return;
    final slot = r.width / n;
    final group = slot * 0.62;
    final each = group / series.length;
    final rtl = direction == TextDirection.rtl;
    double leftOf(int i, int si) =>
        xOf(r, i, between: true) -
        group / 2 +
        each * (rtl ? series.length - 1 - si : si);
    // A lamp unlit: the glass's light, faint.
    final unlit = Paint()..color = colors.onReadout.withValues(alpha: 0.08);
    // The lamps of the meter the keys are on, for their edge light.
    final focused = Path();
    for (final (si, s) in series.indexed) {
      final light = _lightOf(colors, si, s.color);
      for (final (i, v) in s.values.indexed) {
        final left = leftOf(i, si);
        final top = yOf(r, v);
        // A bar is a level meter: the column's lamps up the plot's height,
        // lit to the value; the picked one's top lamp held in the
        // indicator, as a meter holds its peak. A zero is the column unlit.
        const seg = 4.0;
        var peak = true;
        final cells = <Rect>[
          for (var y = r.bottom - seg; y >= r.top - 0.5; y -= seg + 1.5)
            Rect.fromLTRB(left + 1, y, left + each - 1, y + seg),
        ];
        final on = cells.where((c) => c.top >= top - 0.5).length;
        if (i == focusAt && cells.isNotEmpty) {
          // Its stack of lit lamps (a zero's first lamp, unlit), whose
          // outer edge lights; the gaps between its lamps stay dark.
          final top = cells[math.max(1, on) - 1];
          focused.addRect(
            Rect.fromLTRB(top.left, top.top, top.right, cells.first.bottom),
          );
        }
        for (var k = cells.length - 1; k >= 0; k--) {
          final cell = cells[k];
          if (k >= on) {
            canvas.drawRect(cell, unlit);
            continue;
          }
          final colour = i == lit && peak ? _peak : light;
          peak = false;
          if (_glows) {
            paintSoftShadow(
              canvas,
              RRect.fromRectAndRadius(cell.inflate(1), Radius.zero),
              color: colour.withValues(alpha: 0.25),
              sigma: 2,
            );
          }
          canvas.drawRect(cell, Paint()..color = colour);
        }
      }
    }
    // The keys' focus: the meter they are on, its lit lamps' edges glowing
    // in the focus light.
    paintFocus(canvas, focused);
    paintReading(
      canvas,
      size,
      (si) => leftOf(at!, si) + each / 2,
      (si) => yOf(r, series[si].values[at!]),
    );
  }
}

/// The text in the middle of a ring, smaller when it wouldn't fit.
class _InHole extends StatelessWidget {
  const _InHole({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The square inside the hole.
    final side = radius * math.sqrt2;
    return SizedBox.square(
      dimension: side,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: side * 1.5),
          child: child,
        ),
      ),
    );
  }
}

/// A chart with its values as a table below. A screen reader's "Show data
/// table" opens it, and with [toggle] so does a section below the chart.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  // The height of the plot, which gives way in a short box; 0 for a pie.
  final double height;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  var _open = false;

  // A disclosure keeps its own open state: a screen reader's request opens a
  // new one, open.
  var _asked = 0;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return RawChartBounds(
      plotHeight: widget.height,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: widget.chart(
              () => setState(() {
                if (!_open) _asked++;
                _open = true;
              }),
            ),
          ),
          if (widget.toggle || _open) ...[
            const SizedBox(height: StudioSpacing.small),
            StudioDisclosure(
              key: ValueKey(_asked),
              title: Text(
                RawWidgetsLocalizations.of(context).chartShowTableLabel,
              ),
              initiallyExpanded: _open,
              onExpansionChanged: (open) => setState(() => _open = open),
              // The values on a display, as StudioTable shows rows.
              child: StudioSurface(
                decoration: c.displayDecoration.copyWith(
                  radius: theme.radiusDisplay,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(StudioMetrics.recessInset),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: widget.table(),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A cell of a chart's table.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  const pad = EdgeInsets.symmetric(
    horizontal: StudioSpacing.medium,
    vertical: StudioSpacing.medium - 2,
  );
  if (cell.isHeader) {
    return Padding(
      padding: pad,
      child: Align(
        alignment: numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: StudioLegend(Text(cell.text), color: c.onDisplayMuted),
      ),
    );
  }
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: c.displayLine)),
    ),
    child: Padding(
      padding: pad,
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: theme.textTheme.body.copyWith(
          color: c.onDisplay,
          fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
        ),
      ),
    ),
  );
}

// An axes chart (line, area, bar) on the scope's glass: its [painter] over the
// graticule, in ui_core's chart, which picks a step (a pointer, a finger's
// scrub, the arrow keys once it has focus) and says the chart and each value
// to a screen reader; its legend under it.
Widget _axesChart(
  BuildContext context, {
  required RawStyleOf layered,
  required List<String> labels,
  required List<StudioSeries> series,
  required String semanticLabel,
  required double height,
  required bool showTableToggle,
  required String? labelHeader,
  required _AxesPainter Function(
    StudioColors c,
    TextStyle text,
    TextDirection direction,
    int? at,
  )
  painter,
}) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final words = RawWidgetsLocalizations.of(context);
  final text = theme.textTheme.caption.copyWith(
    locale: Localizations.maybeLocaleOf(context),
    fontSize: MediaQuery.textScalerOf(context).scale(11),
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  final direction = Directionality.of(context);
  final readOut = [
    for (final s in series)
      '${s.label}: ${[for (final (i, v) in s.values.indexed) '${i < labels.length ? labels[i] : words.formatDecimal(i + 1)} ${_figure(words, v)}'].join(', ')}',
  ].join('. ');
  _AxesPainter scope(int? at, {int? focusAt}) => painter(c, text, direction, at)
    ..words = words
    ..focusAt = focusAt
    ..focus = focusAt == null ? null : c.focusRing;
  // ui_core's plot is the painter's: the glass's padding and the room the
  // scale and the steps' labels take.
  final room = scope(null).insets();
  final between = scope(null).between;
  String step(double x) {
    final i = x.round();
    return i >= 0 && i < labels.length ? labels[i] : _figure(words, x + 1);
  }

  final data = [
    for (final s in series)
      RawChartSeries(
        label: s.label,
        points: [
          for (final (i, v) in s.values.indexed) RawChartPoint(i.toDouble(), v),
        ],
      ),
  ];
  return _WithTable(
    height: height,
    toggle: showTableToggle,
    table: () => RawChartTable(
      series: data,
      xAxis: between ? RawChartXAxis.band : RawChartXAxis.linear,
      categories: between ? labels : null,
      formatX: step,
      formatY: (v) => _figure(words, v),
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: _tableCell,
    ),
    chart: (showTable) => _Scope(
      layered: layered,
      height: height,
      legend: [
        for (final (i, s) in series.indexed) (s.label, _lightOf(c, i, s.color)),
      ],
      chart: (glass) => RawChart(
        onShowTable: showTable,
        semanticLabel: semanticLabel,
        semanticSummary: readOut,
        series: data,
        xAxis: between ? RawChartXAxis.band : RawChartXAxis.linear,
        categories: between ? labels : null,
        formatX: step,
        formatY: (v) => _figure(words, v),
        padding: _glassPadding.resolve(direction) + room,
        builder: (context, chart) => glass(
          CustomPaint(
            size: Size.infinite,
            painter: scope(
              chart.active?.index,
              focusAt: chart.states.contains(WidgetState.focused)
                  ? chart.active?.index ?? 0
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A line chart, with a point at each step.
///
/// ```dart
/// StudioLineChart(semanticLabel: 'Plays by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [StudioSeries('Plays', [120, 180, 150])])
/// ```
class StudioLineChart extends StatelessWidget {
  /// A line chart of [series].
  const StudioLineChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 220,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// Its style, over [StudioComponentThemes.chart].
  final StudioStyle? style;

  /// The labels of the steps, along the bottom.
  final List<String> labels;

  /// The series, each a line.
  final List<StudioSeries> series;

  /// The name for a screen reader, which reads it before the values.
  final String semanticLabel;

  /// The height. The width is what it is given.
  final double height;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.chart,
    child: _build(context),
  );

  Widget _build(BuildContext context) => _axesChart(
    context,
    layered: RawStyleOf([
      style,
      StudioTheme.of(context).components.chart,
    ], const {}),
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
    painter: (c, text, d, at) => _LinePainter(
      colors: c,
      text: text,
      labels: labels,
      series: series,
      direction: d,
      at: at,
      area: false,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// An area chart: lines with a faint light below them.
///
/// ```dart
/// StudioAreaChart(semanticLabel: 'Listeners', labels: days, series: [StudioSeries('Listeners', listeners)])
/// ```
class StudioAreaChart extends StatelessWidget {
  /// An area chart of [series].
  const StudioAreaChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 220,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// Its style, over [StudioComponentThemes.chart].
  final StudioStyle? style;

  /// The labels of the steps, along the bottom.
  final List<String> labels;

  /// The series, each a line with an area below.
  final List<StudioSeries> series;

  /// The name for a screen reader, which reads it before the values.
  final String semanticLabel;

  /// The height. The width is what it is given.
  final double height;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.chart,
    child: _build(context),
  );

  Widget _build(BuildContext context) => _axesChart(
    context,
    layered: RawStyleOf([
      style,
      StudioTheme.of(context).components.chart,
    ], const {}),
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
    painter: (c, text, d, at) => _LinePainter(
      colors: c,
      text: text,
      labels: labels,
      series: series,
      direction: d,
      at: at,
      area: true,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A bar chart, whose bars are made of small lights as in a level meter.
///
/// ```dart
/// StudioBarChart(semanticLabel: 'Downloads by episode', labels: const ['1', '2', '3'], series: const [StudioSeries('Downloads', [340, 410, 290])])
/// ```
class StudioBarChart extends StatelessWidget {
  /// A bar chart of [series].
  const StudioBarChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 220,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// Its style, over [StudioComponentThemes.chart].
  final StudioStyle? style;

  /// The labels of the steps, along the bottom.
  final List<String> labels;

  /// The series, each a bar at every step.
  final List<StudioSeries> series;

  /// The name for a screen reader, which reads it before the values.
  final String semanticLabel;

  /// The height. The width is what it is given.
  final double height;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.chart,
    child: _build(context),
  );

  Widget _build(BuildContext context) => _axesChart(
    context,
    layered: RawStyleOf([
      style,
      StudioTheme.of(context).components.chart,
    ], const {}),
    labels: labels,
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
    painter: (c, text, d, at) => _BarPainter(
      colors: c,
      text: text,
      labels: labels,
      series: series,
      direction: d,
      at: at,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A part of a [StudioPieChart].
@immutable
class StudioSlice {
  /// A part of [value], called [label].
  const StudioSlice(this.label, this.value, {this.color});

  /// Its name.
  final String label;

  /// Its value.
  final double value;

  /// The colour; null uses the theme's, by the place in the list.
  final Color? color;
}

/// A pie chart as a ring, with the total in the middle.
///
/// ```dart
/// StudioPieChart(semanticLabel: 'Listening by device', slices: const [StudioSlice('Phone', 62), StudioSlice('Desktop', 28), StudioSlice('Speaker', 10)])
/// ```
class StudioPieChart extends StatelessWidget {
  /// A ring of [slices].
  const StudioPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 200,
    this.centerLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// Its style, over [StudioComponentThemes.chart].
  final StudioStyle? style;

  /// The slices, in order.
  final List<StudioSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The diameter of the ring.
  final double size;

  /// The text in the middle; null shows the total.
  final String? centerLabel;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, as "Month"; null has none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.chart,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    final readOut = [
      for (final s in slices)
        '${s.label} ${words.formatPercent(total == 0 ? 0 : s.value / total)}',
    ].join(', ');
    final lights = [
      for (final (i, s) in slices.indexed) _lightOf(c, i, s.color),
    ];
    final glows = c.brightness == Brightness.dark;
    final figure = theme.textTheme.readout.copyWith(
      color: c.readoutLit,
      fontSize: 22,
      shadows: glows ? theme.readoutGlow(c.readoutLit, alpha: 0.5) : null,
    );
    final data = [
      for (final s in slices)
        RawPieSlice(label: s.label, value: math.max(0.0, s.value)),
    ];
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: data,
        formatValue: (v) => _figure(words, v),
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => _Scope(
        layered: RawStyleOf([style, theme.components.chart], const {}),
        height: size + StudioSpacing.medium * 2,
        legend: [for (final (i, s) in slices.indexed) (s.label, lights[i])],
        // ui_core's pie picks a share (a pointer, a finger, the arrow keys)
        // and says each; the middle reads the picked one's share and name.
        chart: (glass) => RawPieChart(
          onShowTable: showTable,
          semanticLabel: semanticLabel,
          semanticSummary: readOut,
          slices: data,
          padding: EdgeInsets.symmetric(
            horizontal: _glassPadding.horizontal / 2,
            vertical: StudioSpacing.medium + StudioSpacing.small / 2,
          ),
          holeRadius: .7,
          formatValue: (v) => _figure(words, v),
          builder: (context, pie) => glass(
            _RingPaint(
              painter: (glow) => _RingPainter(
                pie: pie,
                glow: glow,
                lights: lights,
                unlit: c.onReadout.withValues(alpha: 0.08),
                glows: glows,
                inset: _glassPadding
                    .resolve(Directionality.of(context))
                    .topLeft,
                focus: pie.states.contains(WidgetState.focused)
                    ? c.focusRing
                    : null,
              ),
              child: Center(
                child: ExcludeSemantics(
                  child: _InHole(
                    radius: pie.holeRadius,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pie.active == null
                              ? centerLabel ?? _figure(words, total)
                              : words.formatPercent(
                                  pie.slices[pie.active!].share,
                                ),
                          style: figure,
                        ),
                        if (pie.active != null)
                          Text(
                            upperCaseFor(
                              slices[pie.active!].label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: slices[pie.active!].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.caption.copyWith(
                              color: c.onReadout,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('slices', slices.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

// The ring as ui_core lays it out, as a meter's ring of lamps: each lamp lit
// in the light of the share it stands in, the picked share's lamps glowing
// (on a dark glass), the lamps of no share unlit.
// Paints a ring, and keeps its lamps' glow for as long as it is there.
class _RingPaint extends StatefulWidget {
  const _RingPaint({required this.painter, required this.child});

  final CustomPainter Function(_LampGlow glow) painter;
  final Widget child;

  @override
  State<_RingPaint> createState() => _RingPaintState();
}

class _RingPaintState extends State<_RingPaint> {
  final _LampGlow _glow = _LampGlow();

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: widget.painter(_glow), child: widget.child);
}

/// The glow round the lights of a ring. All are alike, so it is drawn once for
/// each size and kept as a picture, which is much faster on a phone.
class _LampGlow {
  static const double _blur = 3;
  // How far the blur reaches, and its pixels to a logical one: it is soft.
  static const double _reach = 4 * _blur;
  static const double _scale = 2;

  final Map<(double, double, double), ui.Image> _pictures = {};

  /// Draws the glow of a light that begins at [from] and goes on for [sweep]
  /// along the circle in [ring], [width] wide, in [color].
  void paint(
    Canvas canvas,
    Rect ring,
    double from,
    double sweep,
    double width,
    Color color,
  ) {
    // The lamp at three o'clock, round the ring's centre.
    final radius = ring.width / 2;
    final outer = radius + width / 2;
    final half = outer * math.sin(sweep / 2) + _reach;
    final box = Rect.fromLTRB(
      radius - width / 2 - _reach,
      -half,
      outer + _reach,
      half,
    );
    final picture = _pictures[(radius, width, sweep)] ??= () {
      // The lamps at rest and the picked ones: more are of a size gone by.
      if (_pictures.length >= 4) dispose();
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..scale(_scale)
        ..translate(-box.left, -box.top)
        ..drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius),
          -sweep / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..color = const Color(0xFFFFFFFF)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _blur),
        );
      final recorded = recorder.endRecording();
      final picture = recorded.toImageSync(
        (box.width * _scale).ceil(),
        (box.height * _scale).ceil(),
      );
      recorded.dispose();
      return picture;
    }();
    canvas
      ..save()
      ..translate(ring.center.dx, ring.center.dy)
      ..rotate(from + sweep / 2)
      ..drawImageRect(
        picture,
        Offset.zero & (box.size * _scale),
        box,
        Paint()
          ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
          ..filterQuality = FilterQuality.low,
      )
      ..restore();
  }

  /// Frees the pictures. The next [paint] makes them anew.
  void dispose() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.pie,
    required this.glow,
    required this.lights,
    required this.unlit,
    required this.glows,
    required this.inset,
    this.focus,
  });

  // The focus light while the keys are on the ring: the share they are on
  // (before the first arrow, the first) is lit, its lamps' edges glowing in
  // it.
  final Color? focus;

  final RawPieChartDetails pie;
  final _LampGlow glow;
  final List<Color> lights;
  final Color unlit;
  final bool glows;

  // Where the painter stands in the pie's box (inside the glass's padding).
  final Offset inset;

  static const int _lamps = 60;

  @override
  void paint(Canvas canvas, Size size) {
    if (pie.radius <= 0) return;
    final width = pie.radius - pie.holeRadius;
    final rect = Rect.fromCircle(
      center: pie.centre - inset,
      radius: pie.holeRadius + width / 2,
    );
    const step = 2 * math.pi / _lamps;
    const gap = step * .22;
    // Which share stands at [angle] (radians from twelve, as the pie runs).
    int? shareAt(double angle) {
      for (final (i, s) in pie.slices.indexed) {
        final from = s.sweepAngle >= 0
            ? s.startAngle
            : s.startAngle + s.sweepAngle;
        var a = angle - from;
        a %= 2 * math.pi;
        if (s.sweepAngle.abs() > 1e-6 && a < s.sweepAngle.abs()) return i;
      }
      return null;
    }

    final lit =
        pie.active ?? (focus != null && pie.slices.isNotEmpty ? 0 : null);
    for (var k = 0; k < _lamps; k++) {
      final from = -math.pi / 2 + k * step + gap / 2;
      final i = shareAt(from + (step - gap) / 2);
      final colour = i == null ? unlit : lights[i % lights.length];
      final picked = i != null && i == lit;
      void arc(Paint p) => canvas.drawArc(rect, from, step - gap, false, p);
      if (i != null && glows) {
        glow.paint(
          canvas,
          rect,
          from,
          step - gap,
          width + (picked ? 6 : 3),
          colour.withValues(alpha: picked ? .4 : .2),
        );
      }
      arc(
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = picked ? width + 4 : width
          ..color = colour,
      );
      final light = focus;
      if (picked && light != null) {
        // The keys' focus: the lit share's lamps' own edges glow in the
        // focus light; never a line round the share.
        _paintEdgeLight(
          light,
          (p) => arc(
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = width + 4,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.pie != pie ||
      old.glow != glow ||
      !listEquals(old.lights, lights) ||
      old.unlit != unlit ||
      old.glows != glows ||
      old.inset != inset ||
      old.focus != focus;
}

/// A small line without a frame, to show the trend beside a number. A point
/// marks the last value.
///
/// ```dart
/// StudioSparkline(values: const [3, 5, 4, 8, 7, 11], semanticLabel: 'Plays this week, rising')
/// ```
class StudioSparkline extends StatelessWidget {
  /// A line of [values].
  const StudioSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 96,
    this.height = 28,
    this.color,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.chart].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The values, in order.
  final List<double> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// The colour; null uses [StudioColors.indicator].
  final Color? color;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.chart,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparkPainter(
            values,
            color ?? c.indicator,
            Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<double>('values', values));
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.light, this.rtl);

  final List<double> values;
  final Color light;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    Offset at(int i) {
      final f = i / (values.length - 1);
      final x = (rtl ? 1 - f : f) * (size.width - 6) + 3;
      final y = size.height - 3 - (values[i] - lo) / span * (size.height - 6);
      return Offset(x, y);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = light.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = light,
      )
      ..drawCircle(at(values.length - 1), 2.75, Paint()..color = light);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) || old.light != light || old.rtl != rtl;
}
