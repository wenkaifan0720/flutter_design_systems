# Chat bubble: `AuroraChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`AuroraListTile`](list-row.md) for a list of conversations.
- [`AuroraTimeline`](timeline.md) for events that are not messages.
- [`AuroraArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`AuroraChatBubble(…)`

- `required AuroraChatSide side`: Who sent it.
- `required String text`: The text of the message.
- `AuroraChatRunPosition position = AuroraChatRunPosition.single`: Where it is among several messages of one person.
- `String? sender`: The name of the sender, above the first of several messages.
- `DateTime? time`: When it was sent, below the last of several messages.
- `AuroraChatStatus? status`: Whether a message of your own was sent, delivered or read, or failed.
- `VoidCallback? onRetry`: Called to send it again, if it failed.
- `bool? alwaysUse24HourFormat`: Whether the time is written with 24 hours; null follows the device.

Used with it: [`AuroraButton`](button.md), [`AuroraIcon`](light.md), [`AuroraIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. In some design systems the example also has a menu on each message, which opens with a long press or a right click: Copy, Reply, Delete, and Try again for the one that failed.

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
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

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
```
