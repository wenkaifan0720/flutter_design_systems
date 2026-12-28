# Chat bubble in Cyberpunk

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cyberdeck.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/cyberdeck.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/cyberdeck.md) for words that are still being written.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read a conversation

```dart
import 'package:flutter/services.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

typedef _Message = ({
  int id,
  String? sender,
  String text,
  DateTime time,
  RawChatStatus? status,
});

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  var _thread = <_Message>[
    (
      id: 1,
      sender: 'Ana',
      text: 'Are we still on for tonight?',
      time: DateTime(2026, 12, 10, 17, 58),
      status: null,
    ),
    (
      id: 2,
      sender: 'Ana',
      text: 'I can bring the tent.',
      time: DateTime(2026, 12, 10, 17, 59),
      status: null,
    ),
    (
      id: 3,
      sender: null,
      text: 'Yes! See you at six.',
      time: DateTime(2026, 12, 10, 18, 2),
      status: RawChatStatus.read,
    ),
    (
      id: 4,
      sender: null,
      text: "I'll bring the snacks.",
      time: DateTime(2026, 12, 10, 18, 3),
      status: RawChatStatus.failed,
    ),
  ];

  void _retry(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        m.id == message.id
            ? (
                id: m.id,
                sender: m.sender,
                text: m.text,
                time: m.time,
                status: RawChatStatus.sent,
              )
            : m,
    ],
  );

  void _delete(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        if (m.id != message.id) m,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final positions = RawChatMessage.runPositionsOf(
      _thread,
      senderOf: (m) => m.sender,
      timeOf: (m) => m.time,
    );
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, message) in _thread.indexed)
              CyberdeckContextMenu(
                key: ValueKey(message.id),
                entries: [
                  RawMenuEntry(
                    label: 'Copy',
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: message.text)),
                  ),
                  RawMenuEntry(label: 'Reply', onPressed: () {}),
                  if (message.status == RawChatStatus.failed)
                    RawMenuEntry(
                      label: 'Try again',
                      onPressed: () => _retry(message),
                    ),
                  RawMenuEntry(
                    label: 'Delete',
                    onPressed: () => _delete(message),
                    isDestructiveAction: true,
                  ),
                ],
                child: CyberdeckMessageBubble(
                  side: message.sender == null
                      ? RawChatSide.outgoing
                      : RawChatSide.incoming,
                  text: message.text,
                  position: positions[i],
                  sender: message.sender,
                  time: message.time,
                  status: message.status,
                  onRetry: message.status == RawChatStatus.failed
                      ? () => _retry(message)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CompareAnswers extends StatefulWidget {
  const CompareAnswers({super.key});

  @override
  State<CompareAnswers> createState() => _CompareAnswersState();
}

class _CompareAnswersState extends State<CompareAnswers> {
  // Your app asks its assistant; here the next answer is ready.
  static const _answers = [
    'Take the 9:40 train. You are there by noon, with one change.',
    'The 10:15 train is direct. It arrives at 12:30.',
    'Leave at 8:55 for the quietest train. You arrive at 11:20.',
  ];

  // How many answers there are, and which one shows.
  var count = 2;
  var shown = 1;

  void tryAgain() => setState(() => shown = count++);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CyberdeckMessageBubble(
            side: RawChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          CyberdeckMessageBubble(
            side: RawChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CyberdeckIconButton(
                icon: const Icon(LucideIcons.chevronLeftDir),
                semanticLabel: 'Previous answer',
                onPressed: shown == 0 ? null : () => setState(() => shown--),
              ),
              // A screen reader hears it whenever it changes.
              Semantics(
                liveRegion: true,
                child: Text(
                  '${shown + 1} of $count',
                  semanticsLabel: 'Answer ${shown + 1} of $count',
                ),
              ),
              CyberdeckIconButton(
                icon: const Icon(LucideIcons.chevronRightDir),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              CyberdeckButton.text(
                onPressed: tryAgain,
                child: const Text('Try again'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `side`: Whose message: incoming at the start, outgoing (yours) at the end; mirrored right to left.
- `text`: The words.
- `position`: Where it stands in a run from one sender, from RawChatMessage.runPositionsOf: a run's messages sit close together.
- `sender`: Who sent an incoming message, over the first of a run.
- `time`: When it was sent, under the last of a run, in the reader's clock.
- `status`: For yours: sending, sent, delivered, read or failed, drawn in words.
- `onRetry`: Called by Try again on a message that failed.
- `CyberdeckContextMenu`: Wraps a bubble: a long press, a right click, Shift+F10 or the Menu key opens its RawMenuEntry rows (Copy, Reply, Delete, Try again).

API: [CyberdeckMessageBubble](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
