// Round B charts: a scatter's picking (RawChartPicking.nearest), RawHeatmap
// and RawGauge.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawChartDetails? _chart;
RawHeatmapDetails? _heat;
RawGaugeDetails? _gauge;

const _scatter = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(1.2, 3.1),
      RawChartPoint(2.6, 4.4),
      RawChartPoint(3.3, 2.2),
      RawChartPoint(7.9, 6.0),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [RawChartPoint(2.0, 8.5), RawChartPoint(6.1, 9.2)],
  ),
];

Widget _scatterChart({TextDirection direction = TextDirection.ltr}) => harness(
  Center(
    child: SizedBox(
      width: 400,
      height: 200,
      child: RawChart(
        semanticLabel: 'Weight by height',
        series: _scatter,
        picking: RawChartPicking.nearest,
        yIncludesZero: false,
        builder: (context, d) {
          _chart = d;
          return const SizedBox.expand();
        },
      ),
    ),
  ),
  textDirection: direction,
);

const _week = <List<double?>>[
  [1, 0, 4],
  [2, null, 6],
  [0, 3, 5],
];

Widget _heatmap({
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  List<List<double?>> values = _week,
  VoidCallback? onShowTable,
}) => harness(
  Center(
    child: SizedBox(
      width: 300,
      child: RawHeatmap(
        semanticLabel: 'Commits',
        values: values,
        rowLabels: const ['Mon', 'Tue', 'Wed'],
        columnLabels: const ['9 AM', '10 AM', '11 AM'],
        onShowTable: onShowTable,
        builder: (context, d) {
          _heat = d;
          return Stack(
            children: [
              for (var r = 0; r < d.rows; r++)
                for (var c = 0; c < d.columns; c++)
                  if (d.valueAt(RawHeatmapCell(r, c)) case final v?)
                    Positioned.fromRect(
                      rect: d.cellRect(RawHeatmapCell(r, c)),
                      child: ColoredBox(
                        color: Color.lerp(
                          const Color(0xFFE0F2FE),
                          const Color(0xFF0C4A6E),
                          d.fractionOf(v),
                        )!,
                        child: Text('$v'),
                      ),
                    ),
            ],
          );
        },
      ),
    ),
  ),
  textDirection: direction,
  textScale: textScale,
);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  group('scatter', () {
    testWidgets('a pointer picks the nearest point in both directions', (
      tester,
    ) async {
      await tester.pumpWidget(_scatterChart());
      final origin = tester.getTopLeft(find.byType(RawChart));
      // Near Dogs (2.0, 8.5): along x the nearest is Dogs too, but at the
      // height of Cats' (2.6, 4.4) only the nearest in both picks Cats.
      final cats = _chart!.positionOf(const RawChartPointRef(0, 1));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: origin);
      await gesture.moveTo(origin + cats + const Offset(-6, 3));
      await tester.pump();
      expect(_chart!.active, const RawChartPointRef(0, 1));
      final dogs = _chart!.positionOf(const RawChartPointRef(1, 0));
      await gesture.moveTo(origin + dogs + const Offset(4, -4));
      await tester.pump();
      expect(_chart!.active, const RawChartPointRef(1, 0));
      await gesture.removePointer();
    });

    testWidgets('the x scale is rounded out: no point on the plot\'s edge', (
      tester,
    ) async {
      await tester.pumpWidget(_scatterChart());
      final x = _chart!.x as RawLinearScale;
      expect(x.min, lessThan(1.2));
      expect(x.max, greaterThan(7.9));
      // Round ticks, and clear of the last one a point stands close to.
      expect(_chart!.xTicks.first.value, 1);
      expect(_chart!.xTicks.last.value, 8);
      final plot = _chart!.plotArea;
      for (final (i, s) in _chart!.series.indexed) {
        for (var j = 0; j < s.points.length; j++) {
          expect(
            _chart!.positionOf(RawChartPointRef(i, j)).dx,
            inInclusiveRange(plot.left + 8, plot.right - 8),
          );
        }
      }
    });

    testWidgets('keys: Left and Right along a series, Up and Down to the '
        'next series at the nearest x; said as they go', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_scatterChart());
      Focus.of(tester.element(find.byType(SizedBox).last)).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_chart!.active, const RawChartPointRef(0, 0));
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_chart!.active, const RawChartPointRef(0, 1));
      await _key(tester, LogicalKeyboardKey.arrowUp);
      // Cats at 2.6: Dogs' nearest along x is 2.0.
      expect(_chart!.active, const RawChartPointRef(1, 0));
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_chart!.active, const RawChartPointRef(1, 0));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_chart!.active, const RawChartPointRef(0, 1));
      expect(
        tester.getSemantics(find.byType(RawChart)).value,
        '2.6, Cats: 4.4',
      );
      handle.dispose();
    });

    testWidgets('right to left: the x scale runs from the right', (
      tester,
    ) async {
      await tester.pumpWidget(_scatterChart(direction: TextDirection.rtl));
      final first = _chart!.positionOf(const RawChartPointRef(0, 0));
      final last = _chart!.positionOf(const RawChartPointRef(0, 3));
      expect(first.dx, greaterThan(last.dx));
    });
  });

  group('heatmap', () {
    testWidgets('the cells: the colour scale, rects in reading order, the '
        'summary', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_heatmap());
      expect(_heat!.rows, 3);
      expect(_heat!.columns, 3);
      expect(_heat!.min, 0);
      expect(_heat!.max, 6);
      expect(_heat!.fractionOf(3), 0.5);
      expect(_heat!.cellRect(const RawHeatmapCell(0, 0)).topLeft, Offset.zero);
      expect(
        _heat!.cellRect(const RawHeatmapCell(0, 0)).size,
        const Size(100, 100),
      );
      final node = tester.getSemantics(find.byType(RawHeatmap));
      expect(node.label, 'Commits');
      expect(node.value, '8 points, lowest 0, highest 6');
      handle.dispose();
    });

    testWidgets('keys: arrows a cell at a time passing over a cell with no '
        'value, Home and End the row\'s ends, Control the grid\'s, Escape '
        'lets go', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_heatmap());
      Focus.of(tester.element(find.byType(Stack))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_heat!.active, const RawHeatmapCell(0, 0));
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_heat!.active, const RawHeatmapCell(0, 1));
      // Tue, 10 AM has no value: Down goes on to Wed.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_heat!.active, const RawHeatmapCell(2, 1));
      expect(
        tester.getSemantics(find.byType(RawHeatmap)).value,
        'Wed, 10 AM: 3',
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_heat!.active, const RawHeatmapCell(2, 1));
      await _key(tester, LogicalKeyboardKey.home);
      expect(_heat!.active, const RawHeatmapCell(2, 0));
      await _key(tester, LogicalKeyboardKey.end);
      expect(_heat!.active, const RawHeatmapCell(2, 2));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _key(tester, LogicalKeyboardKey.home);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(_heat!.active, const RawHeatmapCell(0, 0));
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_heat!.active, isNull);
      handle.dispose();
    });

    testWidgets('right to left: the first column at the right, Right goes '
        'back', (tester) async {
      await tester.pumpWidget(_heatmap(direction: TextDirection.rtl));
      expect(_heat!.cellRect(const RawHeatmapCell(0, 0)).left, 200);
      Focus.of(tester.element(find.byType(Stack))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_heat!.active, const RawHeatmapCell(0, 0));
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_heat!.active, const RawHeatmapCell(0, 1));
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_heat!.active, const RawHeatmapCell(0, 0));
    });

    testWidgets('a mouse shows the cell under it, never an empty one; a tap '
        'holds a cell', (tester) async {
      await tester.pumpWidget(_heatmap());
      final origin = tester.getTopLeft(find.byType(RawHeatmap));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: origin);
      await gesture.moveTo(origin + const Offset(250, 150));
      await tester.pump();
      expect(_heat!.active, const RawHeatmapCell(1, 2));
      await gesture.moveTo(origin + const Offset(150, 150));
      await tester.pump();
      expect(_heat!.active, isNull);
      await gesture.removePointer();
      await tester.pump();
      await tester.tapAt(origin + const Offset(50, 250));
      await tester.pump();
      expect(_heat!.active, const RawHeatmapCell(2, 0));
      expect(_heat!.activeBy, PointerDeviceKind.touch);
    });

    testWidgets('a screen reader steps through the cells row by row and is '
        'offered the table', (tester) async {
      final handle = tester.ensureSemantics();
      var tables = 0;
      await tester.pumpWidget(_heatmap(onShowTable: () => tables++));
      final node = tester.getSemantics(find.byType(RawHeatmap));
      final data = node.getSemanticsData();
      expect(data.increasedValue, 'Mon, 9 AM: 1');
      semanticsOwner().performAction(node.id, SemanticsAction.increase);
      await tester.pump();
      expect(_heat!.active, const RawHeatmapCell(0, 0));
      for (var i = 0; i < 4; i++) {
        semanticsOwner().performAction(node.id, SemanticsAction.increase);
        await tester.pump();
      }
      // Tue, 10 AM is passed over.
      expect(_heat!.active, const RawHeatmapCell(1, 2));
      final ids = data.customSemanticsActionIds!;
      semanticsOwner().performAction(
        node.id,
        SemanticsAction.customAction,
        ids.single,
      );
      expect(tables, 1);
      handle.dispose();
    });

    testWidgets('seriesOf feeds a data table: a row per heatmap row', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          RawChartTable(
            xHeader: 'Day',
            xAxis: RawChartXAxis.band,
            categories: const ['Mon', 'Tue', 'Wed'],
            series: RawHeatmap.seriesOf(_week, const [
              '9 AM',
              '10 AM',
              '11 AM',
            ]),
            cellBuilder: (context, cell) => Text(cell.text),
          ),
        ),
      );
      expect(find.text('Tue'), findsOneWidget);
      expect(find.bySemanticsLabel('Empty'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('unbounded height: square cells; 200% text lays out', (
      tester,
    ) async {
      await tester.pumpWidget(_heatmap(textScale: 2));
      expect(tester.getSize(find.byType(RawHeatmap)), const Size(300, 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a picked cell that loses its value lets go', (tester) async {
      await tester.pumpWidget(_heatmap());
      Focus.of(tester.element(find.byType(Stack))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_heat!.active, const RawHeatmapCell(0, 0));
      await tester.pumpWidget(
        _heatmap(
          values: const [
            [null, 0, 4],
          ],
        ),
      );
      expect(_heat!.active, isNull);
    });
  });

  group('gauge', () {
    Widget gauge({
      double value = 72,
      TextDirection direction = TextDirection.ltr,
      RawChartValueFormat? format = const RawChartValueFormat(suffix: ' km/h'),
      bool matchTextDirection = true,
    }) => harness(
      Center(
        child: RawGauge(
          value: value,
          max: 120,
          high: 100,
          optimum: 50,
          semanticLabel: 'Speed',
          valueFormat: format,
          matchTextDirection: matchTextDirection,
          builder: (context, d) {
            _gauge = d;
            return SizedBox.square(dimension: 120, child: Text(d.valueLabel));
          },
        ),
      ),
      textDirection: direction,
    );

    testWidgets('the arc: the reading\'s angle, ticks at their angles, the '
        'zone', (tester) async {
      await tester.pumpWidget(gauge());
      final d = _gauge!;
      expect(d.startAngle, closeTo(3 * math.pi / 4, 1e-9));
      expect(d.sweepAngle, closeTo(3 * math.pi / 2, 1e-9));
      expect(d.angleOf(0), closeTo(3 * math.pi / 4, 1e-9));
      expect(d.angleOf(120), closeTo(9 * math.pi / 4, 1e-9));
      expect(
        d.valueAngle,
        closeTo(3 * math.pi / 4 + 0.6 * 3 * math.pi / 2, 1e-9),
      );
      expect(d.angleOf(500), d.angleOf(120));
      expect(d.ticks.first.label, '0 km/h');
      expect(d.ticks.first.position, closeTo(d.angleOf(0), 1e-9));
      for (final t in d.ticks) {
        expect(t.position, closeTo(d.angleOf(t.value), 1e-9));
      }
      expect(d.zone, RawMeterZone.optimum);
      expect(find.text('72 km/h'), findsOneWidget);
      final end = RawGaugeDetails.offsetOf(0, 10);
      expect(end.dx, closeTo(10, 1e-9));
      expect(end.dy, closeTo(0, 1e-9));
    });

    testWidgets('right to left the arc runs the other way, unless told not '
        'to', (tester) async {
      await tester.pumpWidget(gauge(direction: TextDirection.rtl));
      expect(_gauge!.startAngle, closeTo(math.pi / 4, 1e-9));
      expect(_gauge!.sweepAngle, closeTo(-3 * math.pi / 2, 1e-9));
      // Zero at the lower right, the top of the scale at the lower left.
      expect(math.cos(_gauge!.angleOf(0)), greaterThan(0));
      expect(math.cos(_gauge!.angleOf(120)), lessThan(0));
      await tester.pumpWidget(
        gauge(direction: TextDirection.rtl, matchTextDirection: false),
      );
      expect(_gauge!.startAngle, closeTo(3 * math.pi / 4, 1e-9));
    });

    testWidgets('a screen reader hears the reading as written, else a share', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(gauge());
      var node = tester.getSemantics(find.byType(RawGauge));
      expect(node.label, 'Speed');
      expect(node.value, '72 km/h');
      await tester.pumpWidget(gauge(format: null));
      node = tester.getSemantics(find.byType(RawGauge));
      expect(node.value, '60%');
      expect(_gauge!.valueLabel, '72');
      handle.dispose();
    });
  });
}
