# Chat bubble: `ApplianceMessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`ApplianceListTile`](list-row.md) for a list of conversations.
- [`ApplianceTimeline`](timeline.md) for events that are not messages.
- [`ApplianceArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`ApplianceMessageBubble(…)`

- `required RawChatSide side`: Who sent it: `RawChatSide.outgoing` is the user.
- `required String text`: The message.
- `Widget? child`: A widget in place of the text, as a photo.
- `RawChatRunPosition position = RawChatRunPosition.single`: Its place in a run of messages from one sender.
- `String? sender`: Who sent it, shown above the first message of a run from someone else.
- `DateTime? time`: When it was sent, shown below the last message of a run.
- `RawChatStatus? status`: Whether a sent message is on its way, was delivered or read, or failed.
- `VoidCallback? onRetry`: Called by the button to send a failed message again; null shows no button.

## Its pieces

`RawChatRunPosition`: `single`, `first`, `middle`, `last`

`RawChatSide`: `incoming`, `outgoing`

`RawChatStatus`: `sending`, `sent`, `delivered`, `read`, `failed`

Used with it: [`ApplianceButton`](button.md), [`ApplianceContextMenu`](marks-and-menus.md), [`ApplianceIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. If a message has a menu, a long press or a right click opens it: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:flutter/services.dart';
import 'package:appliance_ui/appliance_ui.dart';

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
              ApplianceContextMenu(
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
                child: ApplianceMessageBubble(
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
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceMessageBubble(
            side: RawChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          ApplianceMessageBubble(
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
              ApplianceIconButton(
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
              ApplianceIconButton(
                icon: const Icon(LucideIcons.chevronRightDir),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              ApplianceButton.text(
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
```
