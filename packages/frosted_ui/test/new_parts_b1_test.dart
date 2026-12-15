// Round B part 1 in Frosted (looks 5.2.0 on ui_core 3.5.0): the stat
// tile's one sentence, trends and sentiments, units on the figure's
// baseline, a row of figures on one line, a pressable stat; the chat
// bubble's sentence per status, Try again, its context menu, run spacing,
// right to left and large text.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawStat, RawWidgetsLocalizations;
import 'package:frosted_ui/frosted_ui.dart';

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
    FrostedApp(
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
    of: of ?? find.byType(FrostedStat),
    matching: find.byType(RawStat),
  ),
);

Widget _revenue({VoidCallback? onPressed}) => FrostedStat(
  label: 'Revenue',
  value: r'$12,400',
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
            FrostedStat(
              key: ValueKey('fall'),
              label: 'Visits',
              value: '820',
              change: '3%',
              trend: RawStatTrend.down,
            ),
            FrostedStat(
              key: ValueKey('refunds'),
              label: 'Refunds',
              value: '6',
              change: '25%',
              trend: RawStatTrend.down,
              increaseIsPositive: false,
            ),
            FrostedStat(
              key: ValueKey('held'),
              label: 'Seats',
              value: '40',
              change: '0%',
              trend: RawStatTrend.flat,
              footnote: 'Updated 5 min ago',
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
        const FrostedStat(
          label: 'Focus time',
          value: '15h 45m',
          valueParts: [
            RawStatValuePart('15'),
            RawStatValuePart.unit('h'),
            RawStatValuePart(' 45'),
            RawStatValuePart.unit('m'),
          ],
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
              child: FrostedStat(label: 'Revenue', value: '12,400'),
            ),
            SizedBox(width: 12),
            Expanded(
              child: FrostedStat(
                label: 'Average order value across every channel this month',
                value: '86',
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

    // Frosted's tile that opens something is a link (FrostedCard).
    testWidgets('a pressable stat is one link saying the same sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var opened = 0;
      await _pump(tester, _revenue(onPressed: () => opened++));
      final data = _node(tester, find.byType(FrostedStat));
      expect(data.label, contains('Revenue'));
      expect(data.value, contains('up 12%'));
      expect(data.flagsCollection.isLink, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(find.byType(FrostedStat));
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
          child: FrostedStat(
            label: 'Revenue this quarter',
            value: r'$1,240,400',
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
      final tile = tester.getRect(find.byType(FrostedStat));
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
            FrostedMessageBubble(
              key: const ValueKey('in'),
              side: RawChatSide.incoming,
              text: 'On my way',
              sender: 'Ana',
              time: _at,
            ),
            for (final status in RawChatStatus.values)
              FrostedMessageBubble(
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
          FrostedMessageBubble(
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
            find.byType(FrostedMessageBubble),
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
        FrostedContextMenu(
          items: [RawMenuEntry(label: 'Copy', onPressed: () => copied++)],
          child: const FrostedMessageBubble(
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
              FrostedMessageBubble(
                side: RawChatSide.incoming,
                text: 'On my way',
              ),
              FrostedMessageBubble(side: RawChatSide.outgoing, text: 'Great'),
              FrostedMessageBubble(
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
            FrostedMessageBubble(
              side: RawChatSide.incoming,
              text: 'One',
              position: RawChatRunPosition.first,
            ),
            FrostedMessageBubble(
              side: RawChatSide.incoming,
              text: 'Two',
              position: RawChatRunPosition.last,
            ),
            FrostedMessageBubble(side: RawChatSide.outgoing, text: 'Three'),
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
        FrostedMessageBubble(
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
              child: FrostedStat(label: 'Revenue', value: r'$12,400,000,000'),
            ),
            SizedBox(width: 8),
            Expanded(
              child: FrostedStat(label: 'Refunds', value: '6'),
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
      final tile = tester.getRect(find.byType(FrostedStat).first);
      expect(long.width, lessThanOrEqualTo(tile.width));
      expect(
        baseline(r'$12,400,000,000'),
        moreOrLessEquals(baseline('6'), epsilon: .5),
      );
      expect(tester.takeException(), isNull);
    });
  }

  group('a figure in a set of stats', () {
    testWidgets('is one node: its caption, then the amount and its note', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const FrostedFigure(
          4000,
          caption: Text('Limit'),
          note: Text('resets on the 1st'),
        ),
      );
      final data = _stat(tester, find.byType(FrostedFigure));
      expect(data.label, 'Limit');
      expect(data.value, r'$4,000.00, resets on the 1st');
      handle.dispose();
    });

    testWidgets('in lines, each figure reads its caption then its amount', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const FrostedStats(
          children: [
            FrostedFigure(3214.09, caption: Text('Spent')),
            FrostedFigure(
              285.91,
              caption: Text('Left'),
              flow: FrostedMoneyFlow.inflow,
              note: Text('not drawn in lines'),
            ),
          ],
        ),
      );
      final spent = _node(tester, find.byType(RawStat).first);
      expect(spent.label, 'Spent');
      expect(spent.value, r'$3,214.09');
      final left = _node(tester, find.byType(RawStat).last);
      expect(left.label, 'Left');
      // Money in carries its plus; a note the lines do not draw is not read.
      expect(left.value, r'+$285.91');
      handle.dispose();
    });

    testWidgets('a caption that is not plain words is read in turn', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const FrostedFigure(
          84.25,
          caption: Text.rich(TextSpan(text: 'in October')),
        ),
      );
      expect(find.byType(RawStat), findsNothing);
      expect(find.bySemanticsLabel(RegExp('in October')), findsOneWidget);
      handle.dispose();
    });
  });
}
