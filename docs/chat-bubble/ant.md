# Chat bubble in Ant Design

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ant.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/ant.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/ant.md) for words that are still being written.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read a conversation

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntChatBubble(
            side: AntChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: AntChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          AntChatBubble(
            side: AntChatSide.incoming,
            text: 'I booked the table for six.',
            position: AntChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          AntChatBubble(
            side: AntChatSide.outgoing,
            text: 'Yes, see you at six',
            position: AntChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: AntChatStatus.read,
          ),
          AntChatBubble(
            side: AntChatSide.outgoing,
            text: "I'll bring the tickets",
            position: AntChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? AntChatStatus.sent : AntChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntChatBubble(
            side: AntChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          AntChatBubble(
            side: AntChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AntButton.icon(
                icon: const AntIcon(AntIcons.leftOutlined),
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
              AntButton.icon(
                icon: const AntIcon(AntIcons.rightOutlined),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              AntButton(
                type: AntButtonType.text,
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
  const AntApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `side`: Whether the user or somebody else wrote it; `AntChatSide.outgoing` is the user.
- `text`: The text.
- `position`: Its place among the messages of one person in a row.
- `sender`: The name of the other person, above the first message in a row.
- `time`: The time, below the last message in a row.
- `status`: Whether the user's message was sent, delivered or read, or has failed.
- `onRetry`: Called to send a failed message again; null shows no link for it.
- `alwaysUse24HourFormat`: Whether the time uses 24 hours; as the device does when null.

API: [AntChatBubble](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** A button of a message, such as Try again, is a Tab stop. If you put your design system’s context menu round a message, Shift+F10 or the Menu key opens it, and Escape closes it.
- **Screen readers.** Each message is read as one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages are on the left and those of others on the right. The bubbles grow with larger text; none is wider than about four fifths of the chat.
