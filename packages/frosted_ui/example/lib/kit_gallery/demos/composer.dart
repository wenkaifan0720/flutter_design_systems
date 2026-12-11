/// [FrostedMessageBubble]s in a short thread under their context menus, and
/// [FrostedComposer]: a thread's reply line with its attach and voice seats,
/// an assistant's prompt box, one busy with stop in the seat, and one
/// disabled.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitComposerDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Composer',
  sections: [
    kitSection('A conversation', children: [kitSpecimenMessages()]),
    kitSection('Messages', children: [kitSpecimenComposerMessages()]),
    kitSection('Assistant', children: [kitSpecimenComposerAssistant()]),
    kitSection('Busy', children: [kitSpecimenComposerBusy()]),
    kitSection(
      'Disabled',
      children: [
        const FrostedComposer(hintText: 'Message Jonah', enabled: false),
      ],
    ),
  ],
);

/// A reply line: attach before the text, the voice seat at its end.
Widget kitSpecimenComposerMessages() => FrostedComposer(
  hintText: 'Message Jonah',
  onSend: (_) {},
  onAttach: () {},
  onVoice: () {},
);

/// An assistant's box: the text over its row of tools.
Widget kitSpecimenComposerAssistant() => FrostedComposer(
  variant: FrostedComposerVariant.assistant,
  onSend: (_) {},
  onAttach: () {},
);

/// A reply streaming: stop in the seat.
Widget kitSpecimenComposerBusy() => FrostedComposer(
  variant: FrostedComposerVariant.assistant,
  busy: true,
  onSend: (_) {},
  onStop: () {},
);

/// A short thread, each message under its context menu; the last could not
/// be sent.
Widget kitSpecimenMessages() {
  final thread = [
    (
      side: RawChatSide.incoming,
      text: 'Did the rent go out?',
      status: null as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'Yes, on the first.',
      status: RawChatStatus.read as RawChatStatus?,
    ),
    (
      side: RawChatSide.outgoing,
      text: 'I moved \$200 to savings too.',
      status: RawChatStatus.failed as RawChatStatus?,
    ),
  ];
  final positions = RawChatMessage.runPositionsOf(
    thread,
    senderOf: (m) => m.side == RawChatSide.incoming ? 'Jonah' : null,
    timeOf: (m) => DateTime(2026, 12, 10, 18),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, m) in thread.indexed)
        // The menu's long press and "Show menu" sit on the message's own node.
        MergeSemantics(
          child: FrostedContextMenu(
            items: [
              RawMenuEntry(label: 'Copy', onPressed: () {}),
              RawMenuEntry(label: 'Reply', onPressed: () {}),
              RawMenuEntry.divider(),
              RawMenuEntry(
                label: 'Delete',
                onPressed: () {},
                isDestructiveAction: true,
              ),
            ],
            child: FrostedMessageBubble(
              side: m.side,
              text: m.text,
              position: positions[i],
              sender: m.side == RawChatSide.incoming ? 'Jonah' : null,
              time: DateTime(2026, 12, 10, 18, i),
              status: m.status,
              onRetry: m.status == RawChatStatus.failed ? () {} : null,
            ),
          ),
        ),
    ],
  );
}
