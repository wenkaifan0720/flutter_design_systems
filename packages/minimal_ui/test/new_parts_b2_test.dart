// Round B2 parts in Minimal: the gauge, the heatmap and the scatter chart on
// ui_core's RawGauge, RawHeatmap and RawChart. Keyboard, semantics, right to
// left, 200% text, day and night.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: brightness,
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.minimalTheme.background,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: width, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

SemanticsData _data(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = ['9 AM', '10 AM', '11 AM', '12 PM', '1 PM', '2 PM'];
const _values = <List<double?>>[
  [1, 0, 4, 2, 3, 5],
  [2, 6, null, 1, 0, 2],
  [0, 3, 5, 6, 2, 1],
  [4, 2, 1, 0, 3, 6],
  [3, 5, 2, 4, null, 1],
];

Widget _heat({RawHeatmapCell? highlight}) => MinimalHeatmap.grid(
  semanticLabel: 'Commits',
  values: _values,
  rowLabels: _days,
  columnLabels: _hours,
  highlight: highlight,
);

const _series = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(4.0, 4.1),
      RawChartPoint(2.1, 3.9),
      RawChartPoint(2.6, 4.4),
      RawChartPoint(3.4, 5.2),
      RawChartPoint(4.8, 6.3),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [
      RawChartPoint(1.8, 6.5),
      RawChartPoint(3.0, 8.2),
      RawChartPoint(3.9, 7.4),
      RawChartPoint(5.2, 9.6),
    ],
  ),
];

Widget _scatter() => const MinimalScatterChart(
  semanticLabel: 'Height and weight',
  series: _series,
);

Widget _gauge({double value = 72, String label = 'Speed'}) => MinimalGauge(
  value: value,
  max: 120,
  high: 100,
  label: label,
  valueFormat: const RawChartValueFormat(suffix: ' km/h'),
);

