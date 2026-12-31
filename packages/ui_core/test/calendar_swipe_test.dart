// A finger turns the month of a calendar by pulling its days to the side.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// January 2026 has five weeks from Sunday, February four, August six.
RawCalendarController _controller([DateTime? month]) => RawCalendarController(
  firstDate: DateTime(2026),
  lastDate: DateTime(2026, 12, 31),
  selectedDate: month == null ? DateTime(2026, 5, 6) : null,
  initialMonth: month ?? DateTime(2026, 5, 6),
  currentDate: DateTime(2026, 5, 4),
);

Widget _calendar(
  RawCalendarController controller, {
  int months = 1,
  bool swipeToTurn = true,
}) => SizedBox(
  width: 280.0 * months,
  child: RawCalendarDatePicker(
    controller: controller,
    months: months,
    swipeToTurn: swipeToTurn,
    headerBuilder: (context, header) => Text(header.label),
    dayBuilder: (context, day, _) => SizedBox(
      key: day.inMonth ? ValueKey(day.date) : null,
      height: 40,
      child: Center(child: Text(day.label)),
    ),
  ),
);

Finder _day(int month, int day) =>
    find.byKey(ValueKey(DateTime(2026, month, day)));

Future<void> _show(
  WidgetTester tester,
  Widget calendar, {
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
}) => tester.pumpWidget(
  harness(
    Align(alignment: Alignment.topCenter, child: calendar),
    textDirection: direction,
    reduceMotion: reduceMotion,
  ),
);

// Pulls by [dx] slowly, and holds.
Future<TestGesture> _pull(
  WidgetTester tester,
  double dx, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
  Finder? on,
}) async {
  final finger = await tester.startGesture(
    tester.getCenter(on ?? _day(5, 13)),
    kind: kind,
  );
  await finger.moveBy(Offset(20 * dx.sign, 0));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 40));
    await finger.moveBy(Offset(dx / 10, 0));
  }
  await tester.pump(const Duration(milliseconds: 200));
  return finger;
}

