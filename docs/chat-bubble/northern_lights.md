# Chat bubble in Northern Lights

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/northern_lights.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/northern_lights.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/northern_lights.md) for words that are still being written.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Read a conversation

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraChatBubble(
            side: AuroraChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: AuroraChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          AuroraChatBubble(
            side: AuroraChatSide.incoming,
            text: 'I booked the table for six.',
            position: AuroraChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          AuroraChatBubble(
            side: AuroraChatSide.outgoing,
            text: 'Yes, see you at six',
            position: AuroraChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: AuroraChatStatus.read,
          ),
          AuroraChatBubble(
            side: AuroraChatSide.outgoing,
            text: "I'll bring the tickets",
            position: AuroraChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? AuroraChatStatus.sent : AuroraChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraChatBubble(
            side: AuroraChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          AuroraChatBubble(
            side: AuroraChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AuroraIconButton.plain(
                icon: const AuroraIcon(AuroraIcons.chevronStart),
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
              AuroraIconButton.plain(
                icon: const AuroraIcon(AuroraIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              AuroraButton.text(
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
  const AuroraApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `side`: Whether the message was received or sent.
- `text`: The text of the message.
- `position`: The message's place among several from one sender: single, first, middle or last.
- `sender`: The sender's name, above their first message.
- `time`: When it was sent, under the last message.
- `status`: Whether your message is being sent, has arrived, was read or has failed.
- `onRetry`: Called when someone presses Try again on a failed message.
- `alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.

API: [AuroraChatBubble](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
