// The charts, in wells. Data is in ink; only what's live takes the pigment: now, today, what's still coming. No chart takes a colour: a
// chart says which point is now, and the pigment follows. Numbers never stand alone in a well: axes and a key say what they are.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../frames.dart';
import '../helpers/axis_labels.dart';
import '../helpers/chart_table.dart';
import '../raised.dart' show NeumorphicTooltipSurface;
import '../helpers/chart_relief.dart';
import '../helpers/geometry.dart';
import '../heads.dart';
import '../helpers/part_layout.dart';
import '../localizations.dart';
import '../ornaments.dart';
import '../rows.dart';
import '../theme.dart';
import '../component_themes.dart';
import '../styled.dart';
import '../helpers/corners.dart';
import '../helpers/inner_shade.dart';
import '../helpers/moulded.dart';
import '../helpers/relief.dart';

/// How a key's swatch is drawn.
/// The visual key used by a chart legend.
enum NeumorphicLegendSwatch {
  /// A solid mark in the neutral text colour.
  ink,

  /// A solid mark in the active pigment.
  live,

  /// A line sample for a continuous trace.
  line,
}

/// One line of a chart's key.
class NeumorphicLegendItem {
  /// Creates a [NeumorphicLegendItem].
  const NeumorphicLegendItem(
    this.label, {
    this.kind = NeumorphicLegendSwatch.ink,
  });

  /// The text identifying this item or control.
  final String label;

  /// The stroke or fill represented by this legend entry.
  final NeumorphicLegendSwatch kind;
}

/// A chart's key: a swatch and text per series. A note with no swatch needs [NeumorphicLegendItem.kind] text colour and a blank.
///
/// ```dart
/// NeumorphicLegend(const [NeumorphicLegendItem('Used'), NeumorphicLegendItem('Made', kind: NeumorphicLegendSwatch.live)])
/// ```
class NeumorphicLegend extends StatelessWidget {
  /// Creates a [NeumorphicLegend].
  const NeumorphicLegend(this.items, {super.key, this.style, this.note});

  /// The legend entries, in display order.
  final List<NeumorphicLegendItem> items;

  /// Words with no swatch that say what the key is of ('Today'), at its head in bold. At its end, in the items' own
  /// style, it would read as a series that had lost its swatch.
  final String? note;

