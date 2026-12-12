// A chart inside a card that opens on a tap: which touches and clicks the
// chart keeps (RawChartInteraction), the card hearing the rest; a mouse's
// hover and the keyboard pick in each.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _series = [
  RawChartSeries(
    label: 'Revenue',
    points: [
      RawChartPoint(0, 820),
      RawChartPoint(1, 1240),
      RawChartPoint(2, 1640),
      RawChartPoint(3, 1100),
    ],
  ),
];

class _Card {
  int taps = 0;
  int drags = 0;
  final List<Object?> picked = [];
  final FocusNode node = FocusNode();

  // The chart in a 300 by 150 card that hears taps and, when [swipes],
  // horizontal drags.
  Widget around(Widget chart, {bool swipes = false}) => Align(
    alignment: Alignment.topLeft,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps++,
      onHorizontalDragStart: swipes ? (_) => drags++ : null,
      child: SizedBox(width: 300, height: 150, child: chart),
    ),
  );

  Widget chart(RawChartInteraction? interaction, {bool swipes = false}) =>
      around(
        interaction == null
            ? RawChart(
                semanticLabel: 'Revenue',
                series: _series,
                focusNode: node,
                onActivePointChanged: picked.add,
                builder: (context, d) => const SizedBox.expand(),
              )
            : RawChart(
                semanticLabel: 'Revenue',
                series: _series,
                focusNode: node,
                interaction: interaction,
                onActivePointChanged: picked.add,
                builder: (context, d) => const SizedBox.expand(),
              ),
        swipes: swipes,
      );

  Widget pie(RawChartInteraction interaction) => around(
    RawPieChart(
      semanticLabel: 'Spending',
      slices: const [
        RawPieSlice(label: 'Rent', value: 3),
        RawPieSlice(label: 'Food', value: 1),
      ],
      focusNode: node,
      interaction: interaction,
      onActiveSliceChanged: picked.add,
      builder: (context, d) => const SizedBox.expand(),
    ),
  );

  Widget heatmap(RawChartInteraction interaction) => around(
    RawHeatmap(
      semanticLabel: 'Commits',
      values: const [
        [1, 2, 3],
        [4, 5, 6],
        [7, 8, 9],
      ],
      rowLabels: const ['Mon', 'Tue', 'Wed'],
      columnLabels: const ['9 AM', '10 AM', '11 AM'],
      focusNode: node,
      interaction: interaction,
      onActiveCellChanged: picked.add,
      builder: (context, d) => const SizedBox.expand(),
    ),
  );

  Object? get last => picked.isEmpty ? null : picked.last;

  bool get anyPick => picked.any((p) => p != null);
}

// Inside the chart, off its middle so a pie's tap lands in a slice.
Offset _in(WidgetTester tester) =>
    tester.getCenter(find.byType(SizedBox).first) + const Offset(10, -30);

// A mouse comes in, rests at [at] and goes.
Future<void> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pump();
  await mouse.removePointer();
  await tester.pump();
}

