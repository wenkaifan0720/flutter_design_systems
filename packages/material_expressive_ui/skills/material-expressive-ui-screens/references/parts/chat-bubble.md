# Chat bubble: `ExpressiveMessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`ExpressiveListTile`](list-row.md) for a list of conversations.
- [`ExpressiveTimeline`](timeline.md) for events that are not messages.
- [`ExpressiveArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`ExpressiveMessageBubble(…)`

- `required Widget text`: The message.
- `required ExpressiveMessageSide side`: Who sent it.
- `ExpressiveMessagePosition position = ExpressiveMessagePosition.single`: Its place among several in a row from one person.
- `Widget? author`: The name of the person who sent it, above the first of several in a row.
- `Widget? timestamp`: When it was sent, below the last of several in a row.
- `ExpressiveMessageStatus? status`: Whether the user's own message was sent or read, below the last of several in a row.
- `String? semanticText`: The message for a screen reader, when `text` isn't a `Text`.
- `DateTime? time`: When it was sent.
- `VoidCallback? onRetry`: Called by a button that sends a failed message again; null shows no button.

## Its pieces

`ExpressiveMessagePosition`: `single`, `first`, `middle`, `last`

`ExpressiveMessageSide`: `incoming`, `outgoing`

`ExpressiveMessageStatus`: `sending`, `sent`, `read`, `failed`

Used with it: [`ExpressiveIconButton`](icon-button.md), [`ExpressiveTextButton`](buttons.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. If a message has a menu, a long press or a right click opens it: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveMessageBubble(
            text: Text('Are we still on for tonight?'),
            semanticText: 'Are we still on for tonight?',
            side: ExpressiveMessageSide.incoming,
            position: ExpressiveMessagePosition.first,
            author: const Text('Ana'),
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          ExpressiveMessageBubble(
            text: Text('I booked the table for six.'),
            semanticText: 'I booked the table for six.',
            side: ExpressiveMessageSide.incoming,
            position: ExpressiveMessagePosition.last,
            author: const Text('Ana'),
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          ExpressiveMessageBubble(
            text: Text('Yes, see you at six'),
            semanticText: 'Yes, see you at six',
            side: ExpressiveMessageSide.outgoing,
            position: ExpressiveMessagePosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: ExpressiveMessageStatus.read,
          ),
          ExpressiveMessageBubble(
            text: Text("I'll bring the tickets"),
            semanticText: "I'll bring the tickets",
            side: ExpressiveMessageSide.outgoing,
            position: ExpressiveMessagePosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent
                ? ExpressiveMessageStatus.sent
                : ExpressiveMessageStatus.failed,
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveMessageBubble(
            side: ExpressiveMessageSide.outgoing,
            text: const Text('Which train do I take on Friday?'),
            semanticText: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          ExpressiveMessageBubble(
            side: ExpressiveMessageSide.incoming,
            text: Text(_answers[shown % _answers.length]),
            semanticText: _answers[shown % _answers.length],
            author: const Text('Assistant'),
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ExpressiveIconButton(
                const Icon(ExpressiveSymbols.chevronLeft),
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
              ExpressiveIconButton(
                const Icon(ExpressiveSymbols.chevronRight),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              ExpressiveTextButton(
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
