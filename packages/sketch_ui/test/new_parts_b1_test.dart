// Round B1 parts in Sketch: the stat tile and the chat bubble on ui_core's
// RawStat and RawChatMessage. Keyboard, semantics, right to left, 200% text.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/plain_page.dart';

import 'package:ui_core/ui_core.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: sketchPages,
  home: SketchTheme(
    data: SketchThemeData.of(brightness),
    child: Builder(
      builder: (context) => MediaQuery(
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

SemanticsData _data(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

void main() {
  group('SketchStat', () {
    testWidgets(
      'reads as one sentence: the label, then the figure, change, comparison and footnote',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const SketchStat(
              label: Text('Revenue'),
              value: Text(r'$12,400'),
              change: '12%',
              trend: RawStatTrend.up,
              note: Text('vs last month'),
              footnote: 'Updated 5 min ago',
              history: [3, 5, 4, 8],
              historySummary: 'rising for 4 weeks',
            ),
          ),
        );
        final data = _data(tester, find.bySemanticsLabel('Revenue'));
        expect(
          data.value,
          r'$12,400, up 12%, vs last month, rising for 4 weeks, Updated 5 min ago',
        );
        handle.dispose();
      },
    );

    testWidgets('a fall, a fall that is good, and no change', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              SketchStat(
                label: Text('Visits'),
                value: Text('812'),
                change: '3%',
                trend: RawStatTrend.down,
              ),
              SketchStat(
                label: Text('Errors'),
                value: Text('4'),
                change: '2',
                trend: RawStatTrend.down,
                increaseIsPositive: false,
              ),
              SketchStat(label: Text('Seats'), value: Text('40')),
            ],
          ),
        ),
      );
      expect(
        _data(tester, find.bySemanticsLabel('Visits')).value,
        '812, down 3%',
      );
      expect(_data(tester, find.bySemanticsLabel('Errors')).value, '4, down 2');
      expect(_data(tester, find.bySemanticsLabel('Seats')).value, '40');
      handle.dispose();
    });

    testWidgets(
      'a figure that is not a Text keeps its merged words; with semantic words it says the sentence',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const SketchStat(
              label: Text('Streak'),
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('12'), Text(' days')],
              ),
            ),
          ),
        );
        expect(find.bySemanticsLabel(RegExp('Streak')), findsOneWidget);
        await tester.pumpWidget(
          host(
            const SketchStat(
              label: Text('Streak'),
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('12'), Text(' days')],
              ),
              semanticValue: '12 days',
              change: '3',
              trend: RawStatTrend.up,
            ),
          ),
        );
        expect(
          _data(tester, find.bySemanticsLabel('Streak')).value,
          '12 days, up 3',
        );
        handle.dispose();
      },
    );

    testWidgets('figures side by side share their baseline', (tester) async {
      await tester.pumpWidget(
        host(
          width: 420,
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: SketchStat(
                  label: Text(
                    'Active customers this quarter across every region',
                  ),
                  value: Text('1,204'),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: SketchStat(label: Text('Churn'), value: Text('2%')),
              ),
            ],
          ),
        ),
      );
      final values = find.byType(RawStatValue);
      expect(values, findsNWidgets(2));
      expect(
        tester.getBottomLeft(values.at(0)).dy,
        moreOrLessEquals(tester.getBottomLeft(values.at(1)).dy, epsilon: 1),
      );
    });

    testWidgets('right to left it mirrors and keeps its sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          direction: TextDirection.rtl,
          const SketchStat(
            label: Text('Revenue'),
            value: Text('12,400'),
            change: '12%',
            trend: RawStatTrend.up,
            note: Text('vs last month'),
          ),
        ),
      );
      final label = find.textContaining('Revenue');
      final figure = find.byType(RawStatValue);
      expect(
        tester.getTopRight(label).dx,
        moreOrLessEquals(tester.getTopRight(figure).dx, epsilon: 2),
      );
      expect(
        _data(tester, find.bySemanticsLabel('Revenue')).value,
        '12,400, up 12%, vs last month',
      );
      handle.dispose();
    });

    testWidgets('200% text wraps without overflow, day and night', (
      tester,
    ) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          host(
            brightness: b,
            scale: 2,
            width: 320,
            const SketchStat(
              label: Text('Revenue this month'),
              value: Text(r'$12,400'),
              change: '12%',
              trend: RawStatTrend.up,
              note: Text('vs last month'),
              footnote: 'Updated 5 min ago',
              history: [3, 5, 4, 8],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('German words for the change', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('de'),
              delegates: const [RawWidgetsLocalizations.delegate],
              child: const SketchStat(
                label: Text('Umsatz'),
                value: Text('4,2k'),
                change: '12 %',
                trend: RawStatTrend.up,
              ),
            ),
          ),
        ),
      );
      final value = _data(tester, find.bySemanticsLabel('Umsatz')).value;
      expect(value, startsWith('4,2k, '));
      expect(value, isNot(contains('up')));
      handle.dispose();
    });
  });

  group('SketchMessageBubble', () {
    final at = DateTime(2026, 12, 10, 9, 41);

    testWidgets(
      'one sentence per message, incoming and outgoing, each status',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            Column(
              children: [
                SketchMessageBubble(text: 'On my way', sender: 'Ana', time: at),
                for (final status in RawChatStatus.values)
                  SketchMessageBubble(
                    text: 'Sent as ${status.name}',
                    outgoing: true,
                    time: at,
                    status: status,
                  ),
              ],
            ),
          ),
        );
        expect(
          find.bySemanticsLabel('Ana, On my way, 9:41\u202FAM'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as sending, 9:41\u202FAM, Sending'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as sent, 9:41\u202FAM, Sent'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            'You, Sent as delivered, 9:41\u202FAM, Delivered',
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as read, 9:41\u202FAM, Read'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as failed, 9:41\u202FAM, Not sent'),
          findsOneWidget,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'a failed message offers Try again, by key and to a screen reader',
      (tester) async {
        final handle = tester.ensureSemantics();
        var tries = 0;
        await tester.pumpWidget(
          host(
            SketchMessageBubble(
              text: 'See you at six',
              outgoing: true,
              time: at,
              status: RawChatStatus.failed,
              onRetry: () => tries += 1,
            ),
          ),
        );
        // One button inside the message, and no action beside it.
        expect(
          tester
              .getSemantics(
                find.bySemanticsLabel(RegExp('^You, See you at six')),
              )
              .getSemanticsData()
              .customSemanticsActionIds,
          anyOf(isNull, isEmpty),
        );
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
        await tester.pump();
        expect(tries, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(tries, 2);
        handle.dispose();
      },
    );

    testWidgets('a run: the name over its first, the time under its last', (
      tester,
    ) async {
      final messages = [
        (from: 'Ana', text: 'Morning', at: at),
        (from: 'Ana', text: 'Coffee?', at: at.add(const Duration(minutes: 1))),
        (from: 'me', text: 'Yes', at: at.add(const Duration(minutes: 2))),
        (from: 'Ana', text: 'Later then', at: at.add(const Duration(hours: 3))),
      ];
      final runs = RawChatMessage.runPositionsOf(
        messages,
        senderOf: (m) => m.from,
        timeOf: (m) => m.at,
      );
      expect(runs, [
        RawChatRunPosition.first,
        RawChatRunPosition.last,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
      ]);
      await tester.pumpWidget(
        host(
          Column(
            children: [
              for (var i = 0; i < messages.length; i++)
                SketchMessageBubble(
                  text: messages[i].text,
                  outgoing: messages[i].from == 'me',
                  sender: messages[i].from,
                  time: messages[i].at,
                  position: runs[i],
                ),
            ],
          ),
        ),
      );
      expect(find.text('Ana'), findsNWidgets(2));
      expect(find.textContaining('9:41\u202FAM'), findsNothing);
      expect(find.textContaining('9:42\u202FAM'), findsOneWidget);
    });

    testWidgets('right to left the sides swap', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          host(
            direction: direction,
            const Column(
              children: [
                SketchMessageBubble(text: 'Hi', sender: 'Ana'),
                SketchMessageBubble(text: 'Hello', outgoing: true),
              ],
            ),
          ),
        );
        final mine = tester.getCenter(find.text('Hello')).dx;
        final theirs = tester.getCenter(find.text('Hi')).dx;
        expect(
          direction == TextDirection.ltr ? mine > theirs : mine < theirs,
          isTrue,
        );
      }
    });

    testWidgets('200% text wraps without overflow, day and night', (
      tester,
    ) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          host(
            brightness: b,
            scale: 2,
            width: 320,
            Column(
              children: [
                SketchMessageBubble(
                  text: 'A longer message that wraps over several lines at this size',
                  sender: 'Ana',
                  time: at,
                ),
                SketchMessageBubble(
                  text: 'Fine by me',
                  outgoing: true,
                  time: at,
                  status: RawChatStatus.failed,
                  onRetry: () {},
                ),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  // ui_core 3.5.0: a figure too long for its tile shrinks with
  // RawStatValue(fit: true), its baseline with it, so a row of tiles lined up
  // by baseline stays on one line.
  group('stat figure fit', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a long figure shrinks on the row baseline at ${scale}x', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            const Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: SketchStat(
                    label: Text('Revenue'),
                    value: Text(r'$12,400'),
                    change: '12%',
                    trend: RawStatTrend.up,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: SketchStat(
                    label: Text('Revenue'),
                    value: Text(r'$1,234,567,890,123'),
                    change: '12%',
                    trend: RawStatTrend.up,
                  ),
                ),
              ],
            ),
            width: 320,
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The drawn figure: its height (shrunk) and its baseline on screen.
        RenderBox figure(int i) => tester.renderObject<RenderBox>(
          find
              .descendant(
                of: find.byType(RawStatValue).at(i),
                matching: find.byType(RichText),
              )
              .first,
        );
        double height(RenderBox box) =>
            box.localToGlobal(Offset(0, box.size.height)).dy -
            box.localToGlobal(Offset.zero).dy;
        double baseline(RenderBox box) {
          final text = box as RenderParagraph;
          final painter = TextPainter(
            text: text.text,
            textDirection: text.textDirection,
            textScaler: text.textScaler,
            maxLines: text.maxLines,
            strutStyle: text.strutStyle,
            textHeightBehavior: text.textHeightBehavior,
          )..layout(maxWidth: text.size.width);
          final distance = painter.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          );
          painter.dispose();
          return box.localToGlobal(Offset(0, distance)).dy;
        }

        final short = figure(0), long = figure(1);
        expect(height(long), lessThan(height(short) - 1));
        expect(baseline(long), moreOrLessEquals(baseline(short), epsilon: 0.5));
      });
    }
  });

  testWidgets('a message in its context menu is one node with Show menu', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final at = DateTime(2026, 12, 10, 9, 41);
    await tester.pumpWidget(
      host(
        SketchContextMenu(
          items: [SketchMenuItem(label: 'Copy', onPressed: () {})],
          mergeSemantics: true,
          child: SketchMessageBubble(
            text: 'On my way',
            sender: 'Ana',
            time: at,
          ),
        ),
      ),
    );
    final data = tester
        .getSemantics(find.byType(SketchMessageBubble))
        .getSemanticsData();
    expect(data.label, contains('On my way'));
    expect(data.hasAction(SemanticsAction.longPress), isTrue);
    expect(data.customSemanticsActionIds, isNotEmpty, reason: 'Show menu');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
