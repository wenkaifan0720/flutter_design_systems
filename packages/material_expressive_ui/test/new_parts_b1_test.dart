// Round B1 parts in Expressive: the stat tile and the chat bubble on ui_core's
// RawStat and RawChatMessage. Keyboard, semantics, right to left, 200% text.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
  pageRouteBuilder: expressivePages,
  home: ExpressiveHost(
    theme: ExpressiveThemeData.baseline(brightness),
    brightness: brightness,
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

ExpressiveMessageStatus? _status(RawChatStatus? s) => switch (s) {
  RawChatStatus.sending => ExpressiveMessageStatus.sending,
  RawChatStatus.sent || RawChatStatus.delivered => ExpressiveMessageStatus.sent,
  RawChatStatus.read => ExpressiveMessageStatus.read,
  RawChatStatus.failed => ExpressiveMessageStatus.failed,
  null => null,
};

ExpressiveMessagePosition _position(RawChatRunPosition p) => switch (p) {
  RawChatRunPosition.single => ExpressiveMessagePosition.single,
  RawChatRunPosition.first => ExpressiveMessagePosition.first,
  RawChatRunPosition.middle => ExpressiveMessagePosition.middle,
  RawChatRunPosition.last => ExpressiveMessagePosition.last,
};

SemanticsData _data(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

void main() {
  group('ExpressiveStat', () {
    testWidgets(
      'reads as one sentence: the label, then the figure, change, comparison and footnote',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            ExpressiveStat(
              label: const Text('Revenue'),
              value: 0,
              format: (_) => r'$12,400',
              change: '12%',
              trend: ExpressiveTrend.up,
              supporting: const Text('vs last month'),
              footnote: 'Updated 5 min ago',
              history: const [3, 5, 4, 8],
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
          Column(
            children: [
              ExpressiveStat(
                label: const Text('Visits'),
                value: 0,
                format: (_) => '812',
                change: '3%',
                trend: ExpressiveTrend.down,
              ),
              ExpressiveStat(
                label: const Text('Errors'),
                value: 0,
                format: (_) => '4',
                change: '2',
                trend: ExpressiveTrend.down,
                increaseIsPositive: false,
              ),
              ExpressiveStat(
                label: const Text('Seats'),
                value: 0,
                format: (_) => '40',
              ),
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
      'a unit prints smaller on the number\'s line; the reader hears both',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const ExpressiveStat(
              label: Text('Sleep'),
              value: 7.5,
              fractionDigits: 1,
              unit: ' h',
            ),
          ),
        );
        final number = tester.widget<Text>(find.text('7.5'));
        final unit = tester.widget<Text>(find.text(' h'));
        expect(unit.style!.fontSize!, lessThan(number.style!.fontSize!));
        expect(
          tester.getBottomLeft(find.text(' h')).dy,
          moreOrLessEquals(
            tester.getBottomLeft(find.text('7.5')).dy,
            epsilon: 6,
          ),
        );
        expect(_data(tester, find.bySemanticsLabel('Sleep')).value, '7.5 h');
        handle.dispose();
      },
    );

    testWidgets('figures side by side share their baseline', (tester) async {
      await tester.pumpWidget(
        host(
          width: 420,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: ExpressiveStat(
                  label: const Text(
                    'Active customers this quarter across every region',
                  ),
                  value: 0,
                  format: (_) => '1,204',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ExpressiveStat(
                  label: const Text('Churn'),
                  value: 0,
                  format: (_) => '2%',
                ),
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
          ExpressiveStat(
            label: const Text('Revenue'),
            value: 0,
            format: (_) => '12,400',
            change: '12%',
            trend: ExpressiveTrend.up,
            supporting: const Text('vs last month'),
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
            ExpressiveStat(
              label: const Text('Revenue this month'),
              value: 0,
              format: (_) => r'$12,400',
              change: '12%',
              trend: ExpressiveTrend.up,
              supporting: const Text('vs last month'),
              footnote: 'Updated 5 min ago',
              history: const [3, 5, 4, 8],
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
              child: ExpressiveStat(
                label: const Text('Umsatz'),
                value: 0,
                format: (_) => '4,2k',
                change: '12 %',
                trend: ExpressiveTrend.up,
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

  group('ExpressiveMessageBubble', () {
    final at = DateTime(2026, 12, 10, 9, 41);

    testWidgets(
      'one sentence per message, incoming and outgoing, each status',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            Column(
              children: [
                ExpressiveMessageBubble(
                  text: const Text('On my way'),
                  semanticText: 'On my way',
                  side: ExpressiveMessageSide.incoming,
                  author: const Text('Ana'),
                  time: at,
                ),
                for (final status in RawChatStatus.values.where(
                  (s) => s != RawChatStatus.delivered,
                ))
                  ExpressiveMessageBubble(
                    text: Text('Sent as ${status.name}'),
                    semanticText: 'Sent as ${status.name}',
                    side: ExpressiveMessageSide.outgoing,
                    time: at,
                    status: _status(status),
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
            ExpressiveMessageBubble(
              text: const Text('See you at six'),
              semanticText: 'See you at six',
              side: ExpressiveMessageSide.outgoing,
              time: at,
              status: _status(RawChatStatus.failed),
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
                ExpressiveMessageBubble(
                  text: Text(messages[i].text),
                  semanticText: messages[i].text,
                  side: messages[i].from == 'me'
                      ? ExpressiveMessageSide.outgoing
                      : ExpressiveMessageSide.incoming,
                  author: Text(messages[i].from),
                  time: messages[i].at,
                  position: _position(runs[i]),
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
                ExpressiveMessageBubble(
                  text: Text('Hi'),
                  semanticText: 'Hi',
                  side: ExpressiveMessageSide.incoming,
                  author: Text('Ana'),
                ),
                ExpressiveMessageBubble(
                  text: Text('Hello'),
                  semanticText: 'Hello',
                  side: ExpressiveMessageSide.outgoing,
                ),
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
                ExpressiveMessageBubble(
                  text: const Text(
                    'A longer message that wraps over several lines at this size',
                  ),
                  semanticText: 'A longer message that wraps over several lines at this size',
                  side: ExpressiveMessageSide.incoming,
                  author: const Text('Ana'),
                  time: at,
                ),
                ExpressiveMessageBubble(
                  text: const Text('Fine by me'),
                  semanticText: 'Fine by me',
                  side: ExpressiveMessageSide.outgoing,
                  time: at,
                  status: _status(RawChatStatus.failed),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: ExpressiveStat(
                    label: const Text('Revenue'),
                    value: 1,
                    format: (_) => r'$12,400',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ExpressiveStat(
                    label: const Text('Revenue'),
                    value: 1,
                    format: (_) => r'$1,234,567,890,123',
                    change: '12%',
                    trend: ExpressiveTrend.up,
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
        RawContextMenu(
          menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
          itemBuilder: (context, entry, level, states) => Text(entry.label),
          surfaceBuilder: (context, info, items) =>
              Column(mainAxisSize: MainAxisSize.min, children: items),
          mergeSemantics: true,
          child: ExpressiveMessageBubble(
            text: const Text('On my way'),
            semanticText: 'On my way',
            side: ExpressiveMessageSide.incoming,
            author: const Text('Ana'),
            time: at,
          ),
        ),
      ),
    );
    final data = tester
        .getSemantics(find.byType(ExpressiveMessageBubble))
        .getSemanticsData();
    expect(data.label, contains('On my way'));
    expect(data.hasAction(SemanticsAction.longPress), isTrue);
    expect(data.customSemanticsActionIds, isNotEmpty, reason: 'Show menu');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
