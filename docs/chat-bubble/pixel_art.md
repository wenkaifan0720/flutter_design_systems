# Chat bubble in Pixel

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/pixel_art.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/pixel_art.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/pixel_art.md) for words that are still being written.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read a conversation

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelChatBubble(
            side: PixelChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: PixelChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          PixelChatBubble(
            side: PixelChatSide.incoming,
            text: 'I booked the table for six.',
            position: PixelChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const PixelGapY(4),
          PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: 'Yes, see you at six',
            position: PixelChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: PixelChatStatus.read,
          ),
          PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: "I'll bring the tickets",
            position: PixelChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? PixelChatStatus.sent : PixelChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const PixelGapY(4),
          PixelChatBubble(
            side: PixelChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const PixelGapY(2),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PixelIconButton(
                icon: const PixelIcon(PixelIcons.chevronStart),
                semanticLabel: 'Previous answer',
                onPressed: shown == 0 ? null : () => setState(() => shown--),
              ),
              // A screen reader hears it whenever it changes.
              Semantics(
                liveRegion: true,
                child: PixelText(
                  '${shown + 1} of $count',
                  semanticsLabel: 'Answer ${shown + 1} of $count',
                ),
              ),
              PixelIconButton(
                icon: const PixelIcon(PixelIcons.chevronEnd),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              PixelButton.text(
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
  const PixelApp(
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `text`: The text.
- `side`: Whose message it is.
- `position`: Its place among the messages of one person in a row.
- `sender`: The name of the other person, above the first message in a row.
- `time`: When it was sent.
- `status`: Whether the user's message was sent, delivered or read, or has failed.
- `onRetry`: Called to send a failed message again; null shows no link for it.

API: [PixelChatBubble](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** A button of a message, such as Try again, is a Tab stop. If you put your design system’s context menu round a message, Shift+F10 or the Menu key opens it, and Escape closes it.
- **Screen readers.** Each message is read as one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages are on the left and those of others on the right. The bubbles grow with larger text; none is wider than about four fifths of the chat.
