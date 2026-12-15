// RawChatMessage: sides, runs, time headings, statuses in words, retry,
// and a context menu round a message.
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_menu.dart';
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

class _Counted extends StatefulWidget {
  const _Counted();

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  Widget build(BuildContext context) => const Text('Hi');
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

  // The message's node's children: what a screen reader finds inside it.
  List<SemanticsNode> inside(WidgetTester tester) {
    final found = <SemanticsNode>[];
    tester.getSemantics(find.byType(RawChatMessage)).visitChildren((node) {
      found.add(node);
      return true;
    });
    return found;
  }

  List<String?> actionsOf(SemanticsNode node) => [
    for (final id
        in node.getSemanticsData().customSemanticsActionIds ?? const <int>[])
      CustomSemanticsAction.getAction(id)!.label,
  ];

  Widget failed({
    required VoidCallback? onRetry,
    required RawChatMessageBuilder builder,
    RawChatStatus status = RawChatStatus.failed,
    String? semanticLabel,
  }) => harness(
    RawChatMessage(
      side: RawChatSide.outgoing,
      text: 'Hi',
      status: status,
      onRetry: onRetry,
      semanticLabel: semanticLabel,
      builder: builder,
    ),
  );

  testWidgets('a failed message\'s Try again is one button a screen reader '
      'finds, presses and follows the focus to', (tester) async {
    final handle = tester.ensureSemantics();
    var retried = 0;
    var detailed = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget bubble(BuildContext context, RawChatMessageDetails d) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Hi'),
        Semantics(container: true, label: 'a seal', child: const Text('seal')),
        Text(d.statusLabel!),
        RawButton(
          onPressed: () => detailed++,
          builder: (context, states, _) => const Text('Details'),
        ),
        if (d.retry case final retry?)
          RawButton(
            focusNode: focus,
            onPressed: retry,
            builder: (context, states, _) => const Text('Try again'),
          ),
      ],
    );
    await tester.pumpWidget(failed(onRetry: () => retried++, builder: bubble));

