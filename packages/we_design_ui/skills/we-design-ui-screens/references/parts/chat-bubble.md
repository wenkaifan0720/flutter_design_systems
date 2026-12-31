# Chat bubble: `WeBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`WeListTile`](list-row.md) for a list of conversations.
- [`WeTimeline`](timeline.md) for events that are not messages.
- [`WeArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`WeBubble(…)`

- `required WeBubbleSide side`: Whether the user or somebody else wrote it; `WeBubbleSide.outgoing` is the user.
- `required String text`: The text.
- `WeBubbleRunPosition position = WeBubbleRunPosition.single`: Its place among the messages of one person in a row.
- `String? sender`: The name of the other person, above the first message in a row.
- `DateTime? time`: The time, below the last message in a row.
- `WeBubbleStatus? status`: Whether the user's message was sent, delivered or read, or has failed.
- `VoidCallback? onRetry`: Called to send a failed message again; null shows no link for it.
- `bool? alwaysUse24HourFormat`: Whether the time uses 24 hours; as the device does when null.

Used with it: [`WeButton`](button.md), [`WeIcon`](page.md), [`WeIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. In some design systems the example also has a menu on each message, which opens with a long press or a right click: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeBubble(
            side: WeBubbleSide.incoming,
            text: 'Are we still on for tonight?',
            position: WeBubbleRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          WeBubble(
            side: WeBubbleSide.incoming,
            text: 'I booked the table for six.',
            position: WeBubbleRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          WeBubble(
            side: WeBubbleSide.outgoing,
            text: 'Yes, see you at six',
            position: WeBubbleRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: WeBubbleStatus.read,
          ),
          WeBubble(
            side: WeBubbleSide.outgoing,
            text: "I'll bring the tickets",
            position: WeBubbleRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? WeBubbleStatus.sent : WeBubbleStatus.failed,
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
import 'package:we_design_ui/we_design_ui.dart';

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
          WeBubble(
            side: WeBubbleSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          WeBubble(
            side: WeBubbleSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              WeIconButton(
                icon: const WeIcon(WeIcons.chevronStart),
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
              WeIconButton(
                icon: const WeIcon(WeIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              WeButton.text(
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
