# Chat bubble: `SpectrumChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`SpectrumListTile`](list-row.md) for a list of conversations.
- [`SpectrumTimeline`](timeline.md) for events that are not messages.
- [`SpectrumArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`SpectrumChatBubble(…)`

- `required SpectrumChatSide side`: Whether the user or somebody else wrote it; `SpectrumChatSide.outgoing` is the user.
- `required String text`: The text.
- `SpectrumChatRunPosition position = SpectrumChatRunPosition.single`: Its place among the messages of one person in a row.
- `String? sender`: The name of the other person, above the first message in a row.
- `DateTime? time`: The time, below the last message in a row.
- `SpectrumChatStatus? status`: Whether the user's message was sent, delivered or read, or has failed.
- `VoidCallback? onRetry`: Called to send a failed message again; null shows no link for it.
- `bool? alwaysUse24HourFormat`: Whether the time uses 24 hours; as the device does when null.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

Used with it: [`SpectrumActionButton`](tools-and-work.md), [`SpectrumButton`](button.md), [`SpectrumIcon`](page.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. In some design systems the example also has a menu on each message, which opens with a long press or a right click: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumChatBubble(
            side: SpectrumChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: SpectrumChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          SpectrumChatBubble(
            side: SpectrumChatSide.incoming,
            text: 'I booked the table for six.',
            position: SpectrumChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          SpectrumChatBubble(
            side: SpectrumChatSide.outgoing,
            text: 'Yes, see you at six',
            position: SpectrumChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: SpectrumChatStatus.read,
          ),
          SpectrumChatBubble(
            side: SpectrumChatSide.outgoing,
            text: "I'll bring the tickets",
            position: SpectrumChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? SpectrumChatStatus.sent : SpectrumChatStatus.failed,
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
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumChatBubble(
            side: SpectrumChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          SpectrumChatBubble(
            side: SpectrumChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SpectrumActionButton.icon(
                icon: const SpectrumIcon(SpectrumIcons.chevronLeft),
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
              SpectrumActionButton.icon(
                icon: const SpectrumIcon(SpectrumIcons.chevronRight),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              SpectrumButton(
                variant: SpectrumButtonVariant.secondary,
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