    final message = tester.getSemantics(find.byType(RawChatMessage));
    expect(message.label, 'You, Hi, Not sent');
    // Once: a button, and no action beside it.
    expect(actionsOf(message), isEmpty);
    SemanticsNode button() => inside(tester).single;
    expect(
      button(),
      matchesSemantics(
        label: 'Try again',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSize(find.widgetWithText(RawButton, 'Try again')),
      button().rect.size,
    );
    semanticsOwner().performAction(button().id, SemanticsAction.tap);
    expect((retried, detailed), (1, 0));

    // The focus the builder's own button takes is this node's.
    focus.requestFocus();
    await tester.pump();
    expect(
      button().getSemanticsData().flagsCollection.isFocused,
      Tristate.isTrue,
    );

    // Rebuilt with a new callback: the same button, calling the new one.
    final id = button().id;
    await tester.pumpWidget(
      failed(onRetry: () => retried += 10, builder: bubble),
    );
    expect(button().id, id);
    semanticsOwner().performAction(id, SemanticsAction.tap);
    expect(retried, 11);

    // Sent: the message alone, and the builder's own state is kept.
    await tester.pumpWidget(
      failed(
        onRetry: () => retried++,
        builder: bubble,
        status: RawChatStatus.sent,
      ),
    );
    expect(inside(tester), isEmpty);
    expect(
      tester.getSemantics(find.byType(RawChatMessage)).label,
      'You, Hi, Sent',
    );
    expect(actionsOf(message), isEmpty);
    // Failed with nothing to call: no button either.
    await tester.pumpWidget(failed(onRetry: null, builder: bubble));
    expect(inside(tester), isEmpty);
    handle.dispose();
  });

  testWidgets('a Try again drawn as a link in a tap target of its own is '
      'that one button too', (tester) async {
    final handle = tester.ensureSemantics();
    var retried = 0;
    await tester.pumpWidget(
      failed(
        onRetry: () => retried++,
        builder: (context, d) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Hi'),
            RawTapTargetPadding(
              minSize: const Size(48, 48),
              child: RawButton(
                role: RawButtonRole.link,
                onPressed: d.retry,
                builder: (context, states, _) => const Text('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
    final message = tester.getSemantics(find.byType(RawChatMessage));
    expect(actionsOf(message), isEmpty);
    final button = inside(tester).single;
    final data = button.getSemanticsData();
    expect(data.label, 'Try again');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isLink, isFalse);
    expect(data.flagsCollection.isFocused, isNot(Tristate.none));
    expect(button.rect.height, 48);
    tester.semantics.tap(find.semantics.byLabel('Try again'));
    expect(retried, 1);
    handle.dispose();
  });

  testWidgets('a Try again that is no RawButton, or whose press does more '
      'than send, is known by its name', (tester) async {
    final handle = tester.ensureSemantics();
    var retried = 0;
    var ticks = 0;
    await tester.pumpWidget(
      failed(
        onRetry: () => retried++,
        builder: (context, d) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Hi'),
            Semantics(
              container: true,
              button: true,
              onTap: d.retry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
    expect(
      actionsOf(tester.getSemantics(find.byType(RawChatMessage))),
      isEmpty,
    );
    semanticsOwner().performAction(
      inside(tester).single.id,
      SemanticsAction.tap,
    );
    expect(retried, 1);

    retried = 0;
    await tester.pumpWidget(
      failed(
        onRetry: () => retried++,
        builder: (context, d) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RawButton(
              onPressed: () {},
              builder: (context, states, _) => const Text('Details'),
            ),
            RawButton(
              onPressed: () {
                ticks++;
                d.retry!();
              },
              builder: (context, states, _) => const Text('Try again'),
            ),
          ],
        ),
      ),
    );
    expect(
      actionsOf(tester.getSemantics(find.byType(RawChatMessage))),
      isEmpty,
    );
    final button = inside(tester).single;
    expect(button.label, 'Try again');
    semanticsOwner().performAction(button.id, SemanticsAction.tap);
    expect((retried, ticks), (1, 1));
    handle.dispose();
  });

  testWidgets('a failed message keeps what its builder drew when it is sent '
      'again', (tester) async {
    Widget bubble(BuildContext context, RawChatMessageDetails d) =>
        const _Counted();
    await tester.pumpWidget(failed(onRetry: () {}, builder: bubble));
    final state = tester.state(find.byType(_Counted));
    await tester.pumpWidget(
      failed(onRetry: () {}, builder: bubble, status: RawChatStatus.sending),
    );
    expect(tester.state(find.byType(_Counted)), same(state));
  });

  for (final web in [false, true]) {
    testWidgets('a failed message whose builder draws no retry button offers '
        'Try again itself, as ${web ? 'a button on the web' : 'an action'}', (
      tester,
    ) async {
      RawBrowserMenu.onWeb = web;
      addTearDown(() => RawBrowserMenu.onWeb = kIsWeb);
      final handle = tester.ensureSemantics();
      var retried = 0;
      await tester.pumpWidget(
        failed(
          onRetry: () => retried++,
          builder: (context, d) => _bubble(d, 'Hi'),
        ),
      );
      expect(_last!.isFailed, isTrue);
      final message = tester.getSemantics(find.byType(RawChatMessage));
      expect(message.label, 'You, Hi, Not sent');
      if (web) {
        expect(actionsOf(message), isEmpty);
        final button = inside(tester).single;
        expect(
          button,
          matchesSemantics(
            label: 'Try again',
            isButton: true,
            isEnabled: true,
            hasEnabledState: true,
            hasTapAction: true,
          ),
        );
        // Along the foot, so a touch on the message still reads the message.
        final size = tester.getSize(find.byType(RawChatMessage));
        expect(
          button.rect,
          Rect.fromLTRB(0, size.height - 24, size.width, size.height),
        );
        semanticsOwner().performAction(button.id, SemanticsAction.tap);
      } else {
        expect(inside(tester), isEmpty);
        expect(actionsOf(message), ['Try again']);
        semanticsOwner().performAction(
          message.id,
          SemanticsAction.customAction,
          message.getSemanticsData().customSemanticsActionIds!.single,
        );
      }
      expect(retried, 1);
      handle.dispose();
    });
  }

  testWidgets('a failed message merged into a node round it offers Try again '
      'as an action of that node', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('New'),
              RawChatMessage(
                side: RawChatSide.outgoing,
                text: 'Hi',
                status: RawChatStatus.failed,
                onRetry: () {},
                builder: (context, d) => RawButton(
                  onPressed: d.retry,
                  builder: (context, states, _) => const Text('Try again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(MergeSemantics).first);
    expect(node.getSemanticsData().label, 'New\nYou, Hi, Not sent');
    expect(actionsOf(node), ['Try again']);
    handle.dispose();
  });

  testWidgets('semanticLabel says the whole message', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      failed(
        onRetry: () {},
        semanticLabel: 'You said hi; it was not sent',
        builder: (context, d) => _bubble(d, 'Hi'),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawChatMessage)).label,
      'You said hi; it was not sent',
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
