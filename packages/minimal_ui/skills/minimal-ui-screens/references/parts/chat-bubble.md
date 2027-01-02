# Chat bubble: `MinimalMessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`MinimalListTile`](list-row.md) for a list of conversations.
- [`MinimalTimeline`](timeline.md) for events that are not messages.
- [`MinimalArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`MinimalMessageBubble(…)`

- `required String text`: The message.
- `bool outgoing = false`: Whether it is yours.
- `RawChatRunPosition position = RawChatRunPosition.single`: Its place among several in a row from one person.
- `String? sender`: Who sent it, shown above the first of several in a row; not for your own.
- `DateTime? time`: When it was sent, shown under the last of several in a row.
- `RawChatStatus? status`: What became of your own message, such as sent or read, shown under the last of several in a row.
- `VoidCallback? onRetry`: Called by a button that sends a failed message again; null leaves the button out.
- `bool? alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.

## Its pieces

`RawChatRunPosition`: `single`, `first`, `middle`, `last`

`RawChatStatus`: `sending`, `sent`, `delivered`, `read`, `failed`

Used with it: [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md), [`MinimalIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. If a message has a menu, a long press or a right click opens it: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  // Whether the message that was not sent went on a second try.
  var sent = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          MinimalMessageBubble(
            text: 'Are we still on for tonight?',
            position: RawChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          MinimalMessageBubble(
            text: 'I booked the table for six.',
            position: RawChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          MinimalMessageBubble(
            text: 'Yes, see you at six',
            outgoing: true,
            position: RawChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: RawChatStatus.read,
          ),
          MinimalMessageBubble(
            text: "I'll bring the tickets",
            outgoing: true,
            position: RawChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? RawChatStatus.sent : RawChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalMessageBubble(
            outgoing: true,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          MinimalMessageBubble(
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MinimalIconButton(
                const Icon(LucideIcons.chevronLeftDir),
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
              MinimalIconButton(
                const Icon(LucideIcons.chevronRightDir),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              MinimalButton(
                variant: MinimalButtonVariant.ghost,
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
