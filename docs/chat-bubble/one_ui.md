# Chat bubble in One UI

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/one_ui.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/one_ui.md) for words that are still being written.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Read a conversation

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: OneChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'I booked the table for six.',
            position: OneChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: 'Yes, see you at six',
            position: OneChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: OneChatStatus.read,
          ),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: "I'll bring the tickets",
            position: OneChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? OneChatStatus.sent : OneChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          OneChatBubble(
            side: OneChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OneIconButton.plain(
                icon: const OneIcon(OneIcons.chevronStart),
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
              OneIconButton.plain(
                icon: const OneIcon(OneIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              OneButton.text(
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
  const OneApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `side`: Who sent it.
- `text`: The text of the message.
- `position`: Where it is among several messages of one person.
- `sender`: The name of the sender, above the first of several messages.
- `time`: When it was sent, below the last of several messages.
- `status`: Whether a message of your own was sent, delivered or read, or failed.
- `onRetry`: Called to send it again, if it failed.
- `alwaysUse24HourFormat`: Whether the time is written with 24 hours; null follows the device.

API: [OneChatBubble](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** A button of a message, such as Try again, is a Tab stop. If you put your design system’s context menu round a message, Shift+F10 or the Menu key opens it, and Escape closes it.
- **Screen readers.** Each message is read as one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages are on the left and those of others on the right. The bubbles grow with larger text; none is wider than about four fifths of the chat.
