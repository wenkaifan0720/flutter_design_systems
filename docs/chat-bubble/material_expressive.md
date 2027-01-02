# Chat bubble in Material 3 Expressive

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material_expressive.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/material_expressive.md) for words that are still being written.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a conversation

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `text`: The message.
- `side`: Who sent it.
- `position`: Its place among several in a row from one person.
- `author`: The name of the person who sent it, above the first of several in a row.
- `time`: When it was sent.
- `status`: Whether the user's own message was sent or read, below the last of several in a row.
- `onRetry`: Called by a button that sends a failed message again; null shows no button.

API: [ExpressiveMessageBubble](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** A button of a message, such as Try again, is a Tab stop. If you put your design system’s context menu round a message, Shift+F10 or the Menu key opens it, and Escape closes it.
- **Screen readers.** Each message is read as one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages are on the left and those of others on the right. The bubbles grow with larger text; none is wider than about four fifths of the chat.
