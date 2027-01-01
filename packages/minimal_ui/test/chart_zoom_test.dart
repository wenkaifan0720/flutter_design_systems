// Charts that people zoom in, alone and together, and the overview below them.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/chart_host.dart';
import 'world_checks.dart';

/// Where a chart drew its texts and its rules.
({List<Rect> texts, List<(Offset, Offset)> lines}) _drawn(
  WidgetTester tester,
  Type chart,
) {
  final texts = <Rect>[];
  final lines = <(Offset, Offset)>[];
  expect(
    find
        .descendant(of: find.byType(chart), matching: find.byType(CustomPaint))
        .first,
    paints..everything((method, args) {
      if (method == #drawParagraph) {
        final p = args[0] as ui.Paragraph;
        texts.add((args[1] as Offset) & Size(p.maxIntrinsicWidth, p.height));
      } else if (method == #drawLine) {
        lines.add((args[0] as Offset, args[1] as Offset));
      }
      return true;
    }),
  );
  return (texts: texts, lines: lines);
}

/// The middles of the labels below a chart.
List<double> _labels(WidgetTester tester, Type chart) {
  final texts = _drawn(tester, chart).texts;
  final low = texts.map((r) => r.top).reduce((a, b) => a > b ? a : b);
  return [
    for (final r in texts)
      if (r.top > low - 1) r.center.dx,
  ]..sort();
}

final _days = [for (var i = 1; i <= 100; i++) 'D$i'];
final _visits = [for (var i = 0; i < 100; i++) 1200.0 + i % 7];
final _signups = [for (var i = 0; i < 100; i++) 3.0 + i % 5];

Widget _dashboard(RawChartRangeController range) => SizedBox(
  width: 600,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      MinimalLineChart(
        range: range,
        series: [MinimalChartSeries('Visits', _visits)],
        labels: _days,
        height: 120,
      ),
      MinimalBarChart(
        _signups,
        range: range,
        labels: _days,
        height: 80,
        semanticLabel: 'Sign-ups',
      ),
      const SizedBox(height: 16),
      MinimalChartOverview(
        range: range,
        series: [MinimalChartSeries('Visits', _visits)],
        labels: _days,
        semanticLabel: 'All visits',
      ),
    ],
  ),
);

RawChartRangeController _range([RawChartRange? value]) {
  final range = RawChartRangeController(value);
  addTearDown(range.dispose);
  return range;
}

