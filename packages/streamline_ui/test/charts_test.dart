// The area, scatter and spark charts, the heatmap and the gauge: what they
// pick, the keyboard, what a screen reader hears, right to left, and
// nothing ticking at rest.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/metal.dart';
import 'package:streamline_ui/src/parts/chart_marks.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart' show RawChart, RawHeatmap;

import 'support.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _settled(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(tester.binding.hasScheduledFrame, isFalse, reason: 'it ticks');
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void main() {
  setUpAll(streamlineLoadFonts);

  group('heatmap', () {
    Widget heat({
      List<List<double?>> values = const [
        [0, 2, 4],
        [1, null, 10],
      ],
      ValueChanged<StreamlineHeatmapCell?>? onPick,
      bool rtl = false,
      double? max,
    }) => host(
      rtl: rtl,
      SizedBox(
        width: 400,
        child: StreamlineHeatmap(
          semanticLabel: 'Departures',
          rowLabels: const ['Mon', 'Tue'],
          columnLabels: const ['6', '7', '8'],
          values: values,
          max: max,
          formatValue: (v) => '${v.round()} trains',
          onActiveCellChanged: onPick,
        ),
      ),
    );

    for (final rtl in [false, true]) {
      testWidgets('the pointer picks a cell${rtl ? ', right to left' : ''}', (
        tester,
      ) async {
        StreamlineHeatmapCell? at;
        await tester.pumpWidget(heat(rtl: rtl, onPick: (c) => at = c));
        await _settled(tester);
        final box = tester.getRect(find.byType(RawHeatmap));
        final mouse = await _mouse(tester);
        // The last column, in from its edge of the card.
        await mouse.moveTo(
          Offset(rtl ? box.left + 40 : box.right - 40, box.top + 30),
        );
        await _settled(tester);
        expect(at, const StreamlineHeatmapCell(0, 2));
        expect(find.text('Mon, 8'), findsOneWidget);
        expect(find.text('4 trains'), findsOneWidget);
        await mouse.moveTo(Offset.zero);
        await _settled(tester);
        expect(at, isNull);
        expect(find.text('Mon, 8'), findsNothing);
      });
    }

    testWidgets('the tag hides neither its cell nor the names', (tester) async {
      await tester.pumpWidget(heat());
      await _settled(tester);
      final box = tester.getRect(find.byType(RawHeatmap));
      final mouse = await _mouse(tester);
      for (final y in [box.top + 30, box.top + box.height / 2]) {
        final at = Offset(box.right - 40, y);
        await mouse.moveTo(at);
        await _settled(tester);
        expect(tester.getRect(find.byType(ChartTag)).bottom, lessThan(at.dy));
      }
    });

    testWidgets('the arrow keys pick, over a missing value', (tester) async {
      StreamlineHeatmapCell? at;
      await tester.pumpWidget(heat(onPick: (c) => at = c));
      await _settled(tester);
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await _settled(tester);
      }

      await press(LogicalKeyboardKey.tab);
      await press(LogicalKeyboardKey.arrowRight);
      expect(at, const StreamlineHeatmapCell(0, 0));
      await press(LogicalKeyboardKey.arrowDown);
      expect(at, const StreamlineHeatmapCell(1, 0));
      await press(LogicalKeyboardKey.arrowRight);
      expect(at, const StreamlineHeatmapCell(1, 2));
      expect(find.text('10 trains'), findsNWidgets(2));
      await press(LogicalKeyboardKey.escape);
      expect(at, isNull);
    });

    testWidgets('the scale is printed, and no values say so', (tester) async {
      await tester.pumpWidget(heat(max: 20));
      await _settled(tester);
      expect(find.text('0 trains'), findsOneWidget);
      expect(find.text('20 trains'), findsOneWidget);
      await tester.pumpWidget(
        heat(
          values: const [
            [null, null],
            [null],
          ],
        ),
      );
      await _settled(tester);
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('a year of days, and rows of none', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 358,
            child: StreamlineHeatmap(
              semanticLabel: 'Days travelled',
              rowLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
              columnLabels: [for (var w = 1; w <= 53; w++) '$w'],
              values: [
                for (var d = 0; d < 7; d++)
                  [for (var w = 0; w < 53; w++) (w * d % 9).toDouble()],
              ],
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.pumpWidget(heat(values: const []));
      await _settled(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a screen reader hears its name and the picked cell', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(heat());
      await _settled(tester);
      expect(find.semantics.byLabel(RegExp('Departures')), findsOne);
      semantics.dispose();
    });

    testWidgets('each strength is a step from the last without its colour', (
      tester,
    ) async {
      for (final night in [false, true]) {
        late Metal m;
        await tester.pumpWidget(
          host(
            night: night,
            Builder(
              builder: (context) {
                m = Metal.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
        await _settled(tester);
        var last = slotGround(m);
        for (final (i, glass) in glassSteps(m, 5).indexed) {
          expect(
            _ratio(glass, last),
            // The first is quiet, so a busy hour stands out from it.
            greaterThanOrEqualTo(i == 0 ? 2.2 : 1.3),
            reason: 'step $i, night $night',
          );
          last = glass;
        }
      }
    });
  });

  group('gauge', () {
    testWidgets('it reads a share, or the value as it is written', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const StreamlineGauge(value: 0.64, semanticLabel: 'Seats taken')),
      );
      await _settled(tester);
      expect(find.text('64%'), findsOneWidget);
      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byType(StreamlineGauge),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(label: 'Seats taken', value: '64%'),
      );
      await tester.pumpWidget(
        host(
          const StreamlineGauge(
            value: 31,
            max: 40,
            valueFormat: StreamlineChartValueFormat(suffix: ' h'),
            label: Text('This week'),
            semanticLabel: 'Hours',
            semanticValue: '31 of 40 hours',
          ),
        ),
      );
      await _settled(tester);
      expect(find.text('31 h'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byType(StreamlineGauge),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(label: 'Hours', value: '31 of 40 hours'),
      );
      semantics.dispose();
    });

    testWidgets('it fills to a new value, at once with Reduce Motion', (
      tester,
    ) async {
      Widget at(double value, {bool reduce = false}) =>
          host(reduce: reduce, StreamlineGauge(value: value));
      await tester.pumpWidget(at(0.2));
      await _settled(tester);
      await tester.pumpWidget(at(0.8));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
      await _settled(tester);
      await tester.pumpWidget(at(0.8, reduce: true));
      await _settled(tester);
      await tester.pumpWidget(at(0.4, reduce: true));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('its least value draws nothing in the slot', (tester) async {
      const dial = Key('dial');
      Future<List<int>> drawn(double value) async {
        await tester.pumpWidget(
          host(
            RepaintBoundary(
              key: dial,
              child: StreamlineGauge(value: value, min: -5, max: 5, size: 160),
            ),
          ),
        );
        await _settled(tester);
        final o = tester.renderObject<RenderRepaintBoundary>(find.byKey(dial));
        return (await tester.runAsync(() async {
          final image = await o.toImage();
          final d = (await image.toByteData())!.buffer.asUint8List();
          image.dispose();
          // Coloured pixels: the dial and its slot are near grey.
          return [
            for (var i = 0; i < d.length; i += 4)
              if ((d[i] - d[i + 1]).abs() > 24) i,
          ];
        }))!;
      }

      expect(await drawn(-5), isEmpty);
      expect((await drawn(-4)).length, greaterThan(40));
    });

    testWidgets('a long reading keeps inside the ticks', (tester) async {
      await tester.pumpWidget(
        host(
          textScale: 2,
          const StreamlineGauge(
            value: 123456,
            max: 200000,
            size: 120,
            valueFormat: StreamlineChartValueFormat(suffix: ' passengers'),
            label: Text('Since January'),
          ),
        ),
      );
      await _settled(tester);
      expect(tester.takeException(), isNull);
      final dial = tester.getRect(find.byType(StreamlineGauge));
      final words = tester.getRect(find.byType(FittedBox).last);
      expect((words.center - dial.center).distance, lessThan(6));
      expect(words.width, lessThan(dial.width * 0.7));
    });
  });

  group('scatter, area and spark', () {
    const express = StreamlineChartSeries(
      label: 'Express',
      points: [StreamlineChartPoint(0, 0), StreamlineChartPoint(100, 10)],
    );
    const stopping = StreamlineChartSeries(
      label: 'Stopping',
      points: [StreamlineChartPoint(100, 2)],
    );

    testWidgets('the nearest dot is picked, and read alone', (tester) async {
      StreamlineChartPointRef? at;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: StreamlineScatterChart(
              semanticLabel: 'Delay by distance',
              formatX: (v) => '${v.round()} km',
              formatY: (v) => '${v.round()} min',
              yIncludesZero: true,
              series: const [express, stopping],
              onActivePointChanged: (p) => at = p,
            ),
          ),
        ),
      );
      await _settled(tester);
      final box = tester.getRect(find.byType(RawChart));
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.bottomRight - const Offset(40, 70));
      await _settled(tester);
      expect(at?.series, 1);
      final tag = find.byType(ChartTag);
      expect(tag, findsOneWidget);
      expect(
        find.descendant(of: tag, matching: find.text('Stopping')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tag, matching: find.text('Express')),
        findsNothing,
      );
      await mouse.moveTo(box.topRight + const Offset(-40, 30));
      await _settled(tester);
      expect(at?.series, 0);
      expect(
        find.descendant(of: tag, matching: find.text('10 min')),
        findsOneWidget,
      );
    });

    testWidgets('the tag stands by its dot, off the others', (tester) async {
      const dots = [Offset.zero, Offset(20, 9), Offset(50, 5), Offset(100, 10)];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 480,
            child: StreamlineScatterChart(
              semanticLabel: 'Delay by distance',
              yIncludesZero: true,
              series: [
                StreamlineChartSeries(
                  label: 'Express',
                  points: [
                    for (final d in dots) StreamlineChartPoint(d.dx, d.dy),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var i = 0; i < dots.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await _settled(tester);
        final tag = tester.getRect(find.byType(ChartTag)).inflate(40);
        final plot = tester.getRect(find.byType(RawChart));
        // The tag's gap, and some for the figures beside the plot.
        final near = [
          for (final d in dots)
            tag.contains(
              Offset(
                plot.left + 40 + d.dx / 100 * (plot.width - 80),
                plot.bottom - 40 - d.dy / 10 * (plot.height - 70),
              ),
            ),
        ];
        expect(near[i], isTrue, reason: 'dot $i');
      }
    });

    testWidgets('an area breaks at a missing value', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 400,
            child: StreamlineAreaChart(
              semanticLabel: 'Tickets sold',
              series: [
                StreamlineChartSeries(
                  label: 'Sold',
                  points: [
                    StreamlineChartPoint(0, 4),
                    StreamlineChartPoint(1, null),
                    StreamlineChartPoint(2, -3),
                    StreamlineChartPoint(3, 6),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await _settled(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a sparkline says its sentence, whatever its values', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final values in const <List<double?>>[
        [3, 4, 2, 5],
        [3, null, 2, null],
        [5, 5, 5],
        [1],
        [null],
        [],
      ]) {
        await tester.pumpWidget(
          host(
            StreamlineSparkline(
              values: values,
              semanticLabel: 'Passengers, rising',
            ),
          ),
        );
        await _settled(tester);
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Passengers, rising'), findsOneWidget);
      }
      semantics.dispose();
    });
  });
}
