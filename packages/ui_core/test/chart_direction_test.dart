// A chart down its height (bars as rows): x runs top to bottom, the values
// across from the reading start; pointers pick by height, a vertical drag
// scrubs, Up and Down step the points and Left and Right the series.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _series = [
  RawChartSeries(
    label: 'North',
    points: [RawChartPoint(0, 10), RawChartPoint(1, 20), RawChartPoint(2, 30)],
  ),
  RawChartSeries(
    label: 'South',
    points: [RawChartPoint(0, 15), RawChartPoint(1, 5), RawChartPoint(2, 40)],
  ),
];

RawChartDetails? _d;

class _Card {
  int taps = 0;
  int drags = 0;
  final List<RawChartPointRef?> picked = [];
  final FocusNode node = FocusNode();

  RawChartPointRef? get last => picked.isEmpty ? null : picked.last;

  // A 300 by 150 chart of three rows in a card that hears taps and
  // vertical drags.
  Widget chart({
    Axis direction = Axis.vertical,
    RawChartInteraction interaction = RawChartInteraction.tapAndDrag,
    TextDirection textDirection = TextDirection.ltr,
  }) => harness(
    Align(
      alignment: Alignment.topLeft,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps++,
        onVerticalDragStart: (_) => drags++,
        onHorizontalDragStart: (_) => drags++,
        child: SizedBox(
          width: 300,
          height: 150,
          child: RawChart(
            semanticLabel: 'Sales',
            series: _series,
            xAxis: RawChartXAxis.band,
            categories: const ['Q1', 'Q2', 'Q3'],
            direction: direction,
            interaction: interaction,
            focusNode: node,
            onActivePointChanged: picked.add,
            builder: (context, d) {
              _d = d;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    ),
    textDirection: textDirection,
  );
}

const _p = RawChartPointRef.new;

void main() {
  late _Card card;
  setUp(() {
    card = _Card();
    _d = null;
  });
  tearDown(() => card.node.dispose());

  testWidgets('x runs top to bottom, the values across from the reading '
      'start, from the right right to left', (tester) async {
    await tester.pumpWidget(card.chart());
    var d = _d!;
    expect(d.direction, Axis.vertical);
    final rows = [for (var i = 0; i < 3; i++) d.positionOf(_p(0, i))];
    expect(rows[0].dy, lessThan(rows[1].dy));
    expect(rows[1].dy, lessThan(rows[2].dy));
    expect(rows[2].dy, lessThan(150));
    // 10, 20, 30 of 0 to 40, across 300.
    expect(rows.map((o) => o.dx), [75, 150, 225]);
    expect(d.xTicks.map((t) => t.label), ['Q1', 'Q2', 'Q3']);
    expect(d.xTicks.map((t) => t.position), [25, 75, 125]);
    expect(d.yTicks.first.position, 0);
    expect(d.yTicks.last.position, 300);

    await tester.pumpWidget(card.chart(textDirection: TextDirection.rtl));
    d = _d!;
    expect(d.positionOf(_p(0, 0)), const Offset(225, 25));
    expect(d.yTicks.first.position, 300);
    expect(d.yTicks.last.position, 0);
  });

  testWidgets('a pointer picks the row under it, and in it the series '
      'nearest across', (tester) async {
    await tester.pumpWidget(card.chart());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(5, 125));
    await tester.pump();
    expect(card.last, _p(0, 2));
    await mouse.moveTo(const Offset(295, 125));
    await tester.pump();
    expect(card.last, _p(1, 2));
    expect(_d!.activePosition, const Offset(300, 125));
  });

  testWidgets('a vertical drag scrubs down the rows; a horizontal one goes '
      'to the card', (tester) async {
    await tester.pumpWidget(card.chart());
    // At 150 across: North in Q2 (150) and Q3 (225).
    final finger = await tester.startGesture(const Offset(150, 20));
    await finger.moveBy(const Offset(0, 30));
    await finger.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(card.last, _p(0, 1));
    await finger.moveBy(const Offset(0, 50));
    await tester.pump();
    expect(card.last, _p(0, 2));
    await finger.up();
    await tester.pump();
    expect(card.last, isNull);
    expect(card.drags, 0);

    card.picked.clear();
    await tester.dragFrom(const Offset(80, 20), const Offset(120, 0));
    await tester.pump();
    expect(card.picked, isEmpty);
    expect(card.drags, 1);
  });

  testWidgets('Up and Down step the points, Home and End go to the ends, '
      'Left and Right to the series less and greater', (tester) async {
    await tester.pumpWidget(card.chart());
    card.node.requestFocus();
    await tester.pump();
    Future<RawChartPointRef?> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
      return card.last;
    }

    expect(await press(LogicalKeyboardKey.arrowDown), _p(0, 0));
    expect(await press(LogicalKeyboardKey.arrowDown), _p(0, 1));
    expect(await press(LogicalKeyboardKey.arrowUp), _p(0, 0));
    expect(await press(LogicalKeyboardKey.end), _p(0, 2));
    expect(await press(LogicalKeyboardKey.home), _p(0, 0));
    // North 10, South 15 in Q1.
    expect(await press(LogicalKeyboardKey.arrowRight), _p(1, 0));
    expect(await press(LogicalKeyboardKey.arrowLeft), _p(0, 0));
  });

  testWidgets('right to left, Left goes to the greater series', (tester) async {
    await tester.pumpWidget(card.chart(textDirection: TextDirection.rtl));
    card.node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(card.last, _p(1, 0));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(card.last, _p(0, 0));
  });

  testWidgets('a screen reader hears the same chart either way', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final heard = <Axis, List<String>>{};
    for (final direction in Axis.values) {
      await tester.pumpWidget(card.chart(direction: direction));
      final node = tester.getSemantics(find.bySemanticsLabel('Sales'));
      final summary = node.value;
      card.node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(
        direction == Axis.vertical
            ? LogicalKeyboardKey.arrowDown
            : LogicalKeyboardKey.arrowRight,
      );
      await tester.pump();
      heard[direction] = [
        summary,
        tester.getSemantics(find.bySemanticsLabel('Sales')).value,
      ];
      card.node.unfocus();
      await tester.pumpWidget(const SizedBox());
    }
    expect(heard[Axis.vertical], heard[Axis.horizontal]);
    expect(heard[Axis.vertical]![1], contains('Q1'));
    semantics.dispose();
  });