void main() {
  setUpAll(minimalLoadFonts);

  testWidgets('what a mouse marks in one chart is in view in all', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final range = _range();
    await tester.pumpWidget(chartHost(_dashboard(range)));
    final chart = tester.getRect(find.byType(MinimalLineChart));
    final mouse = await tester.startGesture(
      chart.center - const Offset(60, 0),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(40, 0));
    await mouse.moveBy(const Offset(80, 0));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    final shown = range.value!;
    expect(shown.end! - shown.start!, closeTo(22, 2));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Sign-ups'))).value,
      contains(' to D'),
    );
    expect(_labels(tester, MinimalLineChart).length, greaterThan(3));
    expect(
      _labels(tester, MinimalBarChart).length,
      closeTo(_labels(tester, MinimalLineChart).length, 1),
    );
    handle.dispose();
  });

  testWidgets('the same days stand below each other', (tester) async {
    await tester.pumpWidget(chartHost(_dashboard(_range())));
    final line = _drawn(tester, MinimalLineChart).lines.first;
    final bars = _drawn(tester, MinimalBarChart).lines.first;
    expect(line.$1.dx, bars.$1.dx);
    expect(line.$2.dx, bars.$2.dx);
  });

  testWidgets('pointing at a day in one chart marks it in the other', (
    tester,
  ) async {
    final range = _range();
    await tester.pumpWidget(chartHost(_dashboard(range)));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final line = tester.getRect(find.byType(MinimalLineChart));
    await mouse.moveTo(line.center);
    await tester.pumpAndSettle();
    final day = _days[range.activeX.value!.round()];
    // The day is the title of both readouts.
    expect(find.text(day), findsNWidgets(2));
    await mouse.moveTo(tester.getCenter(find.byType(MinimalBarChart)));
    await tester.pumpAndSettle();
    expect(find.text(_days[range.activeX.value!.round()]), findsNWidgets(2));
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(find.text(day), findsNothing);
  });

  testWidgets('a long line has its hole at the selected point', (tester) async {
    await tester.pumpWidget(
      chartHost(
        SizedBox(
          width: 600,
          child: MinimalLineChart(
            series: [
              MinimalChartSeries('Visits', [
                for (var i = 0; i < 300; i++) 10.0 + i % 9,
              ]),
            ],
            labels: [for (var i = 0; i < 300; i++) 'D$i'],
            height: 120,
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final part in [0.0, 0.1, 0.5, 1.0]) {
      final chart = tester.getRect(find.byType(MinimalLineChart));
      await mouse.moveTo(
        Offset.lerp(chart.topLeft, chart.topRight, part)! +
            Offset(
              part == 0
                  ? 60
                  : part == 1
                  ? -2
                  : 0,
              40,
            ),
      );
      await tester.pumpAndSettle();
      final pieces = <List<Offset>>[];
      final cut = <bool>[];
      var clipped = false;
      expect(
        find
            .descendant(
              of: find.byType(MinimalLineChart),
              matching: find.byType(CustomPaint),
            )
            .first,
        paints..everything((method, args) {
          if (method == #clipPath) clipped = true;
          if (method == #restore) clipped = false;
          if (method == #drawPoints) {
            pieces.add(args[1] as List<Offset>);
            cut.add(clipped);
          }
          return true;
        }),
      );
      // Two long pieces in full, a short one with the hole, and no point left out.
      expect(cut, [false, false, true]);
      final [before, after, near] = pieces;
      expect(before.last, near.first);
      expect(near.last, after.first);
      expect(before.length + near.length + after.length, 300 + 2);
      expect(near.length, lessThan(12));
    }
  });

  testWidgets('the steps of a low chart stand apart', (tester) async {
    await tester.pumpWidget(chartHost(_dashboard(_range())));
    final figures = [
      for (final text in _drawn(tester, MinimalBarChart).texts)
        if (text.right < 46) text,
    ]..sort((a, b) => a.top.compareTo(b.top));
    expect(figures.length, greaterThan(1));
    for (var i = 1; i < figures.length; i++) {
      expect(figures[i].top - figures[i - 1].bottom, greaterThan(4));
    }
  });

  testWidgets('the labels move with their days', (tester) async {
    final range = _range(const RawChartRange(20, 50));
    await tester.pumpWidget(chartHost(_dashboard(range)));
    final before = _labels(tester, MinimalLineChart);
    final plot = _drawn(tester, MinimalLineChart).lines.first;
    final day = (plot.$2.dx - plot.$1.dx) / 30;
    range.value = const RawChartRange(21, 51);
    await tester.pumpAndSettle();
    final after = _labels(tester, MinimalLineChart);
    for (final x in after.take(after.length - 1)) {
      expect(before.any((b) => (b - day - x).abs() < 0.1), isTrue);
    }
  });

  testWidgets('steps that would read the same are written in full', (
    tester,
  ) async {
    Future<double> widest(List<double> values) async {
      await tester.pumpWidget(
        chartHost(
          SizedBox(
            width: 600,
            child: MinimalLineChart(series: [MinimalChartSeries('A', values)]),
          ),
        ),
      );
      return _drawn(
        tester,
        MinimalLineChart,
      ).texts.map((r) => r.width).reduce((a, b) => a > b ? a : b);
    }

    // 1.0k to 9.0k, and 1,200 to 1,206, which were all 1.2k.
    final short = await widest([1000, 9000]);
    expect(await widest([1200, 1206]), closeTo(short * 5 / 4, 0.5));
  });

  testWidgets('a finger moves the window of the overview and its ends', (
    tester,
  ) async {
    final range = _range(const RawChartRange(40, 60));
    await tester.pumpWidget(chartHost(_dashboard(range)));
    final box = tester.getRect(find.byType(MinimalChartOverview));
    expect(box.height, 40);
    Future<void> drag(double from, double by) async {
      await tester.dragFrom(
        Offset(box.left + box.width * from, box.center.dy),
        Offset(box.width * by, 0),
      );
      await tester.pumpAndSettle();
    }

    await drag(0.5, 0.2);
    expect(range.value!.start, closeTo(60, 1));
    expect(range.value!.end, closeTo(80, 1));
    await drag(0.79, -0.05);
    expect(range.value!.start, closeTo(60, 1));
    expect(range.value!.end, closeTo(75, 1));
    await tester.tapAt(box.centerLeft + const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(range.value!.start, lessThan(10));
  });

  testWidgets('the focus of the keyboard shows on each of its parts', (
    tester,
  ) async {
    final range = _range(const RawChartRange(40, 60));
    await tester.pumpWidget(
      chartHost(
        MinimalChartOverview(
          range: range,
          series: [MinimalChartSeries('Visits', _visits)],
        ),
      ),
    );
    final ring = MinimalThemeData.standard().ring;
    int ringed() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(MinimalChartOverview),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((box) => '${box.decoration}'.contains('$ring'))
        .length;
    expect(ringed(), 0);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringed(), 1, reason: 'stop $i');
    }
  });

  testWidgets('bars below zero, and many of them', (tester) async {
    for (final values in [
      <double>[-3, 5, 4, -6, 2, 1],
      <double>[for (var i = 0; i < 5000; i++) (i % 9) - 2],
    ]) {
      await tester.pumpWidget(
        chartHost(
          SizedBox(width: 400, child: MinimalBarChart(values, range: _range())),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a bar chart with a range has no bars to press', (tester) async {
    expect(
      () =>
          MinimalBarChart(const [1, 2], range: _range(), onBarPressed: (_) {}),
      throwsAssertionError,
    );
  });

  testWidgets('at twice the text size and right to left', (tester) async {
    final range = _range(const RawChartRange(40, 60));
    await expectNoOverflowAtTextScale(
      tester,
      chartHost(_dashboard(range), direction: TextDirection.rtl, scale: 2),
    );
    await expectMeetsGuidelines(tester, android: false);
  });
}