void main() {
  // On a layer of its own at a fraction of a pixel, a month's text stands up to
  // a pixel lower on its day.
  testWidgets('the month has a layer of its own only while it moves', (
    tester,
  ) async {
    int layers() {
      var found = 0;
      RenderObject? at = tester.renderObject(_day(5, 13));
      final calendar = tester.renderObject(find.byType(RawCalendarDatePicker));
      while (at != null && at != calendar) {
        if (at.isRepaintBoundary) found++;
        at = at.parent;
      }
      return found;
    }

    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller));
    expect(layers(), 0);
    final finger = await _pull(tester, -60);
    expect(layers(), 1);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_day(5, 13), findsOneWidget);
    expect(layers(), 0);
  });

  testWidgets('a throw turns to the next month and back; the selected day '
      'stays', (tester) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller));
    await tester.fling(_day(5, 13), const Offset(-60, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('June 2026'), findsOneWidget);
    expect(controller.selectedDate, DateTime(2026, 5, 6));
    expect(_day(5, 13), findsNothing);
    await tester.fling(_day(6, 10), const Offset(60, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('May 2026'), findsOneWidget);
    await tester.tap(_day(5, 20));
    expect(controller.selectedDate, DateTime(2026, 5, 20));
  });

  testWidgets('a slow pull follows the finger: a short one comes back, one '
      'past the middle turns', (tester) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller));
    final rest = tester.getTopLeft(_day(5, 13)).dx;
    final short = await _pull(tester, -60);
    expect(tester.getTopLeft(_day(5, 13)).dx, moreOrLessEquals(rest - 60));
    expect(
      tester.getTopLeft(_day(6, 10)).dx,
      moreOrLessEquals(rest - 60 + 280),
      reason: 'The next month comes in beside it.',
    );
    await short.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(_day(5, 13)).dx, lessThan(rest));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_day(5, 13)).dx, rest);
    expect(controller.month, DateTime(2026, 5));
    expect(_day(6, 10), findsNothing);

    final far = await _pull(tester, 150);
    expect(_day(4, 15), findsOneWidget);
    await far.up();
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 4));
  });

  testWidgets('right to left, the next month comes from the left', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller), direction: TextDirection.rtl);
    final rest = tester.getTopLeft(_day(5, 13)).dx;
    final finger = await _pull(tester, 60);
    expect(
      tester.getTopLeft(_day(6, 10)).dx,
      moreOrLessEquals(rest + 60 - 280),
    );
    await finger.up();
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 5));
    await tester.fling(_day(5, 13), const Offset(60, 0), 900);
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 6));
  });

  testWidgets('no mouse, wheel or trackpad pulls it, and no finger with '
      'swipeToTurn: false', (tester) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller));
    final rest = tester.getTopLeft(_day(5, 13));
    final mouse = await _pull(tester, -200, kind: PointerDeviceKind.mouse);
    expect(tester.getTopLeft(_day(5, 13)), rest);
    await mouse.up();
    final wheel = TestPointer(7, PointerDeviceKind.mouse);
    wheel.hover(tester.getCenter(_day(5, 13)));
    await tester.sendEventToBinding(wheel.scroll(const Offset(200, 0)));
    final pad = await tester.createGesture(kind: PointerDeviceKind.trackpad);
    await pad.panZoomStart(tester.getCenter(_day(5, 13)));
    await pad.panZoomUpdate(
      tester.getCenter(_day(5, 13)),
      pan: const Offset(-200, 0),
    );
    await pad.panZoomEnd();
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 5));
    await _show(tester, _calendar(controller, swipeToTurn: false));
    await tester.fling(_day(5, 13), const Offset(-60, 0), 900);
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 5));
  });

  testWidgets('a list that scrolls sideways keeps its pull, one that scrolls '
      'down too', (tester) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    for (final axis in Axis.values) {
      final list = ScrollController();
      addTearDown(list.dispose);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            controller: list,
            scrollDirection: axis,
            child: Flex(
              direction: axis,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _calendar(controller),
                const SizedBox.square(dimension: 2000),
              ],
            ),
          ),
        ),
      );
      final way = axis == Axis.horizontal
          ? const Offset(-60, 0)
          : const Offset(0, -60);
      await tester.fling(_day(5, 13), way, 900);
      await tester.pumpAndSettle();
      expect(list.offset, greaterThan(50));
      expect(controller.month, DateTime(2026, 5));
    }
  });

  testWidgets(
    'past the last month it stays, and gives a little on iOS',
    (tester) async {
      final controller = _controller(DateTime(2026, 12));
      addTearDown(controller.dispose);
      await _show(tester, _calendar(controller));
      final rest = tester.getTopLeft(_day(12, 9)).dx;
      final finger = await _pull(tester, -100, on: _day(12, 9));
      final pulled = tester.getTopLeft(_day(12, 9)).dx;
      expect(
        pulled,
        debugDefaultTargetPlatformOverride == TargetPlatform.iOS
            ? moreOrLessEquals(rest - 30)
            : rest,
      );
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_day(12, 9)).dx, rest);
      expect(controller.month, DateTime(2026, 12));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('the height goes from the weeks of one month to those of the '
      'other', (tester) async {
    final controller = _controller(DateTime(2026, 7));
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller));
    double height() =>
        tester.getSize(find.byType(RawCalendarDatePicker)).height;
    final july = height();
    await tester.fling(_day(7, 15), const Offset(-60, 0), 900);
    final heights = <double>[];
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      heights.add(height());
    }
    await tester.pumpAndSettle();
    expect(height(), july + 40);
    for (var i = 1; i < heights.length; i++) {
      expect(heights[i], greaterThanOrEqualTo(heights[i - 1] - 0.5));
      expect(heights[i] - heights[i - 1], lessThan(15));
    }
  });

  testWidgets('two months turn together, and an arrow key ends a turn', (
    tester,
  ) async {
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller, months: 2));
    final rest = tester.getTopLeft(_day(6, 10)).dx;
    final finger = await _pull(tester, -60);
    expect(
      tester.getTopLeft(_day(6, 10).first).dx,
      moreOrLessEquals(rest - 280 - 60 + 280),
    );
    expect(_day(7, 15), findsOneWidget);
    controller.turn(1);
    await tester.pump();
    expect(_day(8, 12), findsNothing);
    await finger.up();
    await tester.pumpAndSettle();
    expect(controller.month, DateTime(2026, 6));
  });

  testWidgets('a screen reader finds the month shown alone; with less motion '
      'it is there at once', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = _controller();
    addTearDown(controller.dispose);
    await _show(tester, _calendar(controller), reduceMotion: true);
    final finger = await _pull(tester, -160);
    expect(_day(6, 10), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('June 10')), findsNothing);
    await finger.up();
    await tester.pump();
    await tester.pump();
    expect(_day(5, 13), findsNothing);
    expect(find.bySemanticsLabel(RegExp('June 10')), findsOneWidget);
    semantics.dispose();
  });
}
