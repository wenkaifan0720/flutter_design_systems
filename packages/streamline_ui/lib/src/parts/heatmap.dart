import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import 'chart_marks.dart';
import 'common.dart';

/// A picked cell of a [StreamlineHeatmap]: its row and its column.
///
/// {@category Charts}
typedef StreamlineHeatmapCell = RawHeatmapCell;

const int _steps = 5;

/// Values by row and column, as small panes of glass in slots cut in an
/// instrument's card: the stronger a value, the stronger its glass, in five
/// steps.
///
/// A zero leaves its slot empty; a missing value leaves the card uncut. A
/// pointer, a finger or the arrow keys light the lamp behind one pane, and a
/// tag reads its value. The scale is printed under the card.
///
/// ```dart
/// StreamlineHeatmap(
///   semanticLabel: 'Departures by hour',
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['6', '7', '8', '9'],
///   values: const [
///     [0, 4, 9, 6],
///     [2, 5, 11, 7],
///   ],
/// )
/// ```
///
/// {@category Charts}
class StreamlineHeatmap extends StatelessWidget {
  /// A heatmap of [values], a row for each of [rowLabels].
  const StreamlineHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.formatValue,
    this.semanticSummary,
    this.onActiveCellChanged,
    this.emptyLabel,
  });

  /// The values, by row, then column; null where one is missing.
  final List<List<double?>> values;

  /// The rows' names.
  final List<String> rowLabels;

  /// The columns' names; where they stand too close, every other is printed,
  /// or every third.
  final List<String> columnLabels;

  /// What a screen reader calls the chart.
  final String semanticLabel;

  /// The value of the palest glass; the least of [values] when null.
  final double? min;

  /// The value of the strongest glass; the greatest of [values] when null.
  final double? max;

  /// Writes a value.
  final String Function(double value)? formatValue;

  /// A sentence on what the data shows, for a screen reader; one from the
  /// data when null.
  final String? semanticSummary;

  /// Called with the picked cell, or null.
  final ValueChanged<StreamlineHeatmapCell?>? onActiveCellChanged;

  /// The words on a card with no values; the reader's words for "No results"
  /// when null.
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = Seated.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = chartLabels(context, m);
    final line = labels.fontSize! * 1.2;
    final known = [for (final row in values) ...row.nonNulls];
    final columns = values.fold(0, (n, row) => math.max(n, row.length));
    String written(double v) => formatValue?.call(v) ?? l.formatDecimal(v);
    var start = 0.0;
    for (final label in rowLabels) {
      final p = setWords(label, labels, direction);
      start = math.max(start, p.width);
      p.dispose();
    }
    final room = EdgeInsetsDirectional.fromSTEB(
      14 + start + 9,
      14,
      14,
      12 + line + 8,
    ).resolve(direction);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final across = constraints.maxWidth - room.horizontal;
            final cell = (columns == 0 ? 0.0 : across / columns).clamp(
              math.max(20.0, line + 3),
              math.max(34.0, line + 3),
            );
            return SizedBox(
              height: room.vertical + math.max(1, values.length) * cell,
              child: RawHeatmap(
                values: values,
                rowLabels: rowLabels,
                columnLabels: columnLabels,
                semanticLabel: semanticLabel,
                semanticSummary: semanticSummary,
                min: min,
                max: max,
                formatValue: formatValue,
                onActiveCellChanged: onActiveCellChanged,
                padding: room,
                builder: (context, d) {
                  // Only a cell with a value is ever picked.
                  final a = d.active;
                  final value = a == null ? null : d.valueAt(a);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: MetalPart(
                          states: d.states,
                          paint: (c, s, v) => chartWindow(
                            c,
                            m,
                            rr(Offset.zero & s, m.theme.shapes.field),
                            v,
                            seated,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _Panes(
                              m,
                              d,
                              labels: labels,
                              rows: rowLabels,
                              columns: columnLabels,
                            ),
                          ),
                        ),
                      ),
                      if (a != null && value != null)
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _LitPane(m, d, a, _stepOf(d, value)),
                            ),
                          ),
                        ),
                      if (known.isEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Center(
                              child: Text(
                                emptyLabel ?? l.noResultsLabel,
                                style: m.theme.textTheme.small,
                              ),
                            ),
                          ),
                        ),
                      if (a != null && value != null)
                        Positioned.fill(
                          child: CustomSingleChildLayout(
                            delegate: _TagLayout(
                              d.cellRect(a),
                              d.activeBy == PointerDeviceKind.touch ? 34 : 8,
                            ),
                            child: ChartTag(
                              title: [
                                rowLabels.elementAtOrNull(a.row),
                                columnLabels.elementAtOrNull(a.column),
                              ].nonNulls.join(l.listSeparator),
                              rows: [
                                (
                                  _PaneSample(_stepOf(d, value)),
                                  null,
                                  written(value),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
        if (known.isNotEmpty) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _Scale(
              least: written(min ?? known.reduce(math.min)),
              most: written(max ?? known.reduce(math.max)),
              fromZero: (min ?? known.reduce(math.min)) == 0,
            ),
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', rowLabels.length))
      ..add(IntProperty('columns', columnLabels.length))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

// The strength of [value]'s glass, from 0; -1 where a zero leaves its slot
// empty.
int _stepOf(RawHeatmapDetails d, double value) {
  if (value == 0 && d.min >= 0) return -1;
  return ((d.fractionOf(value) * _steps).ceil() - 1).clamp(0, _steps - 1);
}

// The slot of the cell at [r]: clear of its neighbours.
RRect _slotIn(Rect r) {
  final apart = (r.shortestSide * 0.07).clamp(0.5, 1.6);
  final at = r.deflate(apart);
  return rr(at, math.min(4, at.shortestSide * 0.22));
}

// Its glass, inside the slot's shade.
RRect _paneIn(RRect slot) => slot.deflate(slot.shortestSide >= 12 ? 1.4 : 0.4);

/// A pane as it stands in its slot: a little round in section, less than a
/// bar's glass is, so its strength is what is seen.
void _pane(Canvas c, RRect r, Color color) => c
  ..drawRRect(r, fill(color))
  ..drawRRect(r, Paint()..shader = _section.createShader(r.outerRect));

const LinearGradient _section = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0x0A000000),
    Color(0x0AFFFFFF),
    Color(0x1FFFFFFF),
    Color(0x05FFFFFF),
    Color(0x12000000),
  ],
  stops: [0, 0.18, 0.4, 0.72, 1],
);

/// The card at rest: every slot, every pane and the names. It is painted
/// again only when they change.
class _Panes extends CustomPainter {
  _Panes(
    this.m,
    this.d, {
    required this.labels,
    required this.rows,
    required this.columns,
  });

  final Metal m;
  final RawHeatmapDetails d;
  final TextStyle labels;
  final List<String> rows;
  final List<String> columns;

  @override
  void paint(Canvas c, Size s) {
    // One path for every slot and one for each strength of glass: a year of
    // days is as few draws as a week.
    final slots = Path(), empty = Path(), floors = Path(), all = Path();
    final panes = [for (var i = 0; i < _steps; i++) Path()];
    for (var row = 0; row < d.rows; row++) {
      for (final (column, v) in d.values[row].indexed) {
        if (v == null) continue;
        final slot = _slotIn(d.cellRect(RawHeatmapCell(row, column)));
        slots.addRRect(slot);
        final step = _stepOf(d, v);
        if (step < 0) {
          empty.addRRect(slot);
          floors.addRRect(
            RRect.fromLTRBR(
              slot.left + 0.6,
              slot.top + 1.4,
              slot.right - 0.6,
              slot.bottom - 0.4,
              Radius.circular(math.max(0, slot.tlRadiusX - 0.6)),
            ),
          );
        } else {
          final pane = _paneIn(slot);
          panes[step].addRRect(pane);
          all.addRRect(pane);
        }
      }
    }
    final ground = slotGround(m);
    c
      ..drawPath(
        slots.shift(const Offset(0, 1)),
        fill(m.night ? const Color(0x2EFFFFFF) : const Color(0x99FFFFFF)),
      )
      // Nothing stands in an empty slot: its lip is what shows it is there.
      ..drawPath(
        empty.shift(const Offset(0, 1)),
        fill(m.night ? const Color(0x52FFFFFF) : const Color(0x4DFFFFFF)),
      )
      ..drawPath(slots, fill(darken(ground, m.night ? 0.34 : 0.24)))
      ..drawPath(floors, fill(ground));
    for (final (i, glass) in glassSteps(m, _steps).indexed) {
      c.drawPath(panes[i], fill(glass));
    }
    if (d.rows > 0) {
      // The light across a pane, the same on every row.
      final first = _paneIn(_slotIn(d.cellRect(const RawHeatmapCell(0, 0))));
      final pitch = d.grid.height / d.rows;
      final at = Rect.fromLTWH(0, first.top, 1, pitch);
      final glass = first.height / pitch;
      c.drawPath(
        all,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [..._section.colors, _section.colors.last],
            stops: [for (final k in _section.stops!) k * glass, 1],
            tileMode: TileMode.repeated,
          ).createShader(at),
      );
    }
    _names(c, s);
  }

  void _names(Canvas c, Size s) {
    final rtl = d.textDirection == TextDirection.rtl;
    for (final (row, name) in rows.take(d.rows).indexed) {
      final p = setWords(name, labels, d.textDirection);
      p.paint(
        c,
        Offset(
          rtl ? d.grid.right + 9 : d.grid.left - 9 - p.width,
          d.cellRect(RawHeatmapCell(row, 0)).center.dy - p.height / 2,
        ),
      );
      p.dispose();
    }
    if (d.rows == 0 || d.columns == 0) return;
    final names = [
      for (final name in columns.take(d.columns))
        setWords(name, labels, d.textDirection),
    ];
    // Names closer than a space apart print every other one, or every third.
    final pitch = d.grid.width / d.columns;
    final widest = names.fold(0.0, (w, p) => math.max(w, p.width));
    final every = math.max(1, ((widest + 8) / pitch).ceil());
    for (final (column, p) in names.indexed) {
      final x = d.cellRect(RawHeatmapCell(0, column)).center.dx;
      final left = x - p.width / 2;
      if (column % every == 0 && left >= 4 && left + p.width <= s.width - 4) {
        p.paint(c, Offset(left, d.grid.bottom + 8));
      }
      p.dispose();
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Panes old) =>
      old.m != m ||
      old.d.size != d.size ||
      old.d.grid != d.grid ||
      old.d.textDirection != d.textDirection ||
      old.d.min != d.min ||
      old.d.max != d.max ||
      old.labels != labels ||
      !listEquals(old.rows, rows) ||
      !listEquals(old.columns, columns) ||
      old.d.rows != d.rows ||
      [for (var i = 0; i < d.rows; i++) i]
          .any((i) => !listEquals(old.d.values[i], d.values[i]));
}

/// The picked cell with the lamp behind it on: its glass turns hot at the
/// heart, in a chrome rim, and light spills on the card round it. An empty
/// slot has no glass to light: only its foot warms.
class _LitPane extends CustomPainter {
  _LitPane(this.m, this.d, this.at, this.step);

  final Metal m;
  final RawHeatmapDetails d;
  final RawHeatmapCell at;
  final int step;

  @override
  void paint(Canvas c, Size s) {
    final slot = _slotIn(d.cellRect(at));
    final glass = step < 0 ? slotGround(m) : glassSteps(m, _steps)[step];
    if (step >= 0 && m.effects.lampGlow > 0) {
      c.drawRRect(
        slot.inflate(3),
        Paint()
          ..color = withA(glass, 0.7 * m.effects.lampGlow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    final rim = slot.inflate(1.8);
    final pane = slot.deflate(0.6);
    c
      ..drawRRect(
        rim.shift(const Offset(0, 1.2)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
      )
      ..drawRRect(rim, m.chromePaint(rim.outerRect))
      ..drawRRect(
        rim.deflate(0.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0x80101418),
      );
    if (step < 0) {
      final light = m.night ? m.accent : m.focusLamp;
      c
        ..drawRRect(pane, fill(glass))
        ..drawRRect(
          pane,
          vgrad(
            pane.outerRect,
            [withA(light, 0), withA(light, 0.12), withA(light, 0.6)],
            const [0, 0.5, 1],
          ),
        );
      innerShadowTop(c, pane, 2, const Color(0x40000000));
      return;
    }
    c.drawRRect(
      pane,
      radial(
        pane.center,
        pane.longestSide * 0.62,
        [const Color(0xFFFFF3D6), glass, darken(glass, 0.08)],
        const [0, 0.72, 1],
      ),
    );
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_LitPane old) =>
      old.m != m || old.at != at || old.step != step || old.d != d;
}

/// Stands a cell's tag over it.
class _TagLayout extends SingleChildLayoutDelegate {
  _TagLayout(this.cell, this.gap);

  final Rect cell;
  final double gap;

  static const double _edge = 6;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: math.max(0, constraints.maxWidth - 2 * _edge));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final over = cell.top - gap - child.height;
    return Offset(
      (cell.center.dx - child.width / 2).clamp(
        _edge,
        math.max(_edge, size.width - _edge - child.width),
      ),
      // Over the window's edge for the first rows: never over the cell it
      // reads, nor the names under the cells.
      over,
    );
  }

  @override
  bool shouldRelayout(_TagLayout old) => old.cell != cell || old.gap != gap;
}

/// The scale: an empty slot for zero, then each strength of glass, between
/// the least value and the greatest.
class _Scale extends StatelessWidget {
  const _Scale({
    required this.least,
    required this.most,
    required this.fromZero,
  });

  final String least;
  final String most;
  final bool fromZero;

  @override
  Widget build(BuildContext context) {
    final small = Metal.of(context).theme.textTheme.small;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(least, style: small),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              for (var i = fromZero ? -1 : 0; i < _steps; i++) _PaneSample(i),
            ],
          ),
          Text(most, style: small),
        ],
      ),
    );
  }
}

/// One strength of glass in a scale or a tag; -1, an empty slot.
class _PaneSample extends StatelessWidget {
  const _PaneSample(this.step);

  final int step;

  @override
  Widget build(BuildContext context) => CustomPaint(
    // It grows with the figures beside it.
    size:
        const Size(16, 14) * (MediaQuery.textScalerOf(context).scale(14) / 14),
    painter: _PaneSamplePainter(Metal.of(context), step),
  );
}

class _PaneSamplePainter extends CustomPainter {
  _PaneSamplePainter(this.m, this.step);

  final Metal m;
  final int step;

  @override
  void paint(Canvas c, Size s) {
    final slot = rr(Offset.zero & s, 3);
    glassSlot(c, m, slot);
    if (step >= 0) _pane(c, slot.deflate(1.2), glassSteps(m, _steps)[step]);
  }

  @override
  bool shouldRepaint(_PaneSamplePainter old) => old.m != m || old.step != step;
}
