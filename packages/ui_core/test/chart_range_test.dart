// A chart with a range: fingers, a mouse, the wheel, keys and a screen reader
// zoom and move it; charts share one; the heights follow.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A hundred days, 300 wide and 100 high: 3 px a day and a bit. The value is
// the day, so that the heights say what is in view.
List<RawChartSeries> _days([int count = 101, double Function(int)? y]) => [
  RawChartSeries(
    label: 'Visits',
    points: [
      for (var i = 0; i < count; i++)
        RawChartPoint(i.toDouble(), y?.call(i) ?? i.toDouble()),
    ],
  ),
];

class _Seen {
  RawChartDetails? details;
  RawChartDetails get now => details!;
  // The x values at the edges of the plot, rounded.
  List<double> get view {
    final plot = now.plotArea;
    final ends = now.direction == Axis.horizontal
        ? [now.x.invert(plot.left), now.x.invert(plot.right)]
        : [now.x.invert(plot.top), now.x.invert(plot.bottom)];
    return [for (final end in ends) (end * 10).round() / 10]..sort();
  }
}

Widget _chart(
  _Seen seen,
  RawChartRangeController? range, {
  Key? key,
  List<RawChartSeries>? series,
  RawChartXAxis xAxis = RawChartXAxis.linear,
  RawChartInteraction interaction = RawChartInteraction.tapAndDrag,
  Axis direction = Axis.horizontal,
  FocusNode? focusNode,
  double width = 300,
}) => SizedBox(
  key: key,
  width: width,
  height: 120,
  child: RawChart(
    semanticLabel: 'Visits',
    series: series ?? _days(),
    range: range,
    xAxis: xAxis,
    interaction: interaction,
    direction: direction,
    yIncludesZero: false,
    focusNode: focusNode,
    padding: const EdgeInsets.only(bottom: 20),
    builder: (context, details) {
      seen.details = details;
      return const SizedBox.expand();
    },
  ),
);

Widget _app(Widget home, {TextDirection direction = TextDirection.ltr}) =>
    harness(
      Align(alignment: Alignment.topLeft, child: home),
      textDirection: direction,
    );

RawChartRangeController _range([RawChartRange? value]) {
  final range = RawChartRangeController(value);
  addTearDown(range.dispose);
  return range;
}

Future<void> _wheel(WidgetTester tester, Offset at, Offset by) async {
  final pointer = TestPointer(1, PointerDeviceKind.mouse)..hover(at);
  await tester.sendEventToBinding(pointer.scroll(by));
  await tester.pump();
}

