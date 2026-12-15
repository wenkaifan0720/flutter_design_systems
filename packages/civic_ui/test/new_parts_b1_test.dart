// Round B part 1 in Civic (looks 5.2.0 on ui_core 3.5.0): the stat
// tile's one sentence, trends and sentiments, units on the figure's
// baseline, a row of figures on one line, a pressable stat; the chat
// bubble's sentence per status, Try again, its context menu, run spacing,
// right to left and large text.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawStat, RawWidgetsLocalizations;
import 'package:civic_ui/civic_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 390,
  double textScale = 1,
  Locale? locale,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SemanticsData _node(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

// A stat's own node: the one its RawStat makes.
SemanticsData _stat(WidgetTester tester, [Finder? of]) => _node(
  tester,
  find.descendant(
    of: of ?? find.byType(CivicKeyFigure),
    matching: find.byType(RawStat),
  ),
);

Widget _revenue({VoidCallback? onPressed}) => CivicKeyFigure(
  label: const Text('Revenue'),
  value: const Text(r'$12,400'),
  change: '12%',
  trend: RawStatTrend.up,
  comparison: 'vs last month',
  onPressed: onPressed,
);

final _at = DateTime(2026, 12, 10, 9, 41);

void main() {
  group('the stat', () {
    testWidgets('is one node: its name, then the figure, the change in words '
        'and the comparison', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _revenue());
      final data = _stat(tester);
      expect(data.label, 'Revenue');
      expect(data.value, r'$12,400, up 12%, vs last month');
      // Nothing inside is read on its own.
      expect(find.bySemanticsLabel(r'$12,400'), findsNothing);
      handle.dispose();
    });

    testWidgets('says a fall, a good fall and no change, and signs the '
        'change it draws', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            CivicKeyFigure(
              key: ValueKey('fall'),
              label: Text('Visits'),
              value: Text('820'),
              change: '3%',
              trend: RawStatTrend.down,
            ),
            CivicKeyFigure(
              key: ValueKey('refunds'),
              label: Text('Refunds'),
              value: Text('6'),
              change: '25%',
              trend: RawStatTrend.down,
              increaseIsPositive: false,
            ),
            CivicKeyFigure(
              key: ValueKey('held'),
              label: Text('Seats'),
              value: Text('40'),
              change: '0%',
              trend: RawStatTrend.flat,
              detail: Text('Updated 5 min ago'),
            ),
          ],
        ),
      );
      expect(
        _stat(tester, find.byKey(const ValueKey('fall'))).value,
        '820, down 3%',
      );
      expect(
        _stat(tester, find.byKey(const ValueKey('refunds'))).value,
        '6, down 25%',
      );
      expect(
        _stat(tester, find.byKey(const ValueKey('held'))).value,
        '40, no change, Updated 5 min ago',
      );
      // The sign is drawn: a change is never its colour alone.
      expect(
        find.textContaining('\u22123%', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('\u221225%', findRichText: true),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('speaks the reader\'s language', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _revenue(), locale: const Locale('de'));
      final value = _stat(tester).value;
      expect(value, startsWith(r'$12,400'));
      expect(value, isNot(contains('up 12%')));
      handle.dispose();
    });

    testWidgets('draws units smaller on the figure\'s line', (tester) async {
      await _pump(
        tester,
        const CivicKeyFigure(
          label: Text('Focus time'),
          value: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '15'),
                TextSpan(text: 'h', style: TextStyle(fontSize: 20)),
                TextSpan(text: ' 45'),
                TextSpan(text: 'm', style: TextStyle(fontSize: 20)),
              ],
            ),
          ),
        ),
      );
      final rich = tester.widget<RichText>(
        find.text('15h 45m', findRichText: true),
      );
      // Each run's text at its size, the size handed down to nested runs.
      final runs = <String, double>{};
      void walk(InlineSpan span, double size) {
        if (span is! TextSpan) return;
        final at = span.style?.fontSize ?? size;
        if (span.text case final text? when text.isNotEmpty) runs[text] = at;
        for (final child in span.children ?? const <InlineSpan>[]) {
          walk(child, at);
        }
      }

      walk(rich.text, 14);
      expect(runs['h'], lessThan(runs['15']!));
      expect(runs['m'], lessThan(runs[' 45']!));
    });

    testWidgets('stats in a baseline row line up on their figures when a '
        'label wraps', (tester) async {
      await _pump(
        tester,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: CivicKeyFigure(
                label: Text('Revenue'),
                value: Text('12,400'),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: CivicKeyFigure(
                label: Text(
                  'Average order value across every channel this month',
                ),
                value: Text('86'),
              ),
            ),
          ],
        ),
        width: 600,
      );
      final a = tester.getBottomLeft(find.text('12,400', findRichText: true));
      final b = tester.getBottomLeft(find.text('86', findRichText: true));
      expect((a.dy - b.dy).abs(), lessThan(1));
    });

    testWidgets('a pressable stat is one button saying the same sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var opened = 0;
      await _pump(tester, _revenue(onPressed: () => opened++));
      final data = _node(tester, find.byType(CivicKeyFigure));
      expect(data.label, contains('Revenue'));
      expect(data.value, contains('up 12%'));
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(find.byType(CivicKeyFigure));
      await tester.pumpAndSettle();
      expect(opened, 1);
      handle.dispose();
    });

    testWidgets('mirrors right to left and wraps at 200% text without '
        'overflow', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 220,
          child: CivicKeyFigure(
            label: Text('Revenue this quarter'),
            value: Text(r'$1,240,400'),
            change: '12%',
            trend: RawStatTrend.up,
            comparison: 'vs last quarter',
            history: [3, 5, 4, 0, 6, 8],
          ),
        ),
        direction: TextDirection.rtl,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final tile = tester.getRect(find.byType(CivicKeyFigure));
      final label = tester.getRect(
        find
            .textContaining(
              RegExp('revenue', caseSensitive: false),
              findRichText: true,
            )
            .first,
      );
      expect(tile.right - label.right, lessThan(tile.width / 3));
      final figure = tester.getRect(
        find.text(r'$1,240,400', findRichText: true),
      );
      expect(figure.left, greaterThanOrEqualTo(tile.left - .5));
      expect(figure.right, lessThanOrEqualTo(tile.right + .5));
    });
  });

  group('the chat bubble', () {
    testWidgets('works out runs from a list: another sender, a gap, a new '
        'day', (tester) async {
      final list = [
        ('ana', DateTime(2026, 12, 10, 9, 0)),
        ('ana', DateTime(2026, 12, 10, 9, 1)),
        ('ana', DateTime(2026, 12, 10, 9, 2)),
        ('me', DateTime(2026, 12, 10, 9, 3)),
        ('me', DateTime(2026, 12, 10, 9, 30)),
        ('me', DateTime(2026, 12, 11, 9, 31)),
      ];
      expect(
        RawChatMessage.runPositionsOf(
          list,
          senderOf: (m) => m.$1,
          timeOf: (m) => m.$2,
        ),
        [
          RawChatRunPosition.first,
          RawChatRunPosition.middle,
          RawChatRunPosition.last,
          RawChatRunPosition.single,
          RawChatRunPosition.single,
          RawChatRunPosition.single,
        ],
      );
    });

    testWidgets('says each message as one sentence, its status in words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            CivicMessageBubble(
              key: const ValueKey('in'),
              side: RawChatSide.incoming,
              text: 'On my way',
              sender: 'Ana',
              time: _at,
            ),
            for (final status in RawChatStatus.values)
              CivicMessageBubble(
                key: ValueKey(status),
                side: RawChatSide.outgoing,
                text: 'See you at six',
                time: _at,
                status: status,
              ),
          ],
        ),
      );
      expect(
        _node(tester, find.byKey(const ValueKey('in'))).label,
        'Ana, On my way, 9:41\u202fAM',
      );
      const words = {
        RawChatStatus.sending: 'Sending',
        RawChatStatus.sent: 'Sent',
        RawChatStatus.delivered: 'Delivered',
        RawChatStatus.read: 'Read',
        RawChatStatus.failed: 'Not sent',
      };
      for (final MapEntry(:key, :value) in words.entries) {
        expect(
          _node(tester, find.byKey(ValueKey(key))).label,
          'You, See you at six, 9:41\u202fAM, $value',
        );
        // The words are drawn too, not only heard.
        expect(find.text(value), findsWidgets);
      }
      handle.dispose();
    });

    testWidgets(
      'a failed message has Try again, one button a screen reader finds',
      (tester) async {
        final handle = tester.ensureSemantics();
        var tries = 0;
        await _pump(
          tester,
          CivicMessageBubble(
            side: RawChatSide.outgoing,
            text: 'See you at six',
            time: _at,
            status: RawChatStatus.failed,
            onRetry: () => tries++,
          ),
        );
        // One button inside the message, and no action beside it.
        expect(
          _node(
            tester,
            find.byType(CivicMessageBubble),
          ).customSemanticsActionIds,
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
        await tester.pumpAndSettle();
        expect(tries, 1);
        await tester.tap(find.text('Try again'));
        await tester.pumpAndSettle();
        expect(tries, 2);
        handle.dispose();
      },
    );

    testWidgets('a long press opens its context menu', (tester) async {
      var copied = 0;
      await _pump(
        tester,
        CivicContextMenu(
          entries: [RawMenuEntry(label: 'Copy', onPressed: () => copied++)],
          child: const CivicMessageBubble(
            side: RawChatSide.incoming,
            text: 'On my way',
            sender: 'Ana',
          ),
        ),
      );
      await tester.longPress(find.text('On my way'));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, 1);
      expect(find.text('Copy'), findsNothing);
    });

    for (final direction in TextDirection.values) {
      testWidgets('stands incoming at the start, outgoing at the end, at '
          'most four fifths wide (${direction.name})', (tester) async {
        await _pump(
          tester,
          const Column(
            children: [
              CivicMessageBubble(side: RawChatSide.incoming, text: 'On my way'),
              CivicMessageBubble(side: RawChatSide.outgoing, text: 'Great'),
              CivicMessageBubble(
                side: RawChatSide.outgoing,
                text:
                    'A long message that runs past the width of the screen '
                    'and wraps onto more lines, as long messages do',
              ),
            ],
          ),
          direction: direction,
        );
        final incoming = tester.getRect(find.text('On my way'));
        final outgoing = tester.getRect(find.text('Great'));
        final rtl = direction == TextDirection.rtl;
        expect(incoming.center.dx < 195, !rtl);
        expect(outgoing.center.dx > 195, !rtl);
        final long = tester.getRect(find.textContaining('A long message'));
        expect(long.width, lessThanOrEqualTo((390 - 32) * .8));
      });
    }

    testWidgets('keeps a run close and steps after its last', (tester) async {
      await _pump(
        tester,
        const Column(
          children: [
            CivicMessageBubble(
              side: RawChatSide.incoming,
              text: 'One',
              position: RawChatRunPosition.first,
            ),
            CivicMessageBubble(
              side: RawChatSide.incoming,
              text: 'Two',
              position: RawChatRunPosition.last,
            ),
            CivicMessageBubble(side: RawChatSide.outgoing, text: 'Three'),
          ],
        ),
      );
      final one = tester.getRect(find.text('One'));
      final two = tester.getRect(find.text('Two'));
      final three = tester.getRect(find.text('Three'));
      expect(three.top - two.bottom, greaterThan(two.top - one.bottom));
    });

    testWidgets('wraps at 200% text without overflow', (tester) async {
      await _pump(
        tester,
        CivicMessageBubble(
          side: RawChatSide.incoming,
          sender: 'Ana',
          text: 'On my way, the bus is running a little late tonight',
          time: _at,
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.textContaining('On my way')).height,
        greaterThan(60),
      );
    });
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a figure too long for its tile shrinks, the row still on one '
        'baseline (${scale}x text)', (tester) async {
      await _pump(
        tester,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: CivicKeyFigure(
                label: Text('Revenue'),
                value: Text(r'$12,400,000,000'),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: CivicKeyFigure(label: Text('Refunds'), value: Text('6')),
            ),
          ],
        ),
        width: 352,
        textScale: scale,
      );
      // Where each figure's baseline is drawn, its fit's scale applied.
      double baseline(String figure) {
        final text = tester.renderObject<RenderParagraph>(
          find.text(figure, findRichText: true),
        );
        final painter = TextPainter(
          text: text.text,
          textDirection: text.textDirection,
          textScaler: text.textScaler,
          maxLines: text.maxLines,
        )..layout(maxWidth: text.size.width);
        addTearDown(painter.dispose);
        final at = painter.computeDistanceToActualBaseline(
          TextBaseline.alphabetic,
        );
        return text.localToGlobal(Offset(0, at)).dy;
      }

      final long = tester.getRect(
        find.text(r'$12,400,000,000', findRichText: true),
      );
      final tile = tester.getRect(find.byType(CivicKeyFigure).first);
      expect(long.width, lessThanOrEqualTo(tile.width));
      expect(
        baseline(r'$12,400,000,000'),
        moreOrLessEquals(baseline('6'), epsilon: .5),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