  /// The part's own style, over the theme's [NeumorphicThemeData.chartStyle].
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    final swatch = neumorphicSizeOf(look, const Size.square(10));
    final shaped =
        look.shape != null ||
        look.corners != null ||
        look.borderRadius != null ||
        look.side != null;
    return RawChartBounds(
      child: Wrap(
        spacing: 18,
        runSpacing: 6,
        children: [
          if (note != null)
            Text(
              note!,
              style: t.textTheme.micro
                  .copyWith(fontWeight: FontWeight.w700)
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
          for (final k in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (k.kind == NeumorphicLegendSwatch.line)
                  // A piece of the plotted line, its ends round as the line's are: data, not a part's corner.
                  neumorphicOwnSize(
                    width: 14,
                    height: 10,
                    child: CustomPaint(painter: _LineSwatch(c.pigment)),
                  )
                else
                  Container(
                    width: swatch.width,
                    height: swatch.height,
                    // A style's shape and side cut the swatch; else the look's dot.
                    decoration: shaped
                        ? ShapeDecoration(
                            color: k.kind == NeumorphicLegendSwatch.live
                                ? c.pigment
                                : c.textSecondary,
                            shape: neumorphicCut(
                              context,
                              look,
                              const CircleBorder(),
                            ).copyWith(side: look.side),
                          )
                        : BoxDecoration(
                            color: k.kind == NeumorphicLegendSwatch.live
                                ? c.pigment
                                : c.textSecondary,
                            shape: BoxShape.circle,
                          ),
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    k.label,
                    style: t.textTheme.micro
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<NeumorphicLegendItem>('items', items))
      ..add(StringProperty('note', note, defaultValue: null));
  }
}

class _LineSwatch extends CustomPainter {
  const _LineSwatch(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawLine(
      Offset(1.5, y),
      Offset(size.width - 1.5, y),
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LineSwatch old) => old.color != color;
}

/// The one text colour a chart's bars are printed in: the middle of the theme's bar pair, flat from top to foot, so a bar
/// reads as a mark on the wall, never a lit, shaded tube.
Color _barInk(NeumorphicColors c) => Color.lerp(c.barStart, c.barEnd, .5)!;

/// The picked slot's values raised above the plot on the look's tooltip surface, over the slot [at] (0 to 1 from the
/// reading start), kept inside the plot. The chart's node says them already, so the readout itself is not announced.
Widget _readout(BuildContext context, double at, String text) {
  final x = Directionality.of(context) == TextDirection.rtl ? 1 - at : at;
  return Positioned.fill(
    child: Align(
      alignment: Alignment((x * 2 - 1).clamp(-1.0, 1.0), -1),
      child: IgnorePointer(
        child: ExcludeSemantics(child: NeumorphicTooltipSurface(message: text)),
      ),
    ),
  );
}

/// A mark the chart picked (or the keys' place), raised out of the wall in its ink a step further from the ground; the
/// keys' one risen higher, as keyboard focus raises any part. No stroke: the relief says it.
void _raisePicked(
  Canvas canvas,
  Path shape,
  Color ink,
  NeumorphicColors c, {
  required bool focused,
  required bool flat,
}) => neumorphicChartRaised(
  canvas,
  shape,
  neumorphicPickedInk(c, ink),
  c,
  lifted: true,
  risen: focused,
  flat: flat,
);

class _Xaxis extends StatelessWidget {
  const _Xaxis({required this.labels, this.now, this.words, this.ink});

  /// Where to put each word, 0 to 1 across.
  final Map<double, String> labels;
  final (double, String)? now;

  /// The chart's style's type and text colour for the text; null: the look's.
  final TextStyle? words;
  final Color? ink;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final style = t.textTheme.micro.tabular.merge(words).copyWith(color: ink);
    final nowStyle = style.copyWith(
      color: t.colors.pigmentText,
      fontWeight: FontWeight.w800,
    );
    // As tall as its words at the reader's size: held at 16, twice the text hung its words over the key below.
    final painter = TextPainter(
      text: TextSpan(text: '0', style: nowStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final line = painter.height;
    painter.dispose();
    return SizedBox(
      height: math.max(16, line),
      // Each word from the axis's start: right to left, the first slot's word stands at the right, under its bar.
      child: LayoutBuilder(
        builder: (context, box) {
          Widget at(double f, String word, TextStyle s) =>
              PositionedDirectional(
                start: f * box.maxWidth - 40,
                width: 80,
                top: 0,
                child: Text(
                  word,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: s,
                ),
              );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final e in labels.entries)
                if (now == null || (e.key - now!.$1).abs() > .07)
                  at(e.key, e.value, style),
              if (now != null) at(now!.$1, now!.$2, nowStyle),
            ],
          );
        },
      ),
    );
  }
}

class _TwoWayPainter extends CustomPainter {
  _TwoWayPainter(
    this.c,
    this.flat,
    this.above,
    this.below,
    this.slots,
    this.now, {
    this.round = true,
    this.rtl = false,
    this.picked,
    this.focused = false,
  });
  final NeumorphicColors c;
  final bool flat;

  /// Round-ended bars; false in the square corner family.
  final bool round;

  /// Whether the slots run right to left, the first at the right.
  final bool rtl;

  /// The slot picked, or the keys' place: its bars raised.
  final int? picked;

  /// Whether the keys are on the chart: the picked slot risen higher.
  final bool focused;
  final List<double> above;
  final Map<int, double> below;
  final int slots;
  final double? now;
  static const _axis = 112.0;
  @override
  void paint(Canvas canvas, Size s) {
    canvas.save();
    canvas.scale(s.width / 480, s.height / 156);
    if (rtl) {
      canvas
        ..translate(480, 0)
        ..scale(-1, 1);
    }
    final unit = 480 / slots;
    final barW = unit / 2;
    final peak = above.fold<double>(0, math.max);
    final deep = below.values.fold<double>(0, math.max);
    final k = math.min(
      peak > 0 ? 104.5 / peak : 55.0,
      deep > 0 ? 38 / deep : 55.0,
    );
    if (flat) {
      canvas.drawRect(
        const Rect.fromLTWH(0, _axis + 1, 480, 1),
        neumorphicFillPaint(c.quiet),
      );
    } else {
      canvas.drawLine(
        const Offset(0, _axis + 1.5),
        const Offset(480, _axis + 1.5),
        neumorphicStrokePaint(c.crease, 1.5, round: false),
      );
      canvas.drawLine(
        const Offset(0, _axis + 3),
        const Offset(480, _axis + 3),
        neumorphicStrokePaint(c.innerHighlight, 1.5, round: false),
      );
    }
    final nowSlot = now?.floor();
    for (var h = 0; h < slots; h++) {
      final x = h * unit + unit / 4;
      final lit = h == picked;
      var marked = false;
      void mark(RRect shape, Color ink) {
        if (lit) {
          _raisePicked(
            canvas,
            Path()..addRRect(shape),
            ink,
            c,
            focused: focused,
            flat: flat,
          );
          marked = true;
        } else {
          canvas.drawRRect(
            shape,
            Paint()
              ..isAntiAlias = true
              ..color = ink,
          );
        }
      }

      if (h < above.length) {
        final v = above[h] * k;
        if (v > 0) {
          final r = Rect.fromLTWH(x, _axis - v, barW, v);
          // Round at its outer end only, square on the axis: rounded at both ends, a value under the bar's width
          // would close into a circle or a lozenge and its size would no longer read.
          final end = Radius.circular(round ? math.min(barW / 2, v) : 0);
          mark(
            RRect.fromRectAndCorners(r, topLeft: end, topRight: end),
            h == nowSlot && !lit
                ? _barInk(c).withValues(alpha: .45)
                : _barInk(c),
          );
        }
      } else if (!lit) {
        canvas.drawCircle(
          Offset(x + barW / 2, _axis - 4),
          2,
          neumorphicFillPaint(c.quiet),
        );
      }
      final b = below[h];
      if (b != null && b > 0) {
        final r = Rect.fromLTWH(x, _axis + 6, barW, b * k);
        final end = Radius.circular(round ? math.min(barW / 2, b * k) : 0);
        mark(
          RRect.fromRectAndCorners(r, bottomLeft: end, bottomRight: end),
          c.pigment,
        );
      }
      if (lit && !marked) {
        // Nothing to raise (a slot still to come, or none either way): a knob on the axis where the keys are.
        _raisePicked(
          canvas,
          Path()..addOval(
            Rect.fromCircle(
              center: Offset(x + barW / 2, _axis - 4),
              radius: 3.5,
            ),
          ),
          _barInk(c),
          c,
          focused: focused,
          flat: flat,
        );
      }
    }
    if (now != null) {
      final nx = now! * unit;
      canvas.drawPath(
        neumorphicDashed(
          Path()
            ..moveTo(nx, 14)
            ..lineTo(nx, _axis - 1),
          2,
          3,
        ),
        neumorphicStrokePaint(c.pigment, 1.5, round: false),
      );
      canvas.drawCircle(Offset(nx, 12), 4.5, neumorphicFillPaint(c.pigment));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TwoWayPainter o) =>
      o.c != c ||
      o.flat != flat ||
      !listEquals(o.above, above) ||
      !mapEquals(o.below, below) ||
      o.slots != slots ||
      o.now != now ||
      o.round != round ||
      o.rtl != rtl ||
      o.picked != picked ||
      o.focused != focused;
}

/// Two directions per slot across a day, mirrored over an engraved axis: what went one way above in the text colour, what came back below in the pigment.
/// Slots still to come are dots. The dashed line and its bead are now. Bars mean a count in that slot.
///
/// ```dart
/// NeumorphicTwoWayBars(above: const [.6, .5, 1.1], below: const {1: .3}, slots: 24, now: 2.5, labels: const {0: '00', 6: '06', 12: '12'}, nowLabel: '02:30', keys: const [NeumorphicLegendItem('Used'), NeumorphicLegendItem('Made', kind: NeumorphicLegendSwatch.live)])
/// ```
class NeumorphicTwoWayBars extends StatelessWidget {
  /// Creates a [NeumorphicTwoWayBars].
  const NeumorphicTwoWayBars({
    super.key,
    this.style,
    required this.above,
    this.below = const {},
    this.slots = 24,
    this.now,
    this.labels = const {},
    this.names,
    this.nowLabel,
    this.peak,
    this.keys = const [],
    this.semanticLabel,
    this.semanticSummary,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(slots >= 0),
       assert((now ?? 0) >= 0 && (now ?? 0) <= slots);

  /// Values drawn above the baseline, one per slot.
  final List<double> above;

  /// By slot.
  final Map<int, double> below;

  /// The number of positions reserved on the horizontal axis.
  final int slots;

  /// Where now stands, in slots: 20.17 is a sixth of the way through slot 20.
  final double? now;

  /// An axis word per slot.
  final Map<int, String> labels;

  /// Each slot's whole name ("01:00"), as its readout shows it, a screen
  /// reader says it and the table lists it; null, or short: its label, and a
  /// slot with none is named by its number.
  final List<String>? names;

  /// The label attached to the current-position marker.
  final String? nowLabel;

  /// A word over the tallest bar: its value.
  final String? peak;

  /// The legend entries for the plotted series: the first names what goes above, the second what comes back below,
  /// as a screen reader and the table say each value.
  final List<NeumorphicLegendItem> keys;

  /// The chart's name for a screen reader; null: its keys' words.
  ///
  /// The chart is one tab stop: a pointer over a slot, a finger, or the arrow keys pick a slot, whose bars rise and
  /// whose values show over the plot; a screen reader hears each slot's values.
  final String? semanticLabel;

  /// What a screen reader hears after the name: the chart's gist.
  final String? semanticSummary;

  /// Whether a disclosure under the chart shows its values as a table. A
  /// screen reader's "Show data table" opens the table either way.
  final bool showTableToggle;

  /// The table's first column header (the slots); null leaves it blank.
  final String? labelHeader;

  /// The part's own style, over the theme's [NeumorphicThemeData.chartStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (above.isEmpty && below.isEmpty) {
      return NeumorphicEmptyState(
        title: Text(NeumorphicLocalizations.of(context).nothingToShow),
      );
    }
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
    final count = slots > 0 ? slots : 1;
    // ui_core's chart picks a slot (RawChart: a pointer, a finger, the arrow keys) and says its values; the look
    // draws the slots, raises the picked one and shows its values over the plot.
    const plain = RawChartValueFormat();
    String fmt(double v) => plain.format(v, words);
    final categories = [
      for (var h = 0; h < count; h++)
        if (names case final names? when h < names.length)
          names[h]
        else
          labels[h] ?? words.formatDecimal(h),
    ];
    final data = [
      RawChartSeries(
        label: keys.isNotEmpty ? keys[0].label : words.chartValueHeader,
        points: [
          for (var h = 0; h < count; h++)
            RawChartPoint(h.toDouble(), h < above.length ? above[h] : null),
        ],
      ),
      if (below.isNotEmpty)
        RawChartSeries(
          label: keys.length > 1 ? keys[1].label : words.chartValueHeader,
          points: [
            for (var h = 0; h < count; h++)
              RawChartPoint(
                h.toDouble(),
                below[h] ?? (h < above.length ? 0 : null),
              ),
          ],
        ),
    ];
    final name =
        semanticLabel ??
        [for (final k in keys) k.label].join(words.listSeparator);
    String readAt(int h) => [
      categories[h],
      for (final s in data)
        if (s.points[h].y case final double y) '${s.label} ${fmt(y)}',
    ].join('\n');
    final top = above.isEmpty ? 0 : above.indexOf(above.reduce(math.max));
    final topValue = above.fold<double>(0, math.max);
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    // The chart's well takes the style's face (fill, rim, corners, room, relief); the chart keeps its sizes and words.
    final well = neumorphicSurfaceStyle([style, t.chartStyle]);
    Widget chartOf(VoidCallback showTable) => neumorphicSized(
      look,
      NeumorphicFill(
        maxWidth: neumorphicMostWidth(look, 760),
        alignment: AlignmentDirectional.topStart,
        child: NeumorphicColumn(
          children: [
            NeumorphicWell(
              style: well,
              padding: const EdgeInsets.fromLTRB(14, 34, 14, 14),
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  final h = w * 156 / 480;
                  final unit = w / count;
                  final kUnit = math.min(
                    topValue > 0 ? 104.5 / topValue : 55.0,
                    below.isEmpty
                        ? 55.0
                        : 38 / below.values.reduce(math.max).clamp(.001, 1e9),
                  );
                  final peakY = (112 - topValue * kUnit) * h / 156;
                  return SizedBox.fromSize(
                    size: Size(w, h),
                    // A slot is a band of the plot, as the painter lays them out: the band under a pointer picks it.
                    child: RawChart(
                      onShowTable: showTable,
                      semanticLabel: name,
                      semanticSummary: semanticSummary,
                      series: data,
                      xAxis: RawChartXAxis.band,
                      categories: categories,
                      valueFormat: plain,
                      builder: (context, chart) {
                        final focused = chart.states.contains(
                          WidgetState.focused,
                        );
                        final at = chart.active?.index;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _TwoWayPainter(
                                  c,
                                  NeumorphicFlatScope.of(context),
                                  above,
                                  below,
                                  count,
                                  now,
                                  round: true,
                                  rtl:
                                      Directionality.of(context) ==
                                      TextDirection.rtl,
                                  // Before the first arrow, the keys' place: the first slot.
                                  picked: at ?? (focused ? 0 : null),
                                  focused: focused,
                                ),
                              ),
                            ),
                            if (peak != null)
                              // Its foot 5 over the bar, so it grows upward with the text: held by its top at 18 over,
                              // at twice the text it sank into the bar.
                              PositionedDirectional(
                                start: (top + .5) * unit - 30,
                                width: 60,
                                bottom: h - peakY + 5,
                                child: Text(
                                  peak!,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: t.textTheme.micro
                                      .copyWith(
                                        color: c.text,
                                        fontWeight: FontWeight.w700,
                                      )
                                      .tabular
                                      .merge(look.textStyle)
                                      .copyWith(color: look.foregroundColor),
                                ),
                              ),
                            if (at != null && at < count)
                              _readout(context, (at + .5) / count, readAt(at)),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // The chart says its slots itself, as they are stepped through.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: _Xaxis(
                  words: look.textStyle,
                  ink: look.foregroundColor,
                  labels: {
                    for (final e in labels.entries)
                      (e.key + .5) / count: e.value,
                  },
                  now: now == null || nowLabel == null
                      ? null
                      : (now! / count, nowLabel!),
                ),
              ),
            ),
            if (keys.isNotEmpty) ...[
              const SizedBox(height: 12),
              NeumorphicLegend(keys, style: style),
            ],
          ],
        ),
      ),
    );
    return NeumorphicChartWithTable(
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: RawChartXAxis.band,
        categories: categories,
        valueFormat: plain,
        xHeader: labelHeader ?? '',
        semanticLabel: name,
        cellBuilder: neumorphicChartTableCell,
      ),
      chart: chartOf,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<double>('above', above))
      ..add(
        DiagnosticsProperty<Map<int, double>>(
          'below',
          below,
          defaultValue: const {},
        ),
      )
      ..add(IntProperty('slots', slots, defaultValue: 24))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(
        DiagnosticsProperty<Map<int, String>>(
          'labels',
          labels,
          defaultValue: const {},
        ),
      )
      ..add(StringProperty('nowLabel', nowLabel, defaultValue: null))
      ..add(StringProperty('peak', peak, defaultValue: null))
      ..add(
        IterableProperty<NeumorphicLegendItem>(
          'keys',
          keys,
          defaultValue: const <NeumorphicLegendItem>[],
        ),
      )
      ..add(IterableProperty<String>('names', names, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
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

/// The column bars' plot: 280 by 150 units, the base at 146 and [_columnTop] at the top gridline. A plot taller than
/// 150 units (a stretched card) keeps both margins and stretches the scale between them ([_columnFoot]).
const double _columnBase = 146, _columnTop = 10;

/// The base in a plot [height] units tall, 280 wide: as far over its foot as at 150 units.
double _columnFoot(double height) => height - (150 - _columnBase);

class _ColumnPainter extends CustomPainter {
  _ColumnPainter(
    this.c,
    this.values,
    this.now,
    this.forecast, {
    required this.high,
    required this.ticks,
    required this.flat,
    this.round = true,
    this.rtl = false,
    this.picked,
    this.focused = false,
  });
  final NeumorphicColors c;

  /// Round-topped columns; false in the square corner family.
  final bool round;

  /// The column picked, or the keys' place: raised higher.
  final int? picked;

  /// Whether the keys are on the chart: the picked column risen higher.
  final bool focused;

  /// Whether the columns run right to left, the first at the right.
  final bool rtl;
  final List<double> values;
  final int? now;
  final double? forecast;

  /// The top gridline's value: the scale runs from zero to it.
  final double high;

  /// The gridlines' values, each a round step.
  final List<double> ticks;
  final bool flat;
  @override
  void paint(Canvas canvas, Size s) {
    if (s.width <= 0) return;
    canvas.save();
    // Units of the plot's width either way, so a stretched plot's columns keep their round ends.
    final unit = s.width / 280;
    canvas.scale(unit, unit);
    final base = _columnFoot(s.height / unit);
    if (rtl) {
      canvas
        ..translate(280, 0)
        ..scale(-1, 1);
    }
    // One engraved gridline a step, under the columns; the gutter beside the plot labels each.
    for (final v in ticks) {
      final y = base - (high <= 0 ? 0 : v / high) * (base - _columnTop);
      canvas.drawLine(
        Offset(0, y),
        Offset(280, y),
        neumorphicStrokePaint(flat ? c.quiet : c.crease, 1, round: false),
      );
    }
    if (values.isNotEmpty) {
      final k = high > 0 ? (base - _columnTop) / high : 0.0;
      final unit = 280 / values.length;
      final w = math.min(12.0, unit * .6);
      // Each column pressed into the well as a groove the plot's height; its value raised out of it in the ink, the
      // one that's now in the pigment, standing higher. A zero is the groove alone.
      final pad = math.min(3.0, unit * .1);
      for (var i = 0; i < values.length; i++) {
        final x = i * unit + (unit - w) / 2;
        final r = round ? w / 2 + pad : 0.0;
        neumorphicChartGroove(
          canvas,
          neumorphicRound(
            RRect.fromLTRBR(
              x - pad,
              _columnTop - pad,
              x + w + pad,
              base + pad,
              Radius.circular(r),
            ),
          ),
          c,
          flat: flat,
        );
      }
      for (var i = 0; i < values.length; i++) {
        final x = i * unit + (unit - w) / 2;
        final h = values[i] * k;
        if (i == now && forecast != null && forecast! > values[i]) {
          final fh = forecast! * k;
          final r = round ? w / 2 : 0.0;
          canvas.drawPath(
            neumorphicDashed(
              Path()
                ..moveTo(x, base - h + r)
                ..lineTo(x, base - fh + r)
                ..arcToPoint(
                  Offset(x + w, base - fh + r),
                  radius: Radius.circular(r),
                )
                ..lineTo(x + w, base - h + r),
              3,
              3,
            ),
            neumorphicStrokePaint(c.pigment, 1.5, round: false),
          );
        }
        final ink = i == now ? c.pigment : _barInk(c);
        if (h > 0) {
          // In the bars' one flat ink, never a lit, shaded tube: only its edges catch the light and cast a shadow.
          final r = Rect.fromLTWH(x, base - h, w, h);
          final shape = Path()
            ..addRRect(
              RRect.fromRectAndRadius(r, Radius.circular(round ? w / 2 : 0)),
            );
          if (i == picked) {
            _raisePicked(canvas, shape, ink, c, focused: focused, flat: flat);
          } else {
            neumorphicChartRaised(
              canvas,
              shape,
              ink,
              c,
              lifted: i == now,
              flat: flat,
            );
          }
        } else if (i == picked) {
          // A zero has nothing to raise: a knob at the foot of its groove where the keys are.
          _raisePicked(
            canvas,
            Path()..addOval(
              Rect.fromCircle(
                center: Offset(x + w / 2, base - w / 2),
                radius: w / 2,
              ),
            ),
            ink,
            c,
            focused: focused,
            flat: flat,
          );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ColumnPainter o) =>
      o.c != c ||
      !listEquals(o.values, values) ||
      o.now != now ||
      o.forecast != forecast ||
      o.high != high ||
      !listEquals(o.ticks, ticks) ||
      o.flat != flat ||
      o.round != round ||
      o.rtl != rtl ||
      o.picked != picked ||
      o.focused != focused;
}

/// A few periods side by side, in a well, each in the text colour; the one that's [now] goes to the pigment, with a dashed open cap for where it's heading.
/// Gridlines stand on round steps from zero, each labelled beside the plot, and a key under it says what the pigment
/// column is ([nowLabel]) and what its dashed cap is ([forecastLabel]). In a stretched card the plot fills the well.
///
/// ```dart
/// NeumorphicColumnBars(values: const [23.9, 22.1, 17.8], labels: const ['Mon', 'Tue', 'Wed'], now: 2, nowLabel: 'Today', forecast: 20.6)
/// ```
class NeumorphicColumnBars extends StatelessWidget {
  /// Creates a [NeumorphicColumnBars].
  const NeumorphicColumnBars({
    super.key,
    this.style,
    required this.values,
    this.labels = const [],
    this.now,
    this.forecast,
    this.nowLabel,
    this.forecastLabel,
    this.format,
    this.semanticLabel,
    this.semanticSummary,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert((now ?? 0) >= 0);

  /// The height of each column in data units.
  final List<double> values;

  /// Labels corresponding to the columns.
  final List<String> labels;

  /// The index of the column emphasized as current.
  final int? now;

  /// An optional forecast cap above the current column.
  final double? forecast;

  /// What the pigment column is, in the key: 'Today'. Null says the localized 'Now'.
  final String? nowLabel;

  /// What the dashed cap is, in the key. Null says the localized 'Forecast'.
  final String? forecastLabel;

  /// A gridline's label and a value's words; null writes the number in the locale's digits.
  final String Function(double value)? format;

  /// The chart's name for a screen reader, and what its values are of.
  ///
  /// The chart is one tab stop: a pointer over a column, a finger, or the arrow keys pick a column, which rises and
  /// whose value shows over the plot; a screen reader hears each column's label and value.
  final String? semanticLabel;

  /// What a screen reader hears after the name; null says which column is now and its forecast.
  final String? semanticSummary;

  /// Whether a disclosure under the chart shows its values as a table. A
  /// screen reader's "Show data table" opens the table either way.
  final bool showTableToggle;

  /// The table's first column header (the labels); null leaves it blank.
  final String? labelHeader;

  /// The part's own style, over the theme's [NeumorphicThemeData.chartStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The values' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _columns(context),
  );

  Widget _columns(BuildContext context) {
    final words = NeumorphicLocalizations.of(context);
    if (values.isEmpty) {
      return NeumorphicEmptyState(title: Text(words.nothingToShow));
    }
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    // About four round steps from zero over the tallest column or cap; the top gridline is the scale's top. Nothing
    // above zero (an empty week) still stands on round steps, one unit tall as the line and bar charts give it,
    // never a scale squeezed onto zero whose every gridline reads 0.
    final most = [...values, ?forecast].fold<double>(0, math.max);
    final top = most > 0 ? most : 1.0;
    final step = neumorphicRoundStep(top / 4);
    final count = math.max(1, (top / step - 1e-9).ceil());
    final high = count * step;
    final ticks = [for (var i = 0; i <= count; i++) i * step];
    // As many decimals as the step has: a quarter step reads 0.25, never 0.3.
    var decimals = 0;
    while (decimals < 6 &&
        ((step * math.pow(10, decimals)) -
                    (step * math.pow(10, decimals)).roundToDouble())
                .abs() >
            1e-6) {
      decimals++;
    }
    String fmt(double v) =>
        format?.call(v) ??
        words.formatNumber(v, maximumFractionDigits: decimals);
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    // The chart's well takes the style's face (fill, rim, corners, room, relief); the chart keeps its sizes and words.
    final well = neumorphicSurfaceStyle([style, t.chartStyle]);
    final tickStyle = t.textTheme.micro.tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final scaler = MediaQuery.textScalerOf(context);
    var gutter = 0.0, tickHeight = 0.0;
    for (final v in ticks) {
      final painter = TextPainter(
        text: TextSpan(text: fmt(v), style: tickStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      gutter = math.max(gutter, painter.width);
      tickHeight = math.max(tickHeight, painter.height);
      painter.dispose();
    }
    gutter = gutter.ceilToDouble();
    const gap = 8.0;
    final shown = now != null && now! >= 0 && now! < values.length;
    // ui_core's chart picks a column (RawChart: a pointer, a finger, the arrow keys) and says its label and value;
    // the look draws the columns, raises the picked one and shows its value over the plot.
    final raw = RawWidgetsLocalizations.of(context);
    // A value as it is said and shown when picked: [format], or the number whole in the reader's digits (a gridline's
    // steps would round 6.5 to 7).
    const plain = RawChartValueFormat();
    String said(double v) => format?.call(v) ?? plain.format(v, raw);
    final categories = [
      for (var i = 0; i < values.length; i++)
        i < labels.length ? labels[i] : raw.formatDecimal(i + 1),
    ];
    final data = [
      RawChartSeries(
        label: semanticLabel ?? raw.chartValueHeader,
        points: [
          for (final (i, v) in values.indexed)
            RawChartPoint(i.toDouble(), v.isFinite ? v : null),
        ],
      ),
    ];
    final gist = [
      if (shown) '${nowLabel ?? words.now} ${categories[now!]}',
      if (shown && forecast != null && forecast! > values[now!])
        '${forecastLabel ?? words.forecast} ${said(forecast!)}',
    ].join(raw.listSeparator);
    final summary = semanticSummary ?? (gist.isEmpty ? null : gist);
    // As wide as the look's other charts (680): at 520 its well stopped short of theirs, a ragged edge down the column.
    Widget chartOf(VoidCallback showTable) => neumorphicSized(
      look,
      NeumorphicFill(
        maxWidth: neumorphicMostWidth(look, 680),
        alignment: AlignmentDirectional.topStart,
        child: NeumorphicColumn(
          children: [
            NeumorphicGrow(
              child: NeumorphicWell(
                style: well,
                // The top label stands centred on its gridline: half a line of room over the plot.
                padding: EdgeInsets.fromLTRB(
                  8,
                  math.max(12, tickHeight / 2 + 4),
                  8,
                  // The zero's label stands half under the base: room for it, as above the top tick.
                  math.max(10, tickHeight / 2 + 4),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  // The week reads in the page's direction: right to left, its first day and the scale stand at the right,
                  // as the days under it and the page's own drawings do.
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final width = math.max(0.0, box.maxWidth - gutter - gap);
                      final fit = width * 150 / 280;
                      // A well stretched taller (a tall card) is filled: the scale stretches, the columns grow.
                      final height = box.hasBoundedHeight
                          ? math.max(fit, box.maxHeight)
                          : fit;
                      final unit = width / 280;
                      final base = unit > 0
                          ? _columnFoot(height / unit)
                          : _columnBase;
                      double y(double v) =>
                          (base -
                              (high <= 0 ? 0 : v / high) *
                                  (base - _columnTop)) *
                          unit;
                      return SizedBox(
                        height: height,
                        child: Row(
                          children: [
                            neumorphicOwnSize(
                              width: gutter,
                              height: height,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  for (final v in ticks)
                                    PositionedDirectional(
                                      end: 0,
                                      top: y(v) - tickHeight / 2,
                                      child: ExcludeSemantics(
                                        child: Text(fmt(v), style: tickStyle),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: gap),
                            neumorphicOwnSize(
                              width: width,
                              height: height,
                              // A column is a band of the plot, as the painter lays them out: the band under a
                              // pointer picks it.
                              child: RawChart(
                                onShowTable: showTable,
                                semanticLabel: semanticLabel ?? '',
                                semanticSummary: summary,
                                series: data,
                                xAxis: RawChartXAxis.band,
                                categories: categories,
                                formatY: said,
                                builder: (context, chart) {
                                  final focused = chart.states.contains(
                                    WidgetState.focused,
                                  );
                                  final at = chart.active?.index;
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned.fill(
                                        child: CustomPaint(
                                          painter: _ColumnPainter(
                                            c,
                                            values,
                                            now,
                                            forecast,
                                            high: high,
                                            ticks: ticks,
                                            flat: NeumorphicFlatScope.of(
                                              context,
                                            ),
                                            round: true,
                                            rtl:
                                                Directionality.of(context) ==
                                                TextDirection.rtl,
                                            // Before the first arrow, the keys' place: the first column.
                                            picked: at ?? (focused ? 0 : null),
                                            focused: focused,
                                          ),
                                        ),
                                      ),
                                      if (at != null && at < values.length)
                                        _readout(
                                          context,
                                          (at + .5) / values.length,
                                          '${categories[at]}\n${said(values[at])}',
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (labels.isNotEmpty) ...[
              const SizedBox(height: 16),
              // The chart says its labels itself, as its columns are stepped through.
              ExcludeSemantics(
                child: Padding(
                  // Under the plot: past the well's padding, the gutter and its gap.
                  padding: EdgeInsetsDirectional.only(
                    start: 8 + gutter + gap,
                    end: 8,
                  ),
                  child: NeumorphicAxisLabels(
                    labels: labels,
                    middle: (width, i) {
                      final at = (i + .5) / labels.length;
                      return width *
                          (Directionality.of(context) == TextDirection.rtl
                              ? 1 - at
                              : at);
                    },
                    slot: (width) => width / labels.length,
                    style: t.textTheme.micro
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor),
                    now: now,
                    nowStyle: t.textTheme.micro
                        .merge(look.textStyle)
                        .copyWith(
                          color: c.pigmentText,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
            ],
            // The key: what the pigment column is, and its dashed cap. On the chart's edge, as every chart's key stands,
            // a line under the days: past the gutter it would stand 34 in, pressed to the days' labels.
            if (shown)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: NeumorphicLegend(style: style, [
                  NeumorphicLegendItem(
                    nowLabel ?? words.now,
                    kind: NeumorphicLegendSwatch.live,
                  ),
                  if (forecast != null && forecast! > values[now!])
                    NeumorphicLegendItem(
                      forecastLabel ?? words.forecast,
                      kind: NeumorphicLegendSwatch.line,
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
    return NeumorphicChartWithTable(
      grow: true,
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: RawChartXAxis.band,
        categories: categories,
        formatY: said,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel ?? '',
        cellBuilder: neumorphicChartTableCell,
      ),
      chart: chartOf,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(
        IterableProperty<String>(
          'labels',
          labels,
          defaultValue: const <String>[],
        ),
      )
      ..add(IntProperty('now', now, defaultValue: null))
      ..add(DoubleProperty('forecast', forecast, defaultValue: null))
      ..add(StringProperty('nowLabel', nowLabel, defaultValue: null))
      ..add(StringProperty('forecastLabel', forecastLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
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

class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.c,
    required this.flat,
    required this.readings,
    required this.steps,
    required this.now,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    required this.ticks,
    this.rtl = false,
    this.picked,
    this.focused = false,
  });
  final NeumorphicColors c;
  final bool flat;

  /// Whether the day runs right to left, its start at the right.
  final bool rtl;

  /// The point picked, or the keys' place (x, y): a knob raised on the curve.
  final (double, double)? picked;

  /// Whether the keys are on the chart: the picked knob risen higher.
  final bool focused;
  final List<(double, double)> readings, steps;
  final double? now;
  final double xMin, xMax, yMin, yMax;
  final List<double> ticks;
  double _x(double v) => (v - xMin) / (xMax - xMin) * 480;
  double _y(double v) => 242 - (v - yMin) / (yMax - yMin) * 240;
  @override
  void paint(Canvas canvas, Size s) {
    canvas.save();
    canvas.scale(s.width / 480, s.height / 256);
    if (rtl) {
      canvas
        ..translate(480, 0)
        ..scale(-1, 1);
    }
    for (final t in ticks) {
      final y = _y(t);
      canvas.drawLine(
        Offset(0, y),
        Offset(480, y),
        neumorphicStrokePaint(flat ? c.quiet : c.crease, 1, round: false),
      );
    }
    if (readings.length > 1) {
      final pts = [for (final r in readings) Offset(_x(r.$1), _y(r.$2))];
      final line = neumorphicMonotonePath(pts);
      final area = Path.from(line)
        ..lineTo(pts.last.dx, 248)
        ..lineTo(pts.first.dx, 248)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..isAntiAlias = true
          ..shader = neumorphicLinearGradient(
            const Rect.fromLTWH(0, 0, 480, 248),
            180,
            [c.area, c.area.withValues(alpha: 0)],
          ),
      );
      _steps(canvas);
      canvas.drawPath(line, neumorphicStrokePaint(c.text, 2.4));
    } else {
      _steps(canvas);
    }
    final mark = picked;
    final nowAt = now != null && readings.isNotEmpty ? readings.last : null;
    if (nowAt != null && nowAt != mark) {
      final at = Offset(_x(nowAt.$1), _y(nowAt.$2));
      canvas.drawCircle(at, 5.5, neumorphicFillPaint(c.pigment));
      canvas.drawCircle(at, 5.5, neumorphicStrokePaint(c.surfaceStart, 2.5));
    }
    if (mark != null) {
      // The point picked raised out of the wall as a knob on the curve; now's own in the pigment.
      _raisePicked(
        canvas,
        Path()..addOval(
          Rect.fromCircle(center: Offset(_x(mark.$1), _y(mark.$2)), radius: 6),
        ),
        mark == nowAt ? c.pigment : c.text,
        c,
        focused: focused,
        flat: flat,
      );
    }
    canvas.restore();
  }

  void _steps(Canvas canvas) {
    if (steps.isEmpty) return;
    final nx = now == null ? 480.0 : _x(now!);
    final past = Path(), future = Path();
    var pastOn = false, futureOn = false;
    double? pastY;
    for (var i = 0; i < steps.length - 1; i++) {
      final x0 = _x(steps[i].$1), x1 = _x(steps[i + 1].$1);
      final y = _y(steps[i].$2);
      if (x0 < nx) {
        final end = math.min(x1, nx);
        pastOn ? past.lineTo(x0, y) : past.moveTo(x0, y);
        past.lineTo(end, y);
        pastOn = true;
        pastY = y;
      }
      if (x1 > nx) {
        final begin = math.max(x0, nx);
        if (futureOn) {
          future.lineTo(begin, y);
        } else {
          // The future starts where the past stopped: a step at now rises from the past's level (dashed, to come),
          // else the set line read as two broken lines.
          future.moveTo(begin, pastY ?? y);
          future.lineTo(begin, y);
        }
        future.lineTo(x1, y);
        futureOn = true;
      }
    }
    canvas.drawPath(past, neumorphicStrokePaint(c.pigment, 2, round: false));
    canvas.drawPath(
      neumorphicDashed(future, 4, 5),
      neumorphicStrokePaint(c.pigment.withValues(alpha: .8), 2, round: false),
    );
  }

  @override
  bool shouldRepaint(_StepPainter o) =>
      o.c != c ||
      o.flat != flat ||
      !listEquals(o.readings, readings) ||
      !listEquals(o.steps, steps) ||
      o.xMin != xMin ||
      o.xMax != xMax ||
      o.yMin != yMin ||
      o.yMax != yMax ||
      !listEquals(o.ticks, ticks) ||
      o.now != now ||
      o.rtl != rtl ||
      o.picked != picked ||
      o.focused != focused;
}

/// A reading over a day against what was set: the reading a curve in the text colour that never overshoots a point, the set point a stepped line in the
/// pigment, solid to now and dashed after. Use it where a target moves in steps.
///
/// ```dart
/// NeumorphicStepLine(readings: const [(0, 18.6), (12, 17.6), (20, 21)], steps: const [(0, 17), (6.5, 20.5), (24, 17)], now: 20, xMax: 24, yMin: 16, yMax: 22, yTicks: const [17, 19, 21], yLabel: '°', xLabels: const [(0, '00'), (12, '12'), (24, '24')])
/// ```
class NeumorphicStepLine extends StatelessWidget {
  /// Creates a [NeumorphicStepLine].
  const NeumorphicStepLine({
    super.key,
    this.style,
    required this.readings,
    this.steps = const [],
    this.now,
    this.xMin = 0,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    this.yTicks = const [],
    this.yLabel = '',
    this.xLabels = const [],
    this.formatX,
    this.keys = const [],
    this.note,
    this.semanticLabel,
    this.semanticSummary,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(xMin <= xMax),
       assert(yMin <= yMax);

  /// Ordered x/y observations drawn as the continuous trace.
  final List<(double, double)> readings;

  /// Ordered x/y values drawn as a stepped target line.
  final List<(double, double)> steps;

  /// The current x position, or null to omit its marker.
  final double? now;

  /// The lower bound of the horizontal scale.
  final double xMin;

  /// The upper bound of the horizontal scale.
  final double xMax;

  /// The lower bound of the vertical scale.
  final double yMin;

  /// The upper bound of the vertical scale.
  final double yMax;

  /// The values labelled on the vertical axis.
  final List<double> yTicks;

  /// What follows each y figure: a unit, as written (`'°'`; a unit word brings its own space, `' kW'`).
  final String yLabel;

  /// Horizontal positions paired with their displayed labels.
  final List<(double, String)> xLabels;

  /// A reading's time as its readout shows it, a screen reader says it and
  /// the table lists it ("04:00"); null: its x label, or the number.
  final String Function(double x)? formatX;

  /// The legend entries for the plotted series.
  final List<NeumorphicLegendItem> keys;

  /// Supporting text displayed with the primary content.
  final String? note;

  /// The chart's name for a screen reader; null: its keys' words.
  ///
  /// The chart is one tab stop: a pointer along the plot, a finger, or the arrow keys pick a reading, raised as a knob
  /// on the curve with its value and the set point's over the plot; a screen reader hears each.
  final String? semanticLabel;

  /// What a screen reader hears after the name; null: the [note].
  final String? semanticSummary;

  /// Whether a disclosure under the chart shows its readings as a table. A
  /// screen reader's "Show data table" opens the table either way.
  final bool showTableToggle;

  /// The table's first column header (the x values); null leaves it blank.
  final String? labelHeader;

  /// The part's own style, over the theme's [NeumorphicThemeData.chartStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty && steps.isEmpty) {
      return NeumorphicEmptyState(
        title: Text(NeumorphicLocalizations.of(context).nothingToShow),
      );
    }
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    // The chart's well takes the style's face (fill, rim, corners, room, relief); the chart keeps its sizes and words.
    final well = neumorphicSurfaceStyle([style, t.chartStyle]);
    final tick = t.textTheme.micro.tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final span = xMax > xMin ? xMax - xMin : 1;
    final ySpan = yMax > yMin ? yMax - yMin : 1;
    // ui_core's chart picks a reading (RawChart: a pointer along the plot, a finger, the arrow keys) and says it with
    // the set point there; the look draws the day, raises the picked reading and shows its values over the plot.
    final raw = RawWidgetsLocalizations.of(context);
    final words = NeumorphicLocalizations.of(context);
    String fmtY(double v) =>
        '${words.formatNumber(v, maximumFractionDigits: 2)}$yLabel';
    String xName(double x) {
      if (formatX case final format?) return format(x);
      for (final (at, text) in xLabels) {
        if ((at - x).abs() < 1e-9) return text;
      }
      return words.formatNumber(x, maximumFractionDigits: 2);
    }

    // The set point at [x]: the last step at or before it.
    double? setAt(double x) {
      double? y;
      for (final (at, value) in steps) {
        if (at > x + 1e-9) break;
        y = value;
      }
      return y;
    }

    final points = readings.isNotEmpty ? readings : steps;
    final data = [
      if (readings.isNotEmpty)
        RawChartSeries(
          label: keys.isNotEmpty ? keys[0].label : raw.chartValueHeader,
          points: [for (final (x, y) in readings) RawChartPoint(x, y)],
        ),
      if (steps.isNotEmpty)
        RawChartSeries(
          label: keys.length > (readings.isEmpty ? 0 : 1)
              ? keys[readings.isEmpty ? 0 : 1].label
              : raw.chartValueHeader,
          points: [for (final (x, _) in points) RawChartPoint(x, setAt(x))],
        ),
    ];
    final name =
        semanticLabel ??
        [for (final k in keys) k.label].join(raw.listSeparator);
    String readAt(int i) => [
      xName(points[i].$1),
      for (final s in data)
        if (s.points[i].y case final double y) '${s.label} ${fmtY(y)}',
    ].join('\n');
    Widget chartOf(VoidCallback showTable) => neumorphicSized(
      look,
      NeumorphicFill(
        maxWidth: neumorphicMostWidth(look, 680),
        alignment: AlignmentDirectional.topStart,
        child: NeumorphicColumn(
          children: [
            NeumorphicWell(
              style: well,
              padding: const EdgeInsetsDirectional.fromSTEB(38, 18, 14, 12),
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  final h = w * 256 / 480;
                  // ui_core's x scale runs from the first point to the last: the room either side is the day's
                  // before and after them, so a point stands where the painter draws it.
                  final room = points.length > 1
                      ? EdgeInsetsDirectional.only(
                          start: (points.first.$1 - xMin) / span * w,
                          end: math.max(
                            0,
                            (xMin + span - points.last.$1) / span * w,
                          ),
                        )
                      : EdgeInsetsDirectional.zero;
                  return SizedBox.fromSize(
                    size: Size(w, h),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RawChart(
                            onShowTable: showTable,
                            semanticLabel: name,
                            semanticSummary: semanticSummary ?? note,
                            series: data,
                            padding: room,
                            yIncludesZero: false,
                            formatX: xName,
                            formatY: fmtY,
                            builder: (context, chart) {
                              final focused = chart.states.contains(
                                WidgetState.focused,
                              );
                              final at = chart.active?.index;
                              // Before the first arrow, the keys' place: the first reading.
                              final lit = at ?? (focused ? 0 : null);
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _StepPainter(
                                        c: t.colors,
                                        flat: NeumorphicFlatScope.of(context),
                                        readings: readings,
                                        steps: steps,
                                        now: now,
                                        xMin: xMin,
                                        xMax: xMin + span,
                                        yMin: yMin,
                                        yMax: yMin + ySpan,
                                        ticks: yTicks,
                                        rtl:
                                            Directionality.of(context) ==
                                            TextDirection.rtl,
                                        picked:
                                            lit != null &&
                                                lit < points.length &&
                                                readings.isNotEmpty
                                            ? points[lit]
                                            : null,
                                        focused: focused,
                                      ),
                                    ),
                                  ),
                                  if (at != null && at < points.length)
                                    _readout(
                                      context,
                                      ((points[at].$1 - xMin) / span).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      readAt(at),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                        for (final v in yTicks)
                          PositionedDirectional(
                            start: -30,
                            top: (242 - (v - yMin) / ySpan * 240) * h / 256,
                            // Centred on its gridline by its own height, at any text size (a fixed 8 left
                            // twice-size labels hanging under their lines).
                            child: FractionalTranslation(
                              translation: const Offset(0, -.5),
                              child: ExcludeSemantics(
                                child: Text(
                                  '${words.formatNumber(v, maximumFractionDigits: 6)}$yLabel',
                                  maxLines: 1,
                                  style: tick,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // The chart says its readings' times itself, as they are stepped through.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(38, 0, 14, 0),
                child: _Xaxis(
                  words: look.textStyle,
                  ink: look.foregroundColor,
                  labels: {for (final e in xLabels) (e.$1 - xMin) / span: e.$2},
                ),
              ),
            ),
            if (keys.isNotEmpty || note != null) ...[
              const SizedBox(height: 18),
              NeumorphicLegend(keys, note: note, style: style),
            ],
          ],
        ),
      ),
    );
    return NeumorphicChartWithTable(
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        formatX: xName,
        formatY: fmtY,
        xHeader: labelHeader ?? '',
        semanticLabel: name,
        cellBuilder: neumorphicChartTableCell,
      ),
      chart: chartOf,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<(double, double)>('readings', readings))
      ..add(
        IterableProperty<(double, double)>(
          'steps',
          steps,
          defaultValue: const <(double, double)>[],
        ),
      )
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(DoubleProperty('xMin', xMin, defaultValue: 0))
      ..add(DoubleProperty('xMax', xMax))
      ..add(DoubleProperty('yMin', yMin))
      ..add(DoubleProperty('yMax', yMax))
      ..add(
        IterableProperty<double>(
          'yTicks',
          yTicks,
          defaultValue: const <double>[],
        ),
      )
      ..add(StringProperty('yLabel', yLabel, defaultValue: ''))
      ..add(
        IterableProperty<(double, String)>(
          'xLabels',
          xLabels,
          defaultValue: const <(double, String)>[],
        ),
      )
      ..add(
        IterableProperty<NeumorphicLegendItem>(
          'keys',
          keys,
          defaultValue: const <NeumorphicLegendItem>[],
        ),
      )
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(ObjectFlagProperty<String Function(double)>.has('formatX', formatX))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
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

/// One line of a [NeumorphicShareBars].
class NeumorphicShare {
  /// Creates a [NeumorphicShare].
  const NeumorphicShare(this.label, this.figure, this.share);

  /// The text identifying this item or control.
  final String label;

  /// The formatted value to display.
  final String figure;

  /// 0 to 1, of the whole.
  final double share;
}

/// How a total splits: a word and its figure over a groove with a bar in the text colour. Longest first. No pigment: these are shares, not live.
///
/// ```dart
/// NeumorphicShareBars(rows: const [NeumorphicShare('A kind', '9.4', .53), NeumorphicShare('Another', '3.1', .17)])
/// ```
class NeumorphicShareBars extends StatelessWidget {
  /// Creates a [NeumorphicShareBars].
  const NeumorphicShareBars({
    super.key,
    this.style,
    required this.rows,
    this.title,
    this.semanticLabel,
    this.semanticSummary,
    this.interaction = RawChartInteraction.tapOnly,
  });

  /// The shares, in display order.
  final List<NeumorphicShare> rows;

  /// A small head over them.
  final String? title;

  /// The rows' name for a screen reader; null: the [title].
  ///
  /// The rows are one tab stop: a pointer over a row, a tap, or the Up and Down keys pick a row, whose bar rises; a
  /// screen reader hears each row's word, figure and share.
  final String? semanticLabel;

  /// What a screen reader hears after the name: the whole they split.
  final String? semanticSummary;

  /// What a pointer does on the rows: by default a tap picks a row and a drag
  /// scrolls the page they stand in.
  final RawChartInteraction interaction;

  /// The part's own style, over the theme's [NeumorphicThemeData.chartStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return NeumorphicEmptyState(
        title: Text(NeumorphicLocalizations.of(context).nothingToShow),
      );
    }
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final flat = NeumorphicFlatScope.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    final groove = neumorphicSizeOf(look, const Size(double.infinity, 10));
    final border = neumorphicCut(context, look, t.shapes.capsule);
    final relief = neumorphicElevation(t, look);
    final side =
        look.side ?? (t.highContrast ? BorderSide(color: c.quiet) : null);
    final bar = look.backgroundColor ?? _barInk(c);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The share's fill in a groove of [s], from the reading start.
    Rect fillOf(Size s, double share) {
      final w = s.width * share.clamp(0, 1);
      return rtl
          ? Rect.fromLTRB(s.width - w, 0, s.width, s.height)
          : Rect.fromLTRB(0, 0, w, s.height);
    }

    Widget barOf(NeumorphicShare r) => neumorphicPaint(
      groove.width.isFinite ? groove.width : null,
      groove.height,
      (c, flat, r.share, border, relief, side, bar, rtl),
      (canvas, s) {
        final track = Offset.zero & s;
        neumorphicPaintPressed(
          canvas,
          border.getOuterPath(track),
          c,
          light: (const Offset(-3, -3), 7),
          dark: (const Offset(3, 3), 7),
          flat: flat,
          elevation: relief,
        );
        if (side != null) {
          border.copyWith(side: side).paint(canvas, track);
        }
        final fill = fillOf(s, r.share);
        if (fill.width > 0) {
          canvas.drawPath(
            border.getOuterPath(fill),
            Paint()
              ..isAntiAlias = true
              ..color = bar,
          );
        }
      },
    );
    const gap = 12.0;
    final list = NeumorphicColumn(
      gap: gap,
      children: [
        for (final r in rows)
          NeumorphicColumn(
            gap: 6,
            children: [
              NeumorphicSplit(
                gap: 12,
                start: Text(
                  r.label,
                  style: t.textTheme.caption
                      .copyWith(fontWeight: FontWeight.w600)
                      .merge(look.textStyle)
                      .copyWith(color: look.foregroundColor),
                ),
                end: Text(
                  r.figure,
                  textAlign: TextAlign.end,
                  style: t.textTheme.caption
                      .copyWith(fontWeight: FontWeight.w700, color: c.text)
                      .tabular
                      .merge(look.textStyle)
                      .copyWith(color: look.foregroundColor),
                ),
              ),
              barOf(r),
            ],
          ),
      ],
    );
    // ui_core's rows chart picks a row (RawChart with its bars as rows: a pointer, a tap, Up and Down) and says its
    // word, figure and share. The rows stand under it as they read; over them it raises the picked row's bar out of
    // its groove (deeper while the keys are on it), each row a band of the rows' height.
    return NeumorphicColumn(
      gap: gap,
      children: [
        if (title != null) NeumorphicSubHead(title: Text(title!), style: style),
        Stack(
          children: [
            ExcludeSemantics(child: list),
            Positioned.fill(
              child: RawChart(
                semanticLabel: semanticLabel ?? title ?? '',
                semanticSummary: semanticSummary,
                series: [
                  RawChartSeries(
                    label: words.chartShareHeader,
                    points: [
                      for (final (i, r) in rows.indexed)
                        RawChartPoint(i.toDouble(), r.share),
                    ],
                  ),
                ],
                xAxis: RawChartXAxis.band,
                categories: [
                  for (final r in rows)
                    '${r.label}${words.listSeparator}${r.figure}',
                ],
                direction: Axis.vertical,
                interaction: interaction,
                formatY: words.formatPercent,
                builder: (context, chart) {
                  final focused = chart.states.contains(WidgetState.focused);
                  // Before the first arrow, the keys' place: the first row.
                  final lit = chart.active?.index ?? (focused ? 0 : null);
                  if (lit == null || lit >= rows.length) {
                    return const SizedBox.expand();
                  }
                  final row =
                      (chart.size.height - gap * (rows.length - 1)) /
                      rows.length;
                  final share = rows[lit].share;
                  return Stack(
                    children: [
                      PositionedDirectional(
                        start: 0,
                        top: lit * (row + gap) + row - groove.height,
                        child: neumorphicPaint(
                          groove.width.isFinite
                              ? groove.width
                              : chart.size.width,
                          groove.height,
                          (c, flat, share, border, bar, rtl, focused),
                          (canvas, s) {
                            final fill = fillOf(s, share);
                            if (fill.width <= 0) return;
                            neumorphicChartRaised(
                              canvas,
                              border.getOuterPath(fill),
                              neumorphicPickedInk(c, bar),
                              c,
                              lifted: true,
                              risen: focused,
                              flat: flat,
                              rtl: rtl,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<NeumorphicShare>('rows', rows))
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapOnly,
        ),
      );
  }
}