void main() {
  group('what is in view', () {
    testWidgets('null is everything, and a range is a part', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      expect(seen.view, [0, 100]);
      expect(seen.now.inView(0), (0, 100));
      range.value = const RawChartRange(20, 30);
      await tester.pumpAndSettle();
      expect(seen.view, [20, 30]);
      expect(seen.now.inView(0), (20, 30));
      expect(
        [for (final t in seen.now.xTicks) t.value],
        [20, 22, 24, 26, 28, 30],
      );
      // The heights fit it.
      expect([seen.now.y.min, seen.now.y.max], [20, 30]);
      range.showAll();
      await tester.pumpAndSettle();
      expect(seen.view, [0, 100]);
      expect([seen.now.y.min, seen.now.y.max], [0, 100]);
    });

    testWidgets('a new range glides there, and is there at once with less '
        'motion', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      range.value = const RawChartRange(20, 30);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(seen.view.first, inExclusiveRange(0, 20));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        harness(
          Align(alignment: Alignment.topLeft, child: _chart(seen, range)),
          reduceMotion: true,
        ),
      );
      range.value = const RawChartRange(50, 60);
      await tester.pump();
      expect(seen.view, [50, 60]);
    });

    testWidgets('the last values stay the last as new ones come', (
      tester,
    ) async {
      final seen = _Seen(), range = _range(const RawChartRange.last(7));
      await tester.pumpWidget(_app(_chart(seen, range)));
      expect(seen.now.inView(0), (94, 100));
      await tester.pumpWidget(_app(_chart(seen, range, series: _days(111))));
      await tester.pumpAndSettle();
      expect(seen.now.inView(0), (104, 110));
      expect(range.value, const RawChartRange.last(7));
    });

    testWidgets('the last time, and a time from one to another', (
      tester,
    ) async {
      final seen = _Seen();
      final range = _range(RawChartRange.lastTime(const Duration(days: 7)));
      final start = DateTime(2026, 3);
      final series = [
        RawChartSeries(
          label: 'Visits',
          points: [
            for (var i = 0; i < 31; i++)
              RawChartPoint.time(DateTime(2026, 3, 1 + i), i.toDouble()),
          ],
        ),
      ];
      await tester.pumpWidget(
        _app(_chart(seen, range, series: series, xAxis: RawChartXAxis.time)),
      );
      final (first, last) = seen.now.inView(0);
      expect(last, 30);
      expect(first, inInclusiveRange(23, 24));
      range.value = RawChartRange.time(start, DateTime(2026, 3, 5));
      await tester.pumpAndSettle();
      expect(seen.now.inView(0), (0, 4));
    });

    testWidgets('bands in view are as wide as they have room', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(
        _app(_chart(seen, range, xAxis: RawChartXAxis.band)),
      );
      final all = (seen.now.x as RawBandScale).bandwidth;
      range.value = const RawChartRange(10, 19);
      await tester.pumpAndSettle();
      final scale = seen.now.x as RawBandScale;
      expect(scale.bandwidth, closeTo(all * 10.1, 1));
      expect(seen.now.inView(0), (10, 19));
      expect(scale.map(10), closeTo(15, 0.1));
      expect(scale.map(19), closeTo(285, 0.1));
      expect(
        [for (final t in seen.now.xTicks) t.label],
        [for (var i = 11; i <= 20; i++) '$i'],
      );
    });

    testWidgets('two charts share a range, also with other data', (
      tester,
    ) async {
      final a = _Seen(), b = _Seen(), range = _range();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              _chart(a, range),
              _chart(b, range, series: _days(51)),
            ],
          ),
        ),
      );
      expect(
        [a.view, b.view],
        [
          [0, 100],
          [0, 50],
        ],
      );
      range.value = const RawChartRange(40, 60);
      await tester.pumpAndSettle();
      // The same days stand below each other, also where one has no values.
      expect(
        [a.view, b.view],
        [
          [40, 60],
          [40, 60],
        ],
      );
      // A hand on one moves both at once.
      final drag = await tester.startGesture(const Offset(150, 50));
      await drag.moveBy(const Offset(-30, 0));
      await drag.moveBy(const Offset(-30, 0));
      await tester.pump();
      expect(a.view, b.view);
      expect(a.view.first, greaterThan(41));
      await drag.up();
      await tester.pumpAndSettle();
    });
  });

  group('fingers', () {
    testWidgets('one reads while everything is in view, and moves the chart '
        'when it is not', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      var drag = await tester.startGesture(const Offset(150, 50));
      await drag.moveBy(const Offset(30, 0));
      await drag.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(seen.now.active, const RawChartPointRef(0, 70));
      expect(seen.view, [0, 100]);
      await drag.up();
      await tester.pumpAndSettle();
      expect(seen.now.active, isNull);

      range.value = const RawChartRange(40, 60);
      await tester.pumpAndSettle();
      drag = await tester.startGesture(const Offset(150, 50));
      await drag.moveBy(const Offset(-20, 0));
      await drag.moveBy(const Offset(-30, 0));
      await tester.pump();
      expect(seen.now.active, isNull);
      // 30 px of 300 are a tenth of the 20 days.
      expect(seen.view, [42, 62]);
      await tester.pump(const Duration(milliseconds: 200));
      await drag.up();
      await tester.pumpAndSettle();
      expect(seen.view, [42, 62]);
    });

    testWidgets('zoomed in, a tap and a hold read', (tester) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      await tester.pumpWidget(_app(_chart(seen, range)));
      await tester.tapAt(const Offset(150, 50));
      await tester.pump();
      expect(seen.now.active, const RawChartPointRef(0, 50));
      final hold = await tester.startGesture(const Offset(150, 50));
      await tester.pump(const Duration(milliseconds: 350));
      await hold.moveBy(const Offset(75, 0));
      await tester.pump();
      expect(seen.now.active, const RawChartPointRef(0, 55));
      expect(seen.view, [40, 60]);
      await hold.up();
      await tester.pumpAndSettle();
      expect(seen.now.active, isNull);
    });

    testWidgets('a flick runs on and stops at the end, where it stays at the '
        'last values', (tester) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      await tester.pumpWidget(_app(_chart(seen, range)));
      await tester.flingFrom(
        const Offset(200, 50),
        const Offset(-100, 0),
        1000,
      );
      await tester.pump();
      final released = seen.view.first;
      await tester.pump(const Duration(milliseconds: 100));
      expect(seen.view.first, greaterThan(released));
      await tester.flingFrom(
        const Offset(200, 50),
        const Offset(-100, 0),
        8000,
      );
      await tester.pumpAndSettle();
      expect(seen.view, [80, 100]);
      expect(range.value, const RawChartRange.last(21));
    });

    testWidgets('two zoom to the place between them, and move it', (
      tester,
    ) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      final a = await tester.startGesture(const Offset(125, 50), pointer: 1);
      final b = await tester.startGesture(const Offset(175, 50), pointer: 2);
      await a.moveBy(const Offset(-25, 0));
      await b.moveBy(const Offset(25, 0));
      await tester.pump();
      // Twice as near, round the middle.
      expect(seen.view, [25, 75]);
      await a.moveBy(const Offset(30, 0));
      await b.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(seen.view, [20, 70]);
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      expect(seen.view, [20, 70]);
    });

    testWidgets('five values are the closest', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      for (var i = 0; i < 8; i++) {
        range.zoomIn();
      }
      await tester.pumpAndSettle();
      expect(seen.view, [48, 52]);
      // An app may show fewer.
      range.value = const RawChartRange(50, 51);
      await tester.pumpAndSettle();
      range.zoomIn();
      await tester.pumpAndSettle();
      expect(seen.view, [50, 51]);
    });

    testWidgets('a swipe goes on to the pages round the chart where the chart '
        'is at its end', (tester) async {
      final seen = _Seen(), range = _range(const RawChartRange(0, 20));
      final pages = PageController();
      addTearDown(pages.dispose);
      await tester.pumpWidget(
        harness(
          PageView(
            controller: pages,
            children: [
              Align(alignment: Alignment.topLeft, child: _chart(seen, range)),
              const SizedBox(),
            ],
          ),
        ),
      );
      await tester.flingFrom(const Offset(250, 50), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      expect(pages.page, 0);
      expect(seen.view.first, greaterThan(0));
      range.value = const RawChartRange(80, 100);
      await tester.pumpAndSettle();
      await tester.flingFrom(const Offset(250, 50), const Offset(-200, 0), 900);
      await tester.pumpAndSettle();
      expect(pages.page, 1);
    });

    testWidgets('up and down they scroll the page; with tapOnly along too', (
      tester,
    ) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget page(Axis axis) => harness(
        ListView(
          scrollDirection: axis,
          controller: scroll,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: _chart(
                seen,
                range,
                interaction: axis == Axis.vertical
                    ? RawChartInteraction.tapAndDrag
                    : RawChartInteraction.tapOnly,
              ),
            ),
            const SizedBox(height: 2000, width: 2000),
          ],
        ),
      );
      await tester.pumpWidget(page(Axis.vertical));
      await tester.dragFrom(const Offset(150, 80), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(30));
      expect(seen.view, [40, 60]);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(page(Axis.horizontal));
      await tester.dragFrom(const Offset(150, 300), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(30));
      expect(seen.view, [40, 60]);
    });
  });

  group('a mouse', () {
    Future<TestGesture> mouse(WidgetTester tester, Offset at) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: at);
      addTearDown(mouse.removePointer);
      await tester.pump();
      return mouse;
    }

    testWidgets('marks a part and goes there', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      final hand = await mouse(tester, const Offset(60, 50));
      await hand.down(const Offset(60, 50));
      await hand.moveTo(const Offset(90, 50));
      await hand.moveTo(const Offset(150, 50));
      await tester.pump();
      expect(seen.now.marked!.right, 150);
      expect(seen.now.marked!.left, closeTo(60, 2));
      expect(seen.now.marked!.bottom, 100, reason: 'not over the labels');
      expect(seen.view, [0, 100]);
      await hand.up();
      await tester.pumpAndSettle();
      expect(seen.now.marked, isNull);
      expect(seen.view.first, closeTo(20, 1));
      expect(seen.view.last, 50);
    });

    testWidgets('marks whole bars', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(
        _app(_chart(seen, range, series: _days(30), xAxis: RawChartXAxis.band)),
      );
      final hand = await mouse(tester, const Offset(103, 50));
      await hand.down(const Offset(103, 50));
      await hand.moveTo(const Offset(140, 50));
      await hand.moveTo(const Offset(198, 50));
      await hand.up();
      await tester.pumpAndSettle();
      expect(range.value, const RawChartRange(10, 19));
    });

    testWidgets('Escape takes the mark back', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      final hand = await mouse(tester, const Offset(60, 50));
      await hand.down(const Offset(60, 50));
      await hand.moveTo(const Offset(150, 50));
      await hand.moveTo(const Offset(160, 50));
      await tester.pump();
      expect(seen.now.marked, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(seen.now.marked, isNull);
      await hand.up();
      await tester.pumpAndSettle();
      expect(range.value, isNull);
    });

    testWidgets('on the labels it moves the chart, and twice shows '
        'everything', (tester) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      await tester.pumpWidget(_app(_chart(seen, range)));
      final hand = await mouse(tester, const Offset(150, 110));
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.grab,
      );
      await hand.down(const Offset(150, 110));
      await hand.moveTo(const Offset(140, 110));
      await hand.moveTo(const Offset(120, 110));
      await tester.pump(const Duration(milliseconds: 200));
      await hand.up();
      await tester.pumpAndSettle();
      expect(seen.view.first, closeTo(41.7, 0.5));
      for (var i = 0; i < 2; i++) {
        await hand.down(const Offset(150, 50));
        await hand.up();
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      expect(seen.view, [0, 100]);
    });

    testWidgets('resting, it reads what the chart brings below it', (
      tester,
    ) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      await tester.pumpWidget(_app(_chart(seen, range)));
      final hand = await mouse(tester, const Offset(149, 50));
      await hand.moveTo(const Offset(150, 50));
      await tester.pump();
      expect(seen.now.active, const RawChartPointRef(0, 50));
      range.value = const RawChartRange(20, 40);
      await tester.pumpAndSettle();
      expect(seen.now.active, const RawChartPointRef(0, 30));
    });
  });

  group('the wheel', () {
    testWidgets('scrolls the page, and zooms with Control', (tester) async {
      final seen = _Seen(), range = _range();
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        harness(
          ListView(
            controller: scroll,
            children: [
              Align(alignment: Alignment.topLeft, child: _chart(seen, range)),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      const at = Offset(75, 20);
      await _wheel(tester, at, const Offset(0, 30));
      expect(scroll.offset, 30);
      expect(seen.view, [0, 100]);
      scroll.jumpTo(0);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _wheel(tester, at, Offset(0, -400 * math.log(2)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(scroll.offset, 0);
      // Twice as near; the quarter stays below the pointer.
      expect(seen.view, [12.5, 62.5]);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // And zoomed in the page still scrolls.
      await _wheel(tester, at, const Offset(0, 30));
      expect(scroll.offset, 30);
      expect(seen.view, [12.5, 62.5]);
    });

    testWidgets('sideways it moves a chart that is zoomed in', (tester) async {
      final seen = _Seen(), range = _range(const RawChartRange(40, 60));
      await tester.pumpWidget(_app(_chart(seen, range)));
      await _wheel(tester, const Offset(150, 50), const Offset(30, 0));
      expect(seen.view, [42, 62]);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      // With Shift, where the system doesn't turn it.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _wheel(tester, const Offset(150, 50), const Offset(0, 30));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(seen.view, [44, 64]);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
    });

    testWidgets('a pinch in a browser and on a trackpad zooms', (tester) async {
      final seen = _Seen(), range = _range();
      await tester.pumpWidget(_app(_chart(seen, range)));
      final pointer = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(const Offset(150, 50));
      await tester.sendEventToBinding(pointer.scale(2));
      await tester.pump();
      expect(seen.view, [25, 75]);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      final pad = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
        pointer: 7,
      );
      await pad.panZoomStart(const Offset(150, 50));
      await pad.panZoomUpdate(const Offset(150, 50), scale: 2);
      await tester.pump();
      expect(seen.view, [37.5, 62.5]);
      await pad.panZoomEnd();
      await tester.pumpAndSettle();
    });
  });

  group('the selected point', () {
    testWidgets('is the same in all charts with the range', (tester) async {
      final a = _Seen(), b = _Seen(), c = _Seen(), range = _range();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              _chart(a, range),
              // Every second day, to day 50.
              _chart(
                b,
                range,
                series: [
                  RawChartSeries(
                    label: 'Sign-ups',
                    points: [
                      for (var i = 0; i <= 50; i += 2)
                        RawChartPoint(i.toDouble(), i == 20 ? null : 1),
                    ],
                  ),
                ],
              ),
              _chart(c, _range()),
            ],
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(700, 500));
      addTearDown(mouse.removePointer);
      // Day 30.
      await mouse.moveTo(const Offset(90, 50));
      await tester.pump();
      expect(range.activeX.value, 30);
      expect(a.now.active, const RawChartPointRef(0, 30));
      expect(a.now.activeBy, PointerDeviceKind.mouse);
      expect(b.now.active, const RawChartPointRef(0, 15));
      expect(b.now.activeBy, isNull);
      expect(b.now.activePosition!.dx, closeTo(b.now.x.map(30), 0.01));
      expect(c.now.active, isNull);
      // Where the other has no value, and past its end.
      await mouse.moveTo(const Offset(60, 50));
      await tester.pump();
      expect([range.activeX.value, b.now.active], [20, null]);
      await mouse.moveTo(const Offset(270, 50));
      await tester.pump();
      expect([range.activeX.value, b.now.active], [90, null]);
      // In the other chart now, which is 50 days wide.
      await mouse.moveTo(const Offset(60, 170));
      await tester.pump();
      expect(range.activeX.value, 10);
      expect(a.now.active, const RawChartPointRef(0, 10));
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump();
      expect(
        [range.activeX.value, a.now.active, b.now.active],
        [null, null, null],
      );
    });

    testWidgets('is the one from elsewhere, where it is in view', (
      tester,
    ) async {
      final seen = _Seen(), range = _range(const RawChartRange(20, 40));
      await tester.pumpWidget(_app(_chart(seen, range)));
      range.activeX.value = 30;
      await tester.pump();
      expect(seen.now.active, const RawChartPointRef(0, 30));
      range.activeX.value = 50;
      await tester.pump();
      expect(seen.now.active, isNull);
    });

    testWidgets('of the keys stays while a mouse is in another chart', (
      tester,
    ) async {
      final a = _Seen(), b = _Seen(), range = _range(), focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              _chart(a, range, focusNode: focus),
              _chart(b, range),
            ],
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect([range.activeX.value, b.now.active?.index], [1, 1]);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(90, 170));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(const Offset(91, 170));
      await tester.pump();
      expect([a.now.active?.index, b.now.active?.index], [1, 30]);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump();
      expect(a.now.active?.index, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect([range.activeX.value, b.now.active?.index], [2, 2]);
    });

    testWidgets('goes with its chart', (tester) async {
      final a = _Seen(), b = _Seen(), range = _range();
      Widget page({required bool both}) => _app(
        Column(children: [_chart(b, range), if (both) _chart(a, range)]),
      );
      await tester.pumpWidget(page(both: true));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(700, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(const Offset(90, 170));
      await tester.pump();
      expect(b.now.active?.index, 30);
      await tester.pumpWidget(page(both: false));
      await tester.pump();
      expect([range.activeX.value, b.now.active], [null, null]);
    });
  });

  testWidgets('the heights grow under a hand and get smaller when it lets go', (
    tester,
  ) async {
    final seen = _Seen(), range = _range(const RawChartRange(0, 20));
    // A peak on day 30.
    final series = _days(101, (i) => i == 30 ? 1000 : 10 + i % 2);
    await tester.pumpWidget(_app(_chart(seen, range, series: series)));
    expect(seen.now.y.max, lessThan(20));
    final drag = await tester.startGesture(const Offset(290, 50));
    await drag.moveBy(const Offset(-20, 0));
    await drag.moveBy(const Offset(-225, 0));
    await tester.pump();
    expect(seen.view, [15, 35]);
    // Not in one jump, but within a moment.
    expect(seen.now.y.max, lessThan(1000));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(seen.now.y.max, closeTo(1000, 1));
    await drag.moveBy(const Offset(200, 0));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(seen.view.last, lessThan(30));
    expect(seen.now.y.max, closeTo(1000, 1), reason: 'the hand is still on it');
    await drag.up();
    await tester.pumpAndSettle();
    expect(seen.now.y.max, lessThan(20));
  });

  testWidgets('the heights are round under a hand too', (tester) async {
    final seen = _Seen(), range = _range(const RawChartRange(20, 40));
    // 650 to 1750, then 850 to 2150.
    final series = _days(
      101,
      (i) => i < 50 ? 650 + i % 2 * 1100 : 850 + i % 2 * 1300,
    );
    await tester.pumpWidget(_app(_chart(seen, range, series: series)));
    expect([seen.now.y.min, seen.now.y.max], [600, 1800]);
    final drag = await tester.startGesture(const Offset(290, 50));
    await drag.moveBy(const Offset(-20, 0));
    await drag.moveBy(const Offset(-580, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(seen.view.first, greaterThan(50));
    final ticks = seen.now.yTicks;
    expect(ticks.first.value, closeTo(seen.now.y.min, 0.01));
    expect(ticks.last.value, closeTo(seen.now.y.max, 0.01));
    await drag.up();
    await tester.pumpAndSettle();
  });

  testWidgets('keys zoom to the selected point, move the chart, and take it '
      'along', (tester) async {
    final seen = _Seen(), range = _range(), focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(_app(_chart(seen, range, focusNode: focus)));
    focus.requestFocus();
    await tester.pump();
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.end);
    expect(seen.now.active, const RawChartPointRef(0, 100));
    await key(LogicalKeyboardKey.equal);
    expect(seen.view, [50, 100]);
    await key(LogicalKeyboardKey.numpadAdd);
    expect(seen.view, [75, 100]);
    expect(range.value, const RawChartRange.last(26));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await key(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(seen.view, [68.8, 93.8]);
    // The selected point is out of sight; the next one brings the chart back.
    expect(seen.now.active, isNull);
    await key(LogicalKeyboardKey.arrowLeft);
    expect(seen.now.active, const RawChartPointRef(0, 99));
    expect(seen.view.last, greaterThan(99));
    await key(LogicalKeyboardKey.home);
    expect(seen.view.first, 0);
    await key(LogicalKeyboardKey.minus);
    expect(seen.view, [0, 50]);
    await key(LogicalKeyboardKey.digit0);
    expect(seen.view, [0, 100]);
    expect(range.value, isNull);
  });

  testWidgets('a screen reader hears what is in view and can change it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final seen = _Seen(), range = _range(const RawChartRange(20, 30));
    await tester.pumpWidget(_app(_chart(seen, range)));
    SemanticsNode node() => tester.getSemantics(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Visits',
      ),
    );
    expect(node().value, '20 to 30, lowest 20, highest 30');
    Future<void> act(String label) async {
      tester.semantics.customAction(
        find.semantics.byLabel('Visits'),
        CustomSemanticsAction(label: label),
      );
      await tester.pumpAndSettle();
    }

    await act('Zoom out');
    expect(seen.view, [15, 35]);
    await act('Zoom in');
    expect(seen.view, [20, 30]);
    await act('Show all');
    expect(seen.view, [0, 100]);
    expect(
      node().value,
      '1 series, 101 points, 0 to 100, lowest 0, highest 100',
    );
    handle.dispose();
  });

  testWidgets('right to left, a drag to the right goes on', (tester) async {
    final seen = _Seen(), range = _range(const RawChartRange(40, 60));
    await tester.pumpWidget(
      _app(_chart(seen, range), direction: TextDirection.rtl),
    );
    final at = tester.getCenter(find.byType(RawChart));
    final drag = await tester.startGesture(at);
    await drag.moveBy(const Offset(20, 0));
    await drag.moveBy(const Offset(30, 0));
    await tester.pump(const Duration(milliseconds: 200));
    await drag.up();
    await tester.pumpAndSettle();
    expect(seen.view, [42, 62]);
  });

  testWidgets('bars that lie down move up and down', (tester) async {
    final seen = _Seen(), range = _range(const RawChartRange(40, 60));
    await tester.pumpWidget(
      _app(
        _chart(
          seen,
          range,
          direction: Axis.vertical,
          xAxis: RawChartXAxis.band,
        ),
      ),
    );
    final drag = await tester.startGesture(const Offset(150, 80));
    await drag.moveBy(const Offset(0, -20));
    await drag.moveBy(const Offset(0, -25));
    await tester.pump(const Duration(milliseconds: 200));
    await drag.up();
    await tester.pumpAndSettle();
    expect(seen.view.first, closeTo(39.5 + 21 / 4, 0.1));
  });

  testWidgets('a chart can go while a hand is on it, or get another range', (
    tester,
  ) async {
    final a = _Seen(), b = _Seen();
    final range = _range(const RawChartRange(40, 60));
    final other = _range(const RawChartRange(10, 20));
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _chart(a, range, key: const ValueKey(1)),
            _chart(b, range, key: const ValueKey(2)),
          ],
        ),
      ),
    );
    final drag = await tester.startGesture(const Offset(150, 50));
    await drag.moveBy(const Offset(-20, 0));
    await drag.moveBy(const Offset(-30, 0));
    await tester.pump();
    await tester.pumpWidget(
      _app(Column(children: [_chart(b, range, key: const ValueKey(2))])),
    );
    await drag.up();
    await tester.pumpAndSettle();
    expect(b.view, [42, 62]);
    // Another controller, and none.
    await tester.pumpWidget(
      _app(Column(children: [_chart(b, other, key: const ValueKey(2))])),
    );
    expect(b.view, [10, 20]);
    await tester.pumpWidget(
      _app(Column(children: [_chart(b, null, key: const ValueKey(2))])),
    );
    expect(b.view, [0, 100]);
  });

  group('linesOf', () {
    Future<RawChartDetails> details(
      WidgetTester tester,
      List<RawChartSeries> series, [
      RawChartRange? range,
    ]) async {
      final seen = _Seen();
      await tester.pumpWidget(
        _app(_chart(seen, _range(range), series: series)),
      );
      return seen.now;
    }

    testWidgets('few points are exactly those, in pieces round a gap', (
      tester,
    ) async {
      const series = [
        RawChartSeries(
          label: 'Visits',
          points: [
            RawChartPoint(0, 0),
            RawChartPoint(1, 10),
            RawChartPoint(2, null),
            RawChartPoint(3, 10),
          ],
        ),
      ];
      final d = await details(tester, series);
      expect(d.linesOf(0), [
        [const Offset(0, 100), const Offset(100, 0)],
        [const Offset(300, 0)],
      ]);
    });

    testWidgets('those in view, and one past each edge', (tester) async {
      final d = await details(tester, _days(), const RawChartRange(40, 60));
      final line = d.linesOf(0).single;
      expect(line, hasLength(23));
      expect(line.first.dx, lessThan(0));
      expect(line.last.dx, greaterThan(300));
    });

    testWidgets('many points keep the lowest and the highest of every two '
        'pixels', (tester) async {
      // A single peak and a single dip among 10,000.
      final series = _days(
        10000,
        (i) => i == 5003 ? 900 : (i == 7001 ? -900 : (i % 2).toDouble()),
      );
      final d = await details(tester, series);
      final line = d.linesOf(0).single;
      expect(line.length, lessThanOrEqualTo(302));
      expect(line, contains(d.positionOf(const RawChartPointRef(0, 5003))));
      expect(line, contains(d.positionOf(const RawChartPointRef(0, 7001))));
      expect([
        for (var i = 1; i < line.length; i++) line[i].dx - line[i - 1].dx,
      ], everyElement(greaterThanOrEqualTo(0)));
    });
  });

  test('a range is equal by its content', () {
    expect(const RawChartRange.last(7), const RawChartRange.last(7));
    expect(const RawChartRange.last(7), isNot(const RawChartRange.lastSpan(7)));
    expect(
      RawChartRange.lastTime(const Duration(days: 1)),
      const RawChartRange.lastSpan(86400000),
    );
    expect(const RawChartRange(1, 2), isNot(const RawChartRange(1, 3)));
    expect('${const RawChartRange.last(7)}', 'RawChartRange.last(7)');
  });
}
