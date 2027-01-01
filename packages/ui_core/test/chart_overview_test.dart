// The overview below a chart: its window and its two handles, by finger, mouse,
// keyboard and screen reader.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final _states = <RawChartOverviewPart, Set<WidgetState>>{};
Rect _window = Rect.zero;

// 0 to 100 on 400 pixels: 4 px a day.
Widget _app(
  RawChartRangeController range, {
  TextDirection textDirection = TextDirection.ltr,
  RawChartXAxis xAxis = RawChartXAxis.linear,
  int count = 101,
}) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 400,
      height: 40,
      child: RawChartOverview(
        range: range,
        series: [
          RawChartSeries(
            label: 'Visits',
            points: [
              for (var i = 0; i < count; i++)
                RawChartPoint(i.toDouble(), i.toDouble()),
            ],
          ),
        ],
        xAxis: xAxis,
        semanticLabel: 'Visits, overview',
        builder: (context, details) {
          _window = details.window;
          return const SizedBox.expand();
        },
        partBuilder: (context, part, states) {
          _states[part] = states;
          return const SizedBox.expand();
        },
      ),
    ),
  ),
  textDirection: textDirection,
);

RawChartRangeController _range([RawChartRange? value]) {
  final range = RawChartRangeController(value);
  addTearDown(range.dispose);
  return range;
}

Future<void> _drag(
  WidgetTester tester,
  double from,
  double to, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final hand = await tester.startGesture(Offset(from, 20), kind: kind);
  // A mouse sends several moves in a frame.
  for (var i = 1; i <= 8; i++) {
    await hand.moveTo(Offset(from + (to - from) * i / 8, 20));
    if (i.isEven) await tester.pump();
  }
  await hand.up();
  await tester.pumpAndSettle();
}

Matcher _about(double start, double end) => isA<RawChartRange>()
    .having((r) => r.start, 'start', closeTo(start, 0.01))
    .having((r) => r.end, 'end', closeTo(end, 0.01));

void main() {
  testWidgets('the window is where the charts are, and glides', (tester) async {
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range));
    expect([_window.left, _window.right], [80, 160]);
    range.value = const RawChartRange.last(11);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(_window.left, inExclusiveRange(80, 360));
    await tester.pumpAndSettle();
    expect([_window.left, _window.right], [360, 400]);
    range.showAll();
    await tester.pumpAndSettle();
    expect([_window.left, _window.right], [0, 400]);
  });

  testWidgets('a finger moves the window and its handles', (tester) async {
    final range = _range(const RawChartRange(20, 60));
    await tester.pumpWidget(_app(range));
    await _drag(tester, 160, 200);
    expect(range.value, _about(30, 70));
    // The handles at 120 and 280, from a little beside them.
    await _drag(tester, 110, 150);
    expect(range.value, _about(40, 70));
    await _drag(tester, 290, 330);
    expect(range.value, _about(40, 80));
    // Not nearer to each other than five values.
    await _drag(tester, 320, 20);
    expect(range.value, _about(40, 44));
  });

  testWidgets(
    'a hand that went past the end finds the window where it took it',
    (tester) async {
      final range = _range(const RawChartRange(20, 40));
      await tester.pumpWidget(_app(range));
      final hand = await tester.startGesture(const Offset(120, 20));
      await hand.moveTo(const Offset(150, 20));
      await hand.moveTo(const Offset(480, 20));
      await hand.moveTo(const Offset(160, 20));
      await hand.up();
      await tester.pumpAndSettle();
      expect(range.value, _about(30, 50));
    },
  );

  testWidgets('at the end it stays at the last values', (tester) async {
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range));
    await _drag(tester, 120, 420);
    expect(range.value, const RawChartRange.last(21));
  });

  testWidgets(
    'a press beside the window brings it there, and a drag from there '
    'goes on',
    (tester) async {
      final range = _range(const RawChartRange(20, 40));
      await tester.pumpWidget(_app(range));
      await tester.tapAt(const Offset(280, 20));
      await tester.pumpAndSettle();
      expect(range.value, _about(60, 80));
      await _drag(tester, 80, 120);
      expect(range.value, _about(20, 40));
    },
  );

  testWidgets('a mouse takes a handle only near it', (tester) async {
    final range = _range(const RawChartRange(20, 60));
    await tester.pumpWidget(_app(range));
    await _drag(tester, 100, 140, kind: PointerDeviceKind.mouse);
    expect(range.value, _about(30, 70));
  });

  testWidgets('Escape takes a drag back', (tester) async {
    final range = _range(const RawChartRange(20, 60));
    await tester.pumpWidget(_app(range));
    final hand = await tester.startGesture(const Offset(160, 20));
    await hand.moveTo(const Offset(190, 20));
    await hand.moveTo(const Offset(240, 20));
    await tester.pump();
    expect(range.value, _about(40, 80));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await hand.moveTo(const Offset(300, 20));
    await hand.up();
    await tester.pumpAndSettle();
    expect(range.value, const RawChartRange(20, 60));
  });

  testWidgets('the keyboard goes from the window to its start and its end', (
    tester,
  ) async {
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range));
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.tab);
    expect(_states[RawChartOverviewPart.start], contains(WidgetState.focused));
    await key(LogicalKeyboardKey.arrowRight);
    expect(range.value, const RawChartRange(21, 40));
    await key(LogicalKeyboardKey.tab);
    expect(_states[RawChartOverviewPart.window], contains(WidgetState.focused));
    await key(LogicalKeyboardKey.arrowLeft);
    expect(range.value, const RawChartRange(20, 39));
    await key(LogicalKeyboardKey.pageUp);
    expect(range.value, const RawChartRange(39, 58));
    await key(LogicalKeyboardKey.end);
    expect(range.value, const RawChartRange.last(20));
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.arrowLeft);
    expect(range.value, const RawChartRange(81, 99));
  });

  testWidgets('a screen reader hears three sliders', (tester) async {
    final handle = tester.ensureSemantics();
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range));
    final window = tester.getSemantics(
      find.bySemanticsLabel('Visits, overview'),
    );
    expect(window.value, '20 to 40');
    expect(window.increasedValue, '21 to 41');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Move the start')).value,
      '20',
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Move the end')).value,
      '40',
    );
    tester.semantics.increase(find.semantics.byLabel('Move the end'));
    await tester.pumpAndSettle();
    expect(range.value, const RawChartRange(20, 41));
    handle.dispose();
  });

  testWidgets('right to left the newest are on the left', (tester) async {
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range, textDirection: TextDirection.rtl));
    expect([_window.left, _window.right], [240, 320]);
    final left = tester.getTopLeft(find.byType(RawChartOverview)).dx;
    await _drag(tester, left + 280, left + 240);
    expect(range.value, _about(30, 50));
  });

  testWidgets('whole bars, and an app may show what has no data', (
    tester,
  ) async {
    final range = _range(const RawChartRange(0, 9));
    await tester.pumpWidget(_app(range, xAxis: RawChartXAxis.band, count: 40));
    expect([_window.left, _window.right], [0, 100]);
    range.value = const RawChartRange(50, 60);
    await tester.pumpAndSettle();
    expect([_window.left, _window.right], [400, 400]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it can go while a hand is on it', (tester) async {
    final range = _range(const RawChartRange(20, 40));
    await tester.pumpWidget(_app(range));
    final hand = await tester.startGesture(const Offset(120, 20));
    await hand.moveTo(const Offset(150, 20));
    await hand.moveTo(const Offset(180, 20));
    await tester.pumpWidget(const SizedBox());
    await hand.up();
    expect(tester.takeException(), isNull);
  });
}
