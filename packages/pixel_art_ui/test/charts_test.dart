import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _days = ['Mon', 'Tue', 'Wed'];

Widget _wide(Widget child, {int art = 150}) => Builder(
  builder: (context) =>
      SizedBox(width: PixelGrid.of(context).art(art), child: child),
);

Color? _ink(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text).first).style?.color;

void main() {
  // The real faces: the fit of words in a ring depends on their widths.
  setUpAll(pixelLoadFonts);

  group('PixelBarChart', () {
    testWidgets('says its name; the arrows pick, the readout shows', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      PixelChartPoint? picked;
      await tester.pumpWidget(
        host(
          _wide(
            PixelBarChart(
              semanticLabel: 'Hours by day',
              labels: _days,
              valueFormat: const PixelChartValueFormat(suffix: ' h'),
              onActivePointChanged: (p) => picked = p,
              series: const [
                PixelChartSeries('Hours', [4.5, 6, 0]),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Hours by day'), findsOneWidget);
      expect(find.text('4.5 h'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(picked, const PixelChartPoint(0, 0));
      expect(find.text('4.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(picked, const PixelChartPoint(0, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(picked, isNull);
      handle.dispose();
    });

    testWidgets('tap only: a tap picks, a drag scrolls the list', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      PixelChartPoint? picked;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            height: 300,
            child: ListView(
              controller: scroll,
              children: [
                PixelBarChart(
                  semanticLabel: 'Hours by day',
                  labels: _days,
                  interaction: PixelChartInteraction.tapOnly,
                  onActivePointChanged: (p) => picked = p,
                  series: const [
                    PixelChartSeries('Hours', [4, 6, 2]),
                  ],
                ),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      );
      await tester.drag(find.byType(PixelBarChart), const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(picked, isNull);
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PixelBarChart));
      await tester.pumpAndSettle();
      expect(picked, isNotNull);
    });

    testWidgets('as rows: names down the reading start, mirrored', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            _wide(
              const PixelBarChart(
                horizontal: true,
                semanticLabel: 'Tasks by list',
                labels: ['Studio', 'Errands'],
                series: [
                  PixelChartSeries('Tasks', [12, 5]),
                ],
              ),
            ),
          ),
        );
        expect(
          tester.getCenter(find.text('Studio')).dy,
          lessThan(tester.getCenter(find.text('Errands')).dy),
        );
        final chart = tester.getRect(find.byType(PixelBarChart));
        expect(
          tester.getCenter(find.text('Studio')).dx < chart.center.dx,
          !rtl,
        );
      }
    });

    testWidgets('with nothing to show, says so', (tester) async {
      await tester.pumpWidget(
        host(
          _wide(
            const PixelBarChart(
              semanticLabel: 'Hours by day',
              labels: _days,
              series: [
                PixelChartSeries('Hours', [null, null, null]),
              ],
            ),
          ),
        ),
      );
      expect(find.text('No results'), findsOneWidget);
      expect(find.bySemanticsLabel('Hours by day, No results'), findsOneWidget);
    });
  });

  testWidgets('line, area and scatter build, with a legend for two series', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SingleChildScrollView(
          child: _wide(
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelLineChart(
                  semanticLabel: 'Line',
                  labels: _days,
                  series: [
                    PixelChartSeries('Focus', [4, null, 2]),
                    PixelChartSeries('Meetings', [1, 3, 2]),
                  ],
                ),
                PixelAreaChart(
                  semanticLabel: 'Area',
                  labels: _days,
                  series: [
                    PixelChartSeries('Visits', [40, 65, 52]),
                  ],
                ),
                PixelScatterChart(
                  semanticLabel: 'Scatter',
                  series: [
                    PixelScatterSeries('Oak', [(2, 1.5), (5, 4.2)]),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Meetings'), findsOneWidget);
    expect(find.text('Visits'), findsNothing);
  });

  testWidgets('PixelDonutChart: the total, then the picked share', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const PixelDonutChart(
          semanticLabel: 'Notes by folder',
          centerLabel: 'Notes',
          legend: false,
          slices: [PixelChartSlice('Work', 15), PixelChartSlice('Home', 5)],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Notes by folder'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
  });

  testWidgets('PixelGauge says what it measures and its value', (tester) async {
    final handle = tester.ensureSemantics();
    for (final rtl in [false, true]) {
      await tester.pumpWidget(
        host(
          rtl: rtl,
          const PixelGauge(
            value: 72,
            max: 100,
            label: 'CPU',
            valueFormat: PixelChartValueFormat(suffix: '%'),
            semanticLabel: 'Processor load',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Processor load')),
        isSemantics(label: 'Processor load', value: '72%'),
      );
      expect(find.text('72%'), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('PixelHeatmap: the arrows pick a cell, its value is written', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const PixelHeatmap(
          semanticLabel: 'Commits',
          rowLabels: ['Mon', 'Tue'],
          columnLabels: ['9', '10', '11'],
          values: [
            [1, 0, 4],
            [2, 6, null],
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Commits'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Mon, 9, 1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Tue, 9, 2'), findsOneWidget);
  });

  testWidgets('PixelSparkline says its label, or nothing', (tester) async {
    await tester.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelSparkline(values: [3, 5, 4], semanticLabel: 'Up this week'),
            PixelSparkline(values: []),
            PixelSparkline(values: [2]),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Up this week'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('PixelStat', () {
    testWidgets('says its label, figure, change and comparison', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const PixelStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '8%',
            trend: PixelStatTrend.up,
            comparison: 'vs last week',
          ),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Revenue'));
      expect(node.value, contains(r'$12,400'));
      expect(node.value, contains('8%'));
      expect(node.value, contains('vs last week'));
      handle.dispose();
    });

    testWidgets('in a row, a long figure steps down to fit its tile', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _wide(
            art: 130,
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: PixelStat(label: 'Open', value: '12'),
                ),
                PixelGapX(4),
                Expanded(
                  child: PixelStat(label: 'Words', value: '1,204,880'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final short = tester.getSize(find.text('12'));
      final long = tester.getSize(find.text('1,204,880'));
      expect(long.height, lessThan(short.height));
      // Inside its tile.
      final tile = tester.getRect(find.byType(PixelStat).last);
      final figure = tester.getRect(find.text('1,204,880'));
      expect(figure.left, greaterThanOrEqualTo(tile.left));
      expect(figure.right, lessThanOrEqualTo(tile.right));
    });
  });

  group('PixelChatBubble', () {
    testWidgets('yours at the reading end, theirs at the start', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            _wide(
              const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PixelChatBubble(
                    side: PixelChatSide.incoming,
                    sender: 'Maya',
                    text: 'Printed?',
                  ),
                  PixelChatBubble(side: PixelChatSide.outgoing, text: 'Yes'),
                ],
              ),
            ),
          ),
        );
        expect(find.text('Maya'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Printed?')).dx <
              tester.getCenter(find.text('Yes')).dx,
          !rtl,
        );
      }
    });

    testWidgets('a failed message says so and offers another try', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var tries = 0;
      await tester.pumpWidget(
        host(
          _wide(
            PixelChatBubble(
              side: PixelChatSide.outgoing,
              text: 'Sending the proof',
              status: PixelChatStatus.failed,
              onRetry: () => tries++,
            ),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('^You, Sending the proof')),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      expect(tries, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(tries, 2);
      // One button a screen reader finds inside the message.
      final retry = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().label == 'Try again',
      );
      expect(
        retry.evaluate().single.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      tester.semantics.tap(retry);
      expect(tries, 3);
      handle.dispose();
    });
  });

  testWidgets('style: the theme slot, then the instance', (tester) async {
    const themed = Color(0xFF123456);
    const own = Color(0xFF654321);
    Widget chart(PixelStyle? style) => _wide(
      PixelBarChart(
        semanticLabel: 'Hours',
        labels: _days,
        style: style,
        series: const [
          PixelChartSeries('Hours', [4, 6, 2]),
        ],
      ),
    );
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData(
          chartStyle: const PixelStyle(
            foregroundColor: WidgetStatePropertyAll(themed),
          ),
          statStyle: const PixelStyle(
            foregroundColor: WidgetStatePropertyAll(themed),
          ),
          chatBubbleStyle: const PixelStyle(
            foregroundColor: WidgetStatePropertyAll(themed),
          ),
        ),
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              chart(null),
              const PixelStat(label: 'Open', value: '12'),
              const PixelChatBubble(side: PixelChatSide.incoming, text: 'Hi'),
            ],
          ),
        ),
      ),
    );
    expect(_ink(tester, 'Mon'), themed);
    expect(_ink(tester, '12'), themed);
    expect(_ink(tester, 'Hi'), themed);
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData(
          chartStyle: const PixelStyle(
            foregroundColor: WidgetStatePropertyAll(themed),
          ),
        ),
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              chart(
                const PixelStyle(foregroundColor: WidgetStatePropertyAll(own)),
              ),
              const PixelStat(
                label: 'Open',
                value: '12',
                style: PixelStyle(foregroundColor: WidgetStatePropertyAll(own)),
              ),
              const PixelChatBubble(
                side: PixelChatSide.incoming,
                text: 'Hi',
                style: PixelStyle(foregroundColor: WidgetStatePropertyAll(own)),
              ),
            ],
          ),
        ),
      ),
    );
    expect(_ink(tester, 'Mon'), own);
    expect(_ink(tester, '12'), own);
    expect(_ink(tester, 'Hi'), own);
  });

  testWidgets('whole art pixels at every density and at 200%', (tester) async {
    for (final dpr in dprs) {
      for (final scale in [1.0, 2.0]) {
        for (final rtl in [false, true]) {
          setView(tester, dpr, const Size(900, 4000));
          await tester.pumpWidget(
            host(
              textScale: scale,
              rtl: rtl,
              reduce: true,
              alignment: Alignment.topLeft,
              SingleChildScrollView(
                child: _wide(
                  art: 171,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PixelBarChart(
                        semanticLabel: 'Bars',
                        labels: _days,
                        series: [
                          PixelChartSeries('A', [4, 0, null]),
                          PixelChartSeries('B', [1, 3, 2]),
                        ],
                      ),
                      const PixelBarChart(
                        horizontal: true,
                        semanticLabel: 'Rows',
                        labels: _days,
                        series: [
                          PixelChartSeries('A', [4, 0, 2]),
                        ],
                      ),
                      const PixelAreaChart(
                        semanticLabel: 'Area',
                        labels: _days,
                        series: [
                          PixelChartSeries('A', [4, 6, 2]),
                        ],
                      ),
                      const PixelDonutChart(
                        semanticLabel: 'Donut',
                        slices: [
                          PixelChartSlice('Work', 15),
                          PixelChartSlice('Home', 5),
                        ],
                      ),
                      const PixelGauge(value: 0.4, label: 'CPU'),
                      const PixelHeatmap(
                        semanticLabel: 'Heat',
                        rowLabels: ['Mon', 'Tue'],
                        columnLabels: ['9', '10', '11'],
                        values: [
                          [1, 0, 4],
                          [2, 6, null],
                        ],
                      ),
                      const PixelSparkline(values: [1, 3, 2]),
                      const PixelStat(
                        label: 'Revenue',
                        value: r'$12,400',
                        change: '8%',
                        trend: PixelStatTrend.up,
                        history: [1, 2, 3],
                      ),
                      PixelChatBubble(
                        side: PixelChatSide.outgoing,
                        text: 'On the press now.',
                        status: PixelChatStatus.failed,
                        onRetry: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '$dpr x$scale rtl=$rtl',
          );
          expectWholeArt(tester, find.byType(Column).first, dpr);
        }
      }
    }
  });

  testWidgets('a fall is written with the minus sign', (tester) async {
    await tester.pumpWidget(
      host(
        const PixelStat(
          label: 'Refunds',
          value: r'$310',
          change: '25%',
          trend: PixelStatTrend.down,
        ),
      ),
    );
    final texts = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((text) => text.text.toPlainText())
        .join(' ');
    expect(texts, contains('\u221225%'));
  });
}