void main() {
  late _Card card;
  setUp(() => card = _Card());
  tearDown(() => card.node.dispose());

  group('RawChart', () {
    testWidgets('by default a tap picks and stays with the chart: the card '
        'hears neither a touch nor a click', (tester) async {
      await tester.pumpWidget(harness(card.chart(null)));
      await tester.tapAt(_in(tester));
      await tester.pump();
      expect(card.taps, 0);
      expect(card.last, isA<RawChartPointRef>());
      await tester.tapAt(_in(tester), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(card.taps, 0);
    });

    testWidgets('dragOnly: a tap and a click reach the card and pick '
        'nothing; a drag still scrubs', (tester) async {
      await tester.pumpWidget(
        harness(card.chart(RawChartInteraction.dragOnly)),
      );
      await tester.tapAt(_in(tester));
      await tester.pump();
      expect(card.taps, 1);
      expect(card.picked, isEmpty);
      await tester.tapAt(_in(tester), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(card.taps, 2);
      expect(card.picked, isEmpty);

      final finger = await tester.startGesture(_in(tester));
      await finger.moveBy(const Offset(40, 0));
      await finger.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(card.last, isA<RawChartPointRef>());
      await finger.up();
      await tester.pump();
      expect(card.taps, 2);
    });

    testWidgets('a finger lifting after a drag on the web picks nothing', (
      tester,
    ) async {
      await tester.pumpWidget(harness(card.chart(null)));
      final from = _in(tester);
      await tester.dragFrom(from, const Offset(60, 0));
      await tester.pump();
      expect(card.last, isNull);

      await fingerLifts(tester, from + const Offset(60, 0));
      expect(card.last, isNull);
    });

    testWidgets('hoverOnly: taps and drags reach the card; a hover and the '
        'keyboard still pick', (tester) async {
      await tester.pumpWidget(
        harness(card.chart(RawChartInteraction.hoverOnly, swipes: true)),
      );
      await tester.tapAt(_in(tester));
      await tester.dragFrom(_in(tester), const Offset(80, 0));
      await tester.pump();
      expect(card.taps, 1);
      expect(card.drags, 1);
      expect(card.picked, isEmpty);

      await _hover(tester, _in(tester));
      expect(card.picked.whereType<RawChartPointRef>(), isNotEmpty);

      card.picked.clear();
      card.node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(card.last, isA<RawChartPointRef>());
    });

    testWidgets('a screen reader hears the same chart and gets the same '
        'actions in each', (tester) async {
      final semantics = tester.ensureSemantics();
      SemanticsData data() => tester
          .getSemantics(find.bySemanticsLabel('Revenue'))
          .getSemanticsData();
      await tester.pumpWidget(harness(card.chart(null)));
      final before = data();
      for (final interaction in RawChartInteraction.values) {
        await tester.pumpWidget(harness(card.chart(interaction)));
        final now = data();
        expect(now.value, before.value);
        expect(now.actions, before.actions);
        expect(now.customSemanticsActionIds, before.customSemanticsActionIds);
      }
      semantics.dispose();
    });

    test('debugFillProperties names a change of interaction', () {
      final builder = DiagnosticPropertiesBuilder();
      RawChart(
        semanticLabel: 'Revenue',
        series: _series,
        interaction: RawChartInteraction.dragOnly,
        builder: (context, d) => const SizedBox(),
      ).debugFillProperties(builder);
      expect(
        builder.properties
            .where((p) => p.name == 'interaction')
            .single
            .toString(),
        'interaction: dragOnly',
      );
    });
  });

  for (final (name, build) in [
    ('RawPieChart', (_Card c, RawChartInteraction i) => c.pie(i)),
    ('RawHeatmap', (_Card c, RawChartInteraction i) => c.heatmap(i)),
  ]) {
    group(name, () {
      testWidgets('tapAndDrag keeps the tap: it picks, the card hears '
          'nothing', (tester) async {
        await tester.pumpWidget(
          harness(build(card, RawChartInteraction.tapAndDrag)),
        );
        await tester.tapAt(_in(tester));
        await tester.pump();
        expect(card.taps, 0);
        expect(card.last, isNotNull);
      });

      testWidgets('dragOnly and hoverOnly let the tap through; a hover and '
          'the keyboard still pick', (tester) async {
        for (final interaction in [
          RawChartInteraction.dragOnly,
          RawChartInteraction.hoverOnly,
        ]) {
          card.taps = 0;
          card.picked.clear();
          await tester.pumpWidget(harness(build(card, interaction)));
          await tester.tapAt(_in(tester));
          await tester.pump();
          expect(card.taps, 1, reason: '$interaction');
          expect(card.picked, isEmpty, reason: '$interaction');
          await _hover(tester, _in(tester));
          expect(card.anyPick, isTrue, reason: '$interaction');

          card.picked.clear();
          card.node.requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          expect(card.last, isNotNull, reason: '$interaction');
          card.node.unfocus();
          await tester.pump();
        }
      });
    });
  }

  testWidgets('RawGauge takes no tap: the card hears it', (tester) async {
    await tester.pumpWidget(
      harness(
        card.around(
          RawGauge(
            value: 50,
            max: 100,
            semanticLabel: 'Speed',
            builder: (context, d) => const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.tapAt(_in(tester));
    await tester.tapAt(_in(tester), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(card.taps, 2);
  });
}
