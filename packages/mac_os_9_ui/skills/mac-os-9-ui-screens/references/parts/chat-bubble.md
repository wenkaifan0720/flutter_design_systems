# Chat bubble: `MacOs9ChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`MacOs9ListTile`](list-row.md) for a list of conversations.
- [`MacOs9Timeline`](timeline.md) for events that are not messages.
- [`MacOs9ArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`MacOs9ChatBubble(…)`

- `required MacOs9ChatSide side`: Who sent it.
- `required String text`: The text; null in a message with a `child`.
- `MacOs9ChatRunPosition position = MacOs9ChatRunPosition.single`: Where it is among several messages of one person.
- `String? sender`: The name of the sender, at the top of the first of several messages.
- `Widget? avatar`: The picture of the sender beside the first of several messages, usually a `MacOs9Avatar`.
- `DateTime? time`: When it was sent, at the top of the first of several messages.
- `MacOs9ChatStatus? status`: Whether a message of your own was sent, delivered or read, or failed.
- `VoidCallback? onRetry`: Called to send it again, if it failed.
- `bool? alwaysUse24HourFormat`: Whether the time is written with 24 hours; null follows the device.

`MacOs9ChatBubble.custom(…)`: A message with something else than a text, such as a picture or what an agent is doing. Also takes `required Widget child`. Without `text`, `status`, `onRetry`.

Used with it: [`MacOs9BevelButton`](buttons.md), [`MacOs9Icon`](page.md), [`MacOs9IconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. If a message has a menu, a long press or a right click opens it: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9ChatBubble(
            side: MacOs9ChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: MacOs9ChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.incoming,
            text: 'I booked the table for six.',
            position: MacOs9ChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.outgoing,
            text: 'Yes, see you at six',
            position: MacOs9ChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: MacOs9ChatStatus.read,
          ),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.outgoing,
            text: "I'll bring the tickets",
            position: MacOs9ChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? MacOs9ChatStatus.sent : MacOs9ChatStatus.failed,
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
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9ChatBubble(
            side: MacOs9ChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MacOs9IconButton(
                icon: const MacOs9Icon(MacOs9Icons.previous),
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
              MacOs9IconButton(
                icon: const MacOs9Icon(MacOs9Icons.next),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              MacOs9BevelButton(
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