void main() {
  group('MinimalGauge', () {
    testWidgets('one node: its label and the reading with its unit', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(Center(child: _gauge())));
      expect(_data(tester, 'Speed').value, '72 km/h');
      expect(find.text('72 km/h'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('with no unit it reads as a share of the scale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const Center(child: MinimalGauge(value: 0.6, label: 'Storage'))),
      );
      expect(_data(tester, 'Storage').value, '60%');
      expect(find.text('60%'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a reading past the scale is held at its end', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(Center(child: _gauge(value: 140))));
      expect(_data(tester, 'Speed').value, '120 km/h');
      handle.dispose();
    });

    for (final (name, brightness, direction, scale) in [
      ('day', Brightness.light, TextDirection.ltr, 1.0),
      ('night', Brightness.dark, TextDirection.ltr, 1.0),
      ('right to left', Brightness.light, TextDirection.rtl, 1.0),
      ('200% text, day', Brightness.light, TextDirection.ltr, 2.0),
      ('200% text, night', Brightness.dark, TextDirection.ltr, 2.0),
    ]) {
      testWidgets('draws without overflow: $name', (tester) async {
        await tester.pumpWidget(
          host(
            Row(
              children: [
                _gauge(),
                _gauge(value: 110, label: 'Over'),
              ],
            ),
            brightness: brightness,
            direction: direction,
            scale: scale,
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('MinimalHeatmap.grid', () {
    testWidgets('one Tab stop; the arrows pick cells, passing empty ones', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_heat()));
      expect(_data(tester, 'Commits').value, contains('lowest 0'));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_data(tester, 'Commits').value, 'Mon, 9 AM: 1');
      expect(find.text('Mon, 9 AM'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_data(tester, 'Commits').value, 'Tue, 10 AM: 6');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_data(tester, 'Commits').value, 'Tue, 12 PM: 1');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(_data(tester, 'Commits').value, 'Fri, 2 PM: 1');
      await _key(tester, LogicalKeyboardKey.home);
      expect(_data(tester, 'Commits').value, 'Fri, 9 AM: 3');
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Fri, 9 AM'), findsNothing);
      handle.dispose();
    });

    testWidgets('right to left, Left reads on', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_heat(), direction: TextDirection.rtl));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_data(tester, 'Commits').value, 'Mon, 10 AM: 0');
      handle.dispose();
    });

    testWidgets('a mouse shows the cell under it', (tester) async {
      await tester.pumpWidget(host(_heat()));
      final box = tester.getRect(find.byType(RawHeatmap));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      // The last column's bottom cell, Fri 2 PM.
      await mouse.moveTo(box.topRight + Offset(-4, box.height * 0.6));
      await tester.pumpAndSettle();
      expect(find.textContaining(', 2 PM'), findsOneWidget);
      await mouse.removePointer();
    });

    for (final (name, brightness, direction, scale) in [
      ('night', Brightness.dark, TextDirection.ltr, 1.0),
      ('200% text, day', Brightness.light, TextDirection.ltr, 2.0),
      (
        '200% text, night, right to left',
        Brightness.dark,
        TextDirection.rtl,
        2.0,
      ),
    ]) {
      testWidgets('draws without overflow: $name', (tester) async {
        await tester.pumpWidget(
          host(
            _heat(highlight: const RawHeatmapCell(2, 3)),
            brightness: brightness,
            direction: direction,
            scale: scale,
          ),
        );
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('MinimalScatterChart', () {
    testWidgets('Right steps a series in x order, Up goes to the next series', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_scatter()));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_data(tester, 'Height and weight').value, '2.1, Cats: 3.9');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_data(tester, 'Height and weight').value, '2.6, Cats: 4.4');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_data(tester, 'Height and weight').value, '3, Dogs: 8.2');
      expect(find.text('Dogs'), findsWidgets);
      handle.dispose();
    });

    testWidgets('a mouse picks the nearest point', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_scatter()));
      final box = tester.getRect(find.byType(RawChart));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      // The top end corner: the last dog, the highest point.
      await mouse.moveTo(box.topRight + const Offset(-12, 12));
      await tester.pumpAndSettle();
      expect(_data(tester, 'Height and weight').value, contains('Dogs: 9.6'));
      await mouse.removePointer();
      handle.dispose();
    });

    testWidgets('no points: its words, one node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const MinimalScatterChart(semanticLabel: 'Nothing yet', series: []),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Nothing yet')), findsOneWidget);
      handle.dispose();
    });

    for (final (name, brightness, direction, scale) in [
      ('night', Brightness.dark, TextDirection.ltr, 1.0),
      ('right to left', Brightness.light, TextDirection.rtl, 1.0),
      ('200% text, day', Brightness.light, TextDirection.ltr, 2.0),
      (
        '200% text, night, right to left',
        Brightness.dark,
        TextDirection.rtl,
        2.0,
      ),
    ]) {
      testWidgets('draws without overflow: $name', (tester) async {
        await tester.pumpWidget(
          host(
            _scatter(),
            brightness: brightness,
            direction: direction,
            scale: scale,
          ),
        );
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('MinimalHeatmap, the contribution grid', () {
    testWidgets('says the record; the arrows pick days in its words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          MinimalHeatmap(
            levels: [for (var i = 0; i < 28; i++) i % 3],
            today: 20,
            legend: true,
          ),
        ),
      );
      final node = find.bySemanticsLabel(RegExp('of 28'));
      expect(node, findsOneWidget);
      expect(tester.getSemantics(node).getSemanticsData().value, '4 weeks');
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(
        tester.getSemantics(node).getSemanticsData().value,
        'Mo, Week 1: Not kept',
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(
        tester.getSemantics(node).getSemanticsData().value,
        'Tu, Week 1: Partly kept',
      );
      expect(find.text('Tu, Week 1'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'keeps its size: 11 px squares on 3 px gaps, shrinking to fit',
      (tester) async {
        await tester.pumpWidget(
          host(MinimalHeatmap(levels: List.filled(28, 1))),
        );
        // Four weeks of 11 px squares and the 3 px gaps between them.
        expect(tester.getSize(find.byType(RawHeatmap)), const Size(53, 95));
        await tester.pumpWidget(
          host(MinimalHeatmap(levels: List.filled(364, 1)), width: 300),
        );
        expect(
          tester.getSize(find.byType(RawHeatmap)).width,
          lessThanOrEqualTo(300),
        );
      },
    );
  });

  group('in a card that opens on a tap', () {
    for (final (name, chart) in [
      (
        'heatmap',
        (RawChartInteraction interaction) => MinimalHeatmap.grid(
          semanticLabel: 'Commits',
          values: _values,
          rowLabels: _days,
          columnLabels: _hours,
          interaction: interaction,
        ),
      ),
      (
        'scatter chart',
        (RawChartInteraction interaction) => MinimalScatterChart(
          semanticLabel: 'Height and weight',
          series: _series,
          interaction: interaction,
        ),
      ),
    ]) {
      testWidgets(
        '$name: a tap picks, or with dragOnly and hoverOnly opens the card',
        (tester) async {
          var opened = 0;
          Future<void> tapIn(RawChartInteraction interaction) async {
            await tester.pumpWidget(
              host(
                GestureDetector(
                  onTap: () => opened++,
                  child: chart(interaction),
                ),
              ),
            );
            await tester.tapAt(
              tester.getCenter(
                find
                    .byWidgetPredicate((w) => w is RawHeatmap || w is RawChart)
                    .first,
              ),
            );
            await tester.pumpAndSettle();
          }

          await tapIn(RawChartInteraction.tapAndDrag);
          expect(opened, 0);
          await tapIn(RawChartInteraction.dragOnly);
          expect(opened, 1);
          await tapIn(RawChartInteraction.hoverOnly);
          expect(opened, 2);
        },
      );
    }
  });
}
