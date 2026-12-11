/// What the people say and what the page shouts: the shapes that carry words. A balloon sizes to any words with its tail fused on; a burst fits any number.
library;

import 'package:comic_ui/comic_ui.dart';

import '../kit.dart';

Widget kitSpeechDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Balloons, bursts and stamps',
  sections: [
    kitSection('A speech balloon', children: [kitSpecimenBalloon()]),
    kitSection('A thought', children: [kitSpecimenThought()]),
    kitSection('A burst', children: [kitSpecimenBurst()]),
    kitSection('A small pop', children: [kitSpecimenPop()]),
    kitSection('A stamp', children: [kitSpecimenStamp()]),
    kitSection('Figures', children: [kitSpecimenStats()]),
    kitSection('A conversation', children: [kitSpecimenMessages()]),
  ],
);

Widget kitSpecimenBalloon() => Builder(
  builder: (context) => ComicColumn(
    gap: 10,
    children: [
      ComicBalloon(
        Text(kitSay(context, 'Short.')),
        by: Text(kitSay(context, 'Someone · 21:16')),
      ),
      ComicBalloon(
        Text(
          kitSay(
            context,
            'A longer sentence with a tail that stays on however it wraps, at any width at all.',
          ),
        ),
        tail: ComicTail.bottomEnd,
      ),
      ComicBalloon(
        Text(kitSay(context, 'From the side.')),
        tail: ComicTail.side,
      ),
    ],
  ),
);

Widget kitSpecimenThought() => Builder(
  builder: (context) =>
      ComicThought(Text(kitSay(context, 'Still thinking it over'))),
);

Widget kitSpecimenBurst() => Builder(
  builder: (context) => ComicBurst(
    number: '23',
    over: kitSay(context, 'In'),
    under: kitSay(context, 'days!'),
  ),
);

Widget kitSpecimenPop() => const Wrap(
  spacing: 8,
  children: [
    ComicPop('5'),
    ComicPop('12', isCurrentUser: true),
    ComicPop('4.7', width: 96, height: 80, size: 34, plate: true),
  ],
);

Widget kitSpecimenStamp() => Builder(
  builder: (context) => Wrap(
    spacing: 18,
    children: [
      ComicStamp(kitSay(context, 'Paid')),
      ComicStamp(kitSay(context, 'Leads'), tight: true),
    ],
  ),
);

/// Two figures on one baseline: a rise, and a fall that is good news.
Widget kitSpecimenStats() => const Row(
  crossAxisAlignment: CrossAxisAlignment.baseline,
  textBaseline: TextBaseline.alphabetic,
  children: [
    Expanded(
      child: ComicStat(
        label: 'Tickets sold',
        value: '1,204',
        change: '8%',
        trend: RawStatTrend.up,
        comparison: 'vs last week',
        history: [820, 940, 910, 1040, 1120, 1204],
        historySummary: 'Rising for six weeks',
      ),
    ),
    SizedBox(width: ComicSpace.near),
    Expanded(
      child: ComicStat(
        label: 'Refunds',
        value: '6',
        change: '25%',
        trend: RawStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last week',
      ),
    ),
  ],
);

/// A conversation: theirs, then two of yours, the last not sent; a long
/// press, a right click or the menu key opens each one's menu.
Widget kitSpecimenMessages() {
  final thread = [
    (
      side: RawChatSide.incoming,
      text: 'Are the doors still at seven?',
      position: RawChatRunPosition.single,
      time: DateTime(2026, 12, 10, 17, 58),
      status: null,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'Yes, see you there.',
      position: RawChatRunPosition.first,
      time: DateTime(2026, 12, 10, 18, 2),
      status: RawChatStatus.read,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'I have the tickets.',
      position: RawChatRunPosition.last,
      time: DateTime(2026, 12, 10, 18, 3),
      status: RawChatStatus.failed,
    ),
  ];
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The menu's long press and "Show menu" sit on the message's own node.
      for (final m in thread)
        MergeSemantics(
          child: ComicContextMenu(
            entries: [
              RawMenuEntry(label: 'Copy', onPressed: () {}),
              RawMenuEntry(label: 'Reply', onPressed: () {}),
              const RawMenuEntry.divider(),
              RawMenuEntry(
                label: 'Delete',
                onPressed: () {},
                isDestructiveAction: true,
              ),
            ],
            child: ComicMessageBubble(
              side: m.side,
              text: m.text,
              position: m.position,
              sender: m.side == RawChatSide.incoming ? 'Ana' : null,
              time: m.time,
              status: m.status,
              onRetry: m.status == RawChatStatus.failed ? () {} : null,
            ),
          ),
        ),
    ],
  );
}
