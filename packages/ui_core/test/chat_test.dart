// RawChatMessage: sides, runs, time headings, statuses in words, retry,
// and a context menu round a message.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawChatMessageDetails? _last;

Widget _bubble(RawChatMessageDetails d, String text) {
  _last = d;
  return Align(
    alignment: d.alignment,
    child: Column(
      crossAxisAlignment: d.isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 240),
          padding: const EdgeInsets.all(8),
          color: const Color(0xFFE0E0E0),
          child: Text(text),
        ),
        if (d.closesRun)
          Text(
            [?d.timeLabel, ?d.statusLabel].join(' · '),
            key: const Key('meta'),
          ),
      ],
    ),
  );
}

typedef _Msg = ({String from, DateTime at});

void main() {
  final t0 = DateTime(2026, 12, 10, 9, 41);

  test('runs: one sender, close in time, no heading between', () {
    final messages = <_Msg>[
      (from: 'ana', at: t0),
      (from: 'ana', at: t0.add(const Duration(minutes: 1))),
      (from: 'ana', at: t0.add(const Duration(minutes: 2))),
      (from: 'me', at: t0.add(const Duration(minutes: 3))),
      (from: 'ana', at: t0.add(const Duration(minutes: 4))),
      // Ten minutes on: a new run of the same sender.
      (from: 'ana', at: t0.add(const Duration(minutes: 14))),
      (from: 'ana', at: t0.add(const Duration(minutes: 15))),
      // Two hours on: a heading, a new run.
      (from: 'ana', at: t0.add(const Duration(hours: 2, minutes: 15))),
      // The next day.
      (from: 'ana', at: DateTime(2026, 12, 11, 0, 1)),
    ];
    expect(
      RawChatMessage.runPositionsOf(
        messages,
        senderOf: (m) => m.from,
        timeOf: (m) => m.at,
      ),
      [
        RawChatRunPosition.first,
        RawChatRunPosition.middle,
        RawChatRunPosition.last,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
        RawChatRunPosition.first,
        RawChatRunPosition.last,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
      ],
    );
    expect(RawChatMessage.breaksOf(messages, timeOf: (m) => m.at), [
      true,
      false,
      false,
      false,
      false,
      false,
      false,
      true,
      true,
    ]);
    // A wider window joins the ten-minute gap.
    expect(
      RawChatMessage.runPositionsOf(
        messages.sublist(4, 7),
        senderOf: (m) => m.from,
        timeOf: (m) => m.at,
        within: const Duration(minutes: 15),
      ),
      [
        RawChatRunPosition.first,
        RawChatRunPosition.middle,
        RawChatRunPosition.last,
      ],
    );
    expect(
      RawChatMessage.runPositionsOf(
        const <_Msg>[],
        senderOf: (m) => m.from,
        timeOf: (m) => m.at,
      ),
      isEmpty,
    );
  });

  testWidgets('an outgoing message: one sentence with "You", the time and '
      'the status; the end of the line, mirrored right to left', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        harness(
          RawChatMessage(
            side: RawChatSide.outgoing,
            text: 'See you at six',
            time: t0,
            status: RawChatStatus.read,
            alwaysUse24HourFormat: false,
            builder: (context, d) => _bubble(d, 'See you at six'),
          ),
          textDirection: direction,
        ),
      );
      // English's clock puts a narrow no-break space before AM.
      expect(
        tester.getSemantics(find.byType(RawChatMessage)).label,
        'You, See you at six, 9:41\u{202F}AM, Read',
      );
      final bubble = tester.getRect(find.text('See you at six'));
      final width = tester.getSize(find.byType(RawChatMessage)).width;
      if (direction == TextDirection.ltr) {
        expect(bubble.right, greaterThan(width - 20));
      } else {
        expect(bubble.left, lessThan(20));
      }
    }
    expect(_last!.statusLabel, 'Read');
    expect(_last!.isOutgoing, isTrue);
    handle.dispose();
  });

  testWidgets('an incoming message: its sender, no status even when given, '
      'and the reading start', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        RawChatMessage(
          side: RawChatSide.incoming,
          sender: 'Ana',
          text: 'On my way',
          time: t0,
          status: RawChatStatus.read,
          alwaysUse24HourFormat: true,
          position: RawChatRunPosition.first,
          builder: (context, d) => _bubble(d, 'On my way'),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawChatMessage)).label,
      'Ana, On my way, 09:41',
    );
    expect(_last!.status, isNull);
    expect(_last!.opensRun, isTrue);
    expect(_last!.closesRun, isFalse);
    expect(find.byKey(const Key('meta')), findsNothing);
    expect(tester.getRect(find.text('On my way')).left, lessThan(20));
    handle.dispose();
  });

  testWidgets('every status in words', (tester) async {
    final handle = tester.ensureSemantics();
    const words = {
      RawChatStatus.sending: 'Sending',
      RawChatStatus.sent: 'Sent',
      RawChatStatus.delivered: 'Delivered',
      RawChatStatus.read: 'Read',
      RawChatStatus.failed: 'Not sent',
    };
    for (final MapEntry(:key, :value) in words.entries) {
      await tester.pumpWidget(
        harness(
          RawChatMessage(
            side: RawChatSide.outgoing,
            text: 'Hi',
            status: key,
            builder: (context, d) => _bubble(d, 'Hi'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(RawChatMessage)).label,
        'You, Hi, $value',
      );
    }
    handle.dispose();
  });

  testWidgets('a failed message offers Try again to a screen reader and to its '
      'retry button', (tester) async {
    final handle = tester.ensureSemantics();
    var retried = 0;
    await tester.pumpWidget(
      harness(
        RawChatMessage(
          side: RawChatSide.outgoing,
          text: 'Hi',
          status: RawChatStatus.failed,
          onRetry: () => retried++,
          builder: (context, d) => _bubble(d, 'Hi'),
        ),
      ),
    );
    expect(_last!.isFailed, isTrue);
    _last!.retry!();
    expect(retried, 1);
    final node = tester.getSemantics(find.byType(RawChatMessage));
    final data = node.getSemanticsData();
    final ids = data.customSemanticsActionIds ?? const <int>[];
    final labels = [
      for (final id in ids) CustomSemanticsAction.getAction(id)!.label,
    ];
    expect(labels, ['Try again']);
    semanticsOwner().performAction(
      node.id,
      SemanticsAction.customAction,
      ids.single,
    );
    expect(retried, 2);

    // Sent: no retry.
    await tester.pumpWidget(
      harness(
        RawChatMessage(
          side: RawChatSide.outgoing,
          text: 'Hi',
          status: RawChatStatus.sent,
          onRetry: () => retried++,
          builder: (context, d) => _bubble(d, 'Hi'),
        ),
      ),
    );
    expect(_last!.retry, isNull);
    expect(
      tester
          .getSemantics(find.byType(RawChatMessage))
          .getSemanticsData()
          .customSemanticsActionIds,
      anyOf(isNull, isEmpty),
    );
    handle.dispose();
  });

  testWidgets('a context menu round a message opens on a long press, and a '
      'screen reader hears the message', (tester) async {
    final handle = tester.ensureSemantics();
    var copied = 0;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawContextMenu(
            menuChildren: [
              RawMenuEntry(label: 'Copy', onPressed: () => copied++),
            ],
            itemBuilder: (context, entry, level, states) => Text(entry.label),
            surfaceBuilder: (context, info, items) =>
                Column(mainAxisSize: MainAxisSize.min, children: items),
            child: RawChatMessage(
              side: RawChatSide.incoming,
              sender: 'Ana',
              text: 'On my way',
              builder: (context, d) => _bubble(d, 'On my way'),
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Ana, On my way'), findsOneWidget);
    await tester.longPress(find.text('On my way'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, 1);
    handle.dispose();
  });

  testWidgets('the words follow the app\'s language', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('de'),
        delegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: RawChatMessage(
              side: RawChatSide.outgoing,
              text: 'Bis später',
              time: t0,
              status: RawChatStatus.delivered,
              builder: (context, d) => _bubble(d, 'Bis später'),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawChatMessage)).label,
      'Du, Bis später, 09:41, Zugestellt',
    );
    handle.dispose();
  });

  testWidgets('200% text: the builder wraps the message', (tester) async {
    await tester.pumpWidget(
      harness(
        ListView(
          children: [
            for (final p in RawChatRunPosition.values)
              RawChatMessage(
                side: RawChatSide.incoming,
                position: p,
                text: 'A longer message that wraps onto more lines',
                time: t0,
                builder: (context, d) =>
                    _bubble(d, 'A longer message that wraps onto more lines'),
              ),
          ],
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
