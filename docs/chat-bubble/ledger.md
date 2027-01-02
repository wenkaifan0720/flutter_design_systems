# Chat bubble in Ledger

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/ledger.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/ledger.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/ledger.md) for words that are still being written.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Read a conversation

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerMessageBubble(
            text: 'Are we still on for tonight?',
            position: RawChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          LedgerMessageBubble(
            text: 'I booked the table for six.',
            position: RawChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          LedgerMessageBubble(
            text: 'Yes, see you at six',
            outgoing: true,
            position: RawChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: RawChatStatus.read,
          ),
          LedgerMessageBubble(
            text: "I'll bring the tickets",
            outgoing: true,
            position: RawChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? RawChatStatus.sent : RawChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ReadConversation()),
  ),
);
```

## Compare answers

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
          LedgerMessageBubble(
            outgoing: true,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          LedgerMessageBubble(
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LedgerIconButton(
                const Icon(LucideIcons.chevronLeftDir),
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
              LedgerIconButton(
                const Icon(LucideIcons.chevronRightDir),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              LedgerButton.text(const Text('Try again'), onPressed: tryAgain),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: CompareAnswers()),
  ),
);
```

## Parameters

- `text`: The message.
- `outgoing`: Whether it was sent by the user: it is at the end, in the accent colour.
- `position`: Where it is in a group of messages from one sender.
- `sender`: Who sent it; it isn't shown on a message of the user.
- `time`: When it was sent.
- `status`: What became of a message of the user, such as delivered or failed.
- `onRetry`: Called when "Try again" is pressed on a message that failed; null shows no button.

API: [LedgerMessageBubble](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** A button of a message, such as Try again, is a Tab stop. If you put your design system’s context menu round a message, Shift+F10 or the Menu key opens it, and Escape closes it.
- **Screen readers.** Each message is read as one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages are on the left and those of others on the right. The bubbles grow with larger text; none is wider than about four fifths of the chat.