  group('interaction down the chart', () {
    testWidgets('tapOnly: a tap picks, a drag goes to the card', (
      tester,
    ) async {
      await tester.pumpWidget(
        card.chart(interaction: RawChartInteraction.tapOnly),
      );
      await tester.tapAt(const Offset(150, 75));
      await tester.pump();
      expect(card.last, _p(0, 1));
      expect(card.taps, 0);
      await tester.dragFrom(const Offset(80, 20), const Offset(0, 100));
      await tester.pump();
      expect(card.drags, 1);
      expect(card.last, _p(0, 1));
    });

    testWidgets('dragOnly: a tap goes to the card, a drag scrubs', (
      tester,
    ) async {
      await tester.pumpWidget(
        card.chart(interaction: RawChartInteraction.dragOnly),
      );
      await tester.tapAt(const Offset(80, 75));
      await tester.pump();
      expect(card.taps, 1);
      expect(card.picked, isEmpty);
      final finger = await tester.startGesture(const Offset(80, 20));
      await finger.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(card.last, isNotNull);
      await finger.up();
      expect(card.drags, 0);
    });

    testWidgets('hoverOnly: both go to the card', (tester) async {
      await tester.pumpWidget(
        card.chart(interaction: RawChartInteraction.hoverOnly),
      );
      await tester.tapAt(const Offset(80, 75));
      await tester.dragFrom(const Offset(80, 20), const Offset(0, 100));
      await tester.pump();
      expect(card.taps, 1);
      expect(card.drags, 1);
      expect(card.picked, isEmpty);
    });
  });

  testWidgets('tapOnly across: a tap picks, a horizontal drag goes to the '
      'card', (tester) async {
    await tester.pumpWidget(
      card.chart(
        direction: Axis.horizontal,
        interaction: RawChartInteraction.tapOnly,
      ),
    );
    await tester.tapAt(const Offset(150, 75));
    await tester.pump();
    expect(card.last, isNotNull);
    expect(card.taps, 0);
    await tester.dragFrom(const Offset(20, 75), const Offset(200, 0));
    await tester.pump();
    expect(card.drags, 1);
  });

  test('debugFillProperties names the direction', () {
    final builder = DiagnosticPropertiesBuilder();
    RawChart(
      semanticLabel: 'Sales',
      series: _series,
      direction: Axis.vertical,
      builder: (context, d) => const SizedBox(),
    ).debugFillProperties(builder);
    expect(
      builder.properties.where((p) => p.name == 'direction').single.toString(),
      'direction: vertical',
    );
  });
}
